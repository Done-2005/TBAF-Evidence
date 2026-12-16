
import argparse, json, hashlib, os, sys, time, math, random, copy, platform
from pathlib import Path
import numpy as np
import torch
import torch.nn as nn
import torch.nn.functional as F

def sha256_bytes(b): return hashlib.sha256(b).hexdigest()
def sha256_file(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def sha256_json_obj(obj): return sha256_bytes(json.dumps(obj, sort_keys=True, separators=(',',':'), ensure_ascii=False).encode('utf-8'))

def canonical_tensor_bytes(t):
    t2 = t.detach().cpu().contiguous().to(torch.float32)
    return t2.numpy().tobytes()

def hash_state_dict(sd):
    h = hashlib.sha256()
    for k in sorted(sd.keys()):
        v = sd[k]
        h.update(k.encode('utf-8'))
        b = canonical_tensor_bytes(v)
        h.update(str(len(b)).encode())
        h.update(b)
    return h.hexdigest()

def set_determinism(seed):
    os.environ['PYTHONHASHSEED'] = '0'
    os.environ['CUBLAS_WORKSPACE_CONFIG'] = ':4096:8'
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)
    torch.cuda.manual_seed_all(seed)
    torch.backends.cuda.matmul.allow_tf32 = False
    torch.backends.cudnn.allow_tf32 = False
    torch.backends.cudnn.deterministic = True
    torch.backends.cudnn.benchmark = False
    torch.use_deterministic_algorithms(True, warn_only=False)

def get_env_identity():
    return {
        'python': sys.version,
        'python_executable': sys.executable,
        'platform': platform.platform(),
        'torch': torch.__version__,
        'torch_cuda': torch.version.cuda,
        'cudnn': torch.backends.cudnn.version(),
        'cuda_available': torch.cuda.is_available(),
        'device_name': torch.cuda.get_device_name(0) if torch.cuda.is_available() else None,
        'device_capability': list(torch.cuda.get_device_capability(0)) if torch.cuda.is_available() else None,
        'cublas_workspace_config': os.environ.get('CUBLAS_WORKSPACE_CONFIG'),
        'pythonhashseed': os.environ.get('PYTHONHASHSEED'),
        'tf32_matmul': torch.backends.cuda.matmul.allow_tf32,
        'tf32_cudnn': torch.backends.cudnn.allow_tf32,
        'cudnn_deterministic': torch.backends.cudnn.deterministic,
        'cudnn_benchmark': torch.backends.cudnn.benchmark,
    }

class CausalTransformer(nn.Module):
    def __init__(self, vocab_size, d_model=256, n_layers=6, n_heads=8, ffn_dim=1024, context_length=256, dropout=0.0, bias=True, ln_bias=True):
        super().__init__()
        self.vocab_size=vocab_size
        self.d_model=d_model
        self.context_length=context_length
        self.tok_emb = nn.Embedding(vocab_size, d_model)
        self.pos_emb = nn.Embedding(context_length, d_model)
        self.drop = nn.Dropout(dropout)
        self.layers = nn.ModuleList([])
        for _ in range(n_layers):
            layer = nn.ModuleDict({
                'ln1': nn.LayerNorm(d_model, elementwise_affine=True, bias=ln_bias),
                'attn': nn.MultiheadAttention(d_model, n_heads, dropout=dropout, bias=bias, batch_first=True),
                'ln2': nn.LayerNorm(d_model, elementwise_affine=True, bias=ln_bias),
                'fc1': nn.Linear(d_model, ffn_dim, bias=bias),
                'gelu': nn.GELU(),
                'fc2': nn.Linear(ffn_dim, d_model, bias=bias),
            })
            self.layers.append(layer)
        self.ln_f = nn.LayerNorm(d_model, elementwise_affine=True, bias=ln_bias)
        self.register_buffer('causal_mask', torch.triu(torch.ones(context_length, context_length, dtype=torch.bool), diagonal=1))
    def forward(self, input_ids):
        B,T = input_ids.shape
        pos = torch.arange(T, device=input_ids.device).unsqueeze(0)
        x = self.tok_emb(input_ids) + self.pos_emb(pos)
        x = self.drop(x)
        mask = self.causal_mask[:T,:T]
        for layer in self.layers:
            h = layer['ln1'](x)
            attn_out,_ = layer['attn'](h,h,h, attn_mask=mask, need_weights=False, is_causal=True)
            x = x + attn_out
            h = layer['ln2'](x)
            h = layer['fc2'](layer['gelu'](layer['fc1'](h)))
            x = x + h
        x = self.ln_f(x)
        logits = F.linear(x, self.tok_emb.weight, None)
        return logits

def param_count(m):
    return sum(p.numel() for p in m.parameters())

def make_optimizer(model, lr, betas, eps, weight_decay):
    decay, nodecay = [], []
    for n,p in model.named_parameters():
        if not p.requires_grad: continue
        if p.ndim < 2 or n.endswith('.bias') or 'ln' in n.lower() or 'norm' in n.lower():
            nodecay.append(p)
        else:
            decay.append(p)
    seen=set(); d2=[]; n2=[]
    for p in decay:
        i=id(p); 
        if i not in seen: d2.append(p); seen.add(i)
    for p in nodecay:
        i=id(p);
        if i not in seen: n2.append(p); seen.add(i)
    for n,p in model.named_parameters():
        if p.requires_grad and id(p) not in seen:
            n2.append(p); seen.add(id(p))
    return torch.optim.AdamW([{'params':d2,'weight_decay':weight_decay},{'params':n2,'weight_decay':0.0}], lr=lr, betas=tuple(betas), eps=eps)

def lr_for_step(step, warmup, total, peak, min_lr):
    if step < warmup:
        return peak * (step + 1) / max(1, warmup)
    progress = (step - warmup) / max(1, total - warmup)
    return min_lr + 0.5 * (peak - min_lr) * (1.0 + math.cos(math.pi * progress))

def pad_batch(rows, pad_id, seq_len):
    B=len(rows)
    x = torch.full((B, seq_len), pad_id, dtype=torch.long)
    attn = torch.zeros((B, seq_len), dtype=torch.long)
    for i,r in enumerate(rows):
        rr = r[:seq_len]
        x[i,:len(rr)] = torch.tensor(rr, dtype=torch.long)
        attn[i,:len(rr)] = 1
    return x, attn

def loss_for_batch(logits, input_ids, pad_id):
    # next-token prediction; score positions where target != pad (all t>=2 and non-pad eligible)
    shift_logits = logits[:, :-1, :].contiguous()
    shift_targets = input_ids[:, 1:].contiguous()
    mask = shift_targets != pad_id
    if mask.sum().item() == 0:
        return torch.tensor(0.0, device=logits.device), 0
    loss = F.cross_entropy(shift_logits[mask], shift_targets[mask], reduction='sum')
    return loss, int(mask.sum().item())

@torch.no_grad()
def evaluate_dbpb(model, batches, pad_id, device):
    model.eval()
    total_loss = 0.0
    total_tokens = 0
    for batch in batches:
        x = batch['input_ids'].to(device)
        logits = model(x)
        loss_sum, n_tok = loss_for_batch(logits, x, pad_id)
        total_loss += float(loss_sum.item())
        total_tokens += n_tok
    model.train()
    if total_tokens == 0:
        return {'total_loss_nats':0.0,'scored_tokens':0,'nats_per_token':None,'bits_per_token':None}
    nats_per_token = total_loss / total_tokens
    bits_per_token = nats_per_token / math.log(2)
    return {'total_loss_nats':total_loss,'scored_tokens':total_tokens,'nats_per_token':nats_per_token,'bits_per_token':bits_per_token}

def build_windows(text, window_words):
    words = text.split()
    out=[]
    for i in range(0, len(words), window_words):
        chunk = words[i:i+window_words]
        if not chunk: continue
        out.append(' '.join(chunk))
    return out

# ---- tokenizer loading ----
class SimpleCtx:
    def __init__(self, workspace_root):
        self.workspace_root = Path(workspace_root)
    def artifact_path(self, rel):
        p = self.workspace_root / rel
        if p.exists(): return p
        # try phase root
        p2 = self.workspace_root / 'RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001' / rel
        if p2.exists(): return p2
        return self.workspace_root / rel

def load_adapter_for_arm(arm_id, identity_entry, workspace_root):
    # local refs
    if arm_id == 'char_reference':
        from tokenizer_adapters.reference_char import CharReferenceTokenizer
        tok = CharReferenceTokenizer()
        return tok, None
    if arm_id == 'bpe_reference':
        # BPE adapter from TBAF
        from tokenizer_adapters.local_refs import BPETokenizerAdapter
        # need ctx and definition; easier to load directly
        # but local_refs may expect definition
        raise RuntimeError('use direct bpe load')
    # wheel adapters
    ctx = SimpleCtx(workspace_root)
    definition = {
        'id': arm_id,
        'name': identity_entry.get('package',''),
        'adapter': identity_entry.get('adapter'),
        'artifact': identity_entry.get('artifact',{}).get('path'),
        'artifact_sha256': identity_entry.get('artifact',{}).get('actual_sha256'),
    }
    if arm_id in ('rtf_published','rtf_candidate'):
        definition['tokenizer_kind'] = 'atoms'
        from tokenizer_adapters.rtf_adapter import RTFWheelAdapter
        ad = RTFWheelAdapter(definition, ctx)
        ad.load()
        return ad, ad
    if arm_id == 'aww_candidate':
        definition['config'] = {'normalization':'NFC','lowercase':False,'whitespace_policy':'split','unk_policy':'closed_vocab','min_freq':1}
        # try to read config from identity
        cfg = identity_entry.get('fit',{}).get('config') or identity_entry.get('config')
        if isinstance(cfg, dict):
            definition['config'] = cfg
        from tokenizer_adapters.aww_adapter import AWWWheelAdapter
        ad = AWWWheelAdapter(definition, ctx)
        ad.load()
        return ad, ad
    raise RuntimeError(f'unknown arm {arm_id}')

def fit_tokenizer(arm_id, tok, fit_windows_32):
    # Canonical sealed tokenizer identity fit protocol (all arms):
    # 32-word train documents, split=train, 300 docs, 9600 words,
    # documents_sha256=feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff
    # (per TBAF config fitting.document_words=32 + tokenizer_identity.json fit_protocol).
    # Model windowing/evaluation remains the locked 36-word protocol (separate).
    if arm_id == 'char_reference':
        tok.fit(fit_windows_32)
        return
    if arm_id == 'bpe_reference':
        tok.fit(fit_windows_32)
        return
    if arm_id in ('rtf_published','rtf_candidate'):
        tok.fit(list(fit_windows_32))
        return
    if arm_id == 'aww_candidate':
        tok.fit(list(fit_windows_32))
        return
    raise RuntimeError(arm_id)

def encode_text(tok, text):
    ids = tok.encode(text)
    return [int(x) for x in ids]

def get_pad_eos(tok, arm_id):
    pad = getattr(tok,'pad_id', None)
    eos = getattr(tok,'eos_id', None)
    if pad is None or eos is None:
        # try vocab
        if hasattr(tok,'vocab'):
            v = tok.vocab() if callable(tok.vocab) else tok.vocab
            if isinstance(v, dict):
                pad = v.get('<pad>', pad)
                eos = v.get('<eos>', eos)
    return pad, eos

def get_vocab_size(tok):
    if hasattr(tok,'vocab_size'):
        vs = tok.vocab_size
        return vs() if callable(vs) else vs
    if hasattr(tok,'vocab'):
        v = tok.vocab() if callable(tok.vocab) else tok.vocab
        return len(v)
    raise RuntimeError('cannot determine vocab size')

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--arm', required=True)
    ap.add_argument('--seed', type=int, required=True)
    ap.add_argument('--out-dir', required=True)
    ap.add_argument('--workspace', required=True)
    args = ap.parse_args()

    out = Path(args.out_dir); out.mkdir(parents=True, exist_ok=True)
    workspace = Path(args.workspace)
    phase = workspace / 'RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001'
    tbaf_root = phase / 'TBAF'
    # make tbaf importable
    sys.path.insert(0, str(tbaf_root))
    sys.path.insert(0, str(tbaf_root / 'tokenizer_adapters'))

    arm_id = args.arm
    seed = args.seed
    run_id = f"{arm_id}__seed_{seed}"

    # load identities/config
    ident = json.loads((phase/'TBAF/evidence/tokenizer_identity/tokenizer_identity.json').read_text(encoding='utf-8'))
    arms = ident['arms']
    if isinstance(arms, dict): arms_list=list(arms.values())
    else: arms_list=arms
    arm_entry = None
    for a in arms_list:
        if a.get('arm_id') == arm_id:
            arm_entry = a; break
    if arm_entry is None:
        raise RuntimeError(f'arm {arm_id} not found in identity')

    cfg = json.loads((phase/'TBAF_PHASE4_FINAL_READINESS_001'/'RESOLVED_MODEL_CONFIGURATION.json').read_text(encoding='utf-8'))
    resolved = cfg['resolved_config']
    cfg_sha = hashlib.sha256(json.dumps({k:v for k,v in resolved.items() if k!='config_sha256'}, sort_keys=True, separators=(',',':'), ensure_ascii=False).encode('utf-8')).hexdigest()
    expected_cfg = '1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8'
    if cfg_sha != expected_cfg:
        raise RuntimeError(f'config sha mismatch: {cfg_sha}')

    # verify artifact hash
    rel = arm_entry['artifact']['path']
    art_path = None
    for cand in [workspace/rel, phase/rel, phase/'TBAF'/rel]:
        if cand.exists(): art_path=cand; break
    if art_path is None: raise RuntimeError(f'artifact missing {rel}')
    art_sha = sha256_file(art_path)
    if art_sha != arm_entry['artifact']['actual_sha256']:
        raise RuntimeError(f'artifact sha mismatch for {arm_id}: {art_sha}')

    # verify corpus/window hashes
    train_path = phase/'TBAF/corpus/data/train.txt'
    val_path = phase/'TBAF/corpus/data/validation.txt'
    test_path = phase/'TBAF/corpus/data/test.txt'
    windows_path = phase/'TBAF_PHASE3C_ISOLATED_ENVIRONMENTS_001/windows_36.json'
    for p,exp in [(train_path,'b56169677a09ecf2e8c31b88b2df40f1c889e545945da712aaffb3d850a26d16'),(val_path,'a39996815f6706d406cc0f029313a50e375dcfadd31a992b03f216e5d36022c0'),(test_path,'fd39642b93f31c6f919e754828c760733008cc51d81cbabc50494768d0e316e7'),(windows_path,'f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6')]:
        got=sha256_file(p)
        if got!=exp: raise RuntimeError(f'hash mismatch {p}: {got}')

    win = json.loads(windows_path.read_text(encoding='utf-8'))
    train_windows = win['train']
    val_windows = win['validation']
    test_windows = win['test']

    set_determinism(seed)
    if not torch.cuda.is_available():
        raise RuntimeError('CUDA not available')
    torch.cuda.reset_peak_memory_stats()
    gpu_t0 = torch.cuda.Event(enable_timing=True); gpu_t1 = torch.cuda.Event(enable_timing=True)
    wall0 = time.time(); torch.cuda.synchronize(); gpu_t0.record()

    # load tokenizer
    adapter_holder = None
    if arm_id == 'char_reference':
        from tokenizer_adapters.reference_char import CharTokenizer
        tok = CharTokenizer()
    elif arm_id == 'bpe_reference':
        import importlib.util
        spec = importlib.util.spec_from_file_location('bpe_tokenizer', str(phase/'TBAF/tokenizer_adapters/vendor/bpe_tokenizer.py'))
        mod = importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
        tok = mod.ByteBpeTokenizer(target_vocab_size=2048)
    elif arm_id in ('rtf_published','rtf_candidate'):
        ctx = SimpleCtx(workspace)
        definition = {'arm_id':arm_id,'id':arm_id,'name':arm_entry.get('package',''),'role':arm_entry.get('role','primary'),'adapter':arm_entry.get('adapter'),'artifact':rel,'artifact_sha256':arm_entry.get('artifact',{}).get('actual_sha256'),'tokenizer_kind':'atoms','package':arm_entry.get('package'),'version':arm_entry.get('version'),'identity_status':arm_entry.get('identity_status'),'required':arm_entry.get('required',True),'notes':arm_entry.get('notes',[])}
        from tokenizer_adapters.rtf_adapter import RTFWheelAdapter
        tok = RTFWheelAdapter(definition, ctx); tok.load(); adapter_holder=tok
    elif arm_id == 'aww_candidate':
        ctx = SimpleCtx(workspace)
        aww_cfg = arm_entry.get('config')
        if not isinstance(aww_cfg, dict):
            aww_cfg = {'atomic_whole_word': True, 'bpe_merges': False, 'byte_fallback': False, 'dynamic_vocab': False, 'strict_decode': True, 'unicode_normalization': 'NFC', 'unknown_policy': 'unk'}
        definition = {'arm_id':arm_id,'id':arm_id,'name':arm_entry.get('package',''),'role':arm_entry.get('role','candidate'),'adapter':arm_entry.get('adapter'),'artifact':rel,'artifact_sha256':arm_entry.get('artifact',{}).get('actual_sha256'),'config':aww_cfg,'package':arm_entry.get('package'),'version':arm_entry.get('version'),'identity_status':arm_entry.get('identity_status'),'required':arm_entry.get('required',True),'notes':arm_entry.get('notes',[])}
        from tokenizer_adapters.aww_adapter import AWWWheelAdapter
        tok = AWWWheelAdapter(definition, ctx); tok.load(); adapter_holder=tok
    else:
        raise RuntimeError(f'unsupported arm {arm_id}')

    train_text = train_path.read_text(encoding='utf-8')
    # Canonical tokenizer fit input (sealed): 32-word train documents
    fit_docs_32 = build_windows(train_text, 32)
    fit_docs_32_sha = hashlib.sha256(json.dumps(fit_docs_32, sort_keys=True, separators=(',',':'), ensure_ascii=False).encode('utf-8')).hexdigest()
    expected_fit_docs_sha = 'feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff'
    if fit_docs_32_sha != expected_fit_docs_sha:
        raise RuntimeError(f'fit docs sha mismatch: {fit_docs_32_sha}')
    if len(fit_docs_32) != 300:
        raise RuntimeError(f'fit docs count mismatch: {len(fit_docs_32)}')
    fit_tokenizer(arm_id, tok, fit_docs_32)

    vocab_size = get_vocab_size(tok)
    # verify sealed vocab size
    expected_vocab = arm_entry.get('vocab_size')
    if expected_vocab is not None and int(vocab_size) != int(expected_vocab):
        raise RuntimeError(f'vocab size mismatch for {arm_id}: got {vocab_size} expected {expected_vocab}')

    pad_id, eos_id = get_pad_eos(tok, arm_id)
    if pad_id is None:
        # try common
        v = tok.vocab() if hasattr(tok,'vocab') else {}
        if callable(v): v=v()
        pad_id = v.get('<pad>', 0)
    if eos_id is None:
        v = tok.vocab() if hasattr(tok,'vocab') else {}
        if callable(v): v=v()
        eos_id = v.get('<eos>', 2)

    # encode splits
    def enc_windows(windows):
        rows=[]
        for w in windows:
            ids = encode_text(tok, w)
            rows.append(list(ids))
        return rows
    train_rows = enc_windows(train_windows)
    val_rows = enc_windows(val_windows)
    test_rows = enc_windows(test_windows)

    max_train = max(len(r) for r in train_rows)
    max_val = max((len(r) for r in val_rows), default=0)
    max_test = max((len(r) for r in test_rows), default=0)
    overflow = max(max_train, max_val, max_test) > 256
    if overflow:
        raise RuntimeError(f'overflow max lens train={max_train} val={max_val} test={max_test}')

    seq_len=256; micro=16; accum=2; total_steps=2441; warmup=49
    peak_lr=0.0003; min_lr=3e-05; weight_decay=0.1; betas=(0.9,0.95); eps=1e-8
    # deterministic ordering (seeded)
    rng = random.Random(seed)
    indices = list(range(len(train_rows)))
    rng.shuffle(indices)

    batches = []
    pos=0
    for _ in range(total_steps*accum):
        batch_ids=[]
        for _j in range(micro):
            batch_ids.append(indices[pos % len(indices)])
            pos += 1
        rows = [train_rows[i] for i in batch_ids]
        x,_ = pad_batch(rows, pad_id, seq_len)
        batches.append({'indices':batch_ids,'input_ids':x})

    model = CausalTransformer(vocab_size=vocab_size, d_model=256, n_layers=6, n_heads=8, ffn_dim=1024, context_length=256, dropout=0.0, bias=True, ln_bias=True).cuda()
    n_params = param_count(model)
    opt = make_optimizer(model, lr=peak_lr, betas=betas, eps=eps, weight_decay=weight_decay)
    init_hash = hash_state_dict(model.state_dict())

    model.train()
    step_records=[]
    losses_at={}
    nan_inf=False
    opt.zero_grad(set_to_none=True)
    for step in range(1, total_steps+1):
        lr = lr_for_step(step-1, warmup, total_steps, peak_lr, min_lr)
        for pg in opt.param_groups: pg['lr']=lr
        step_loss_acc=0.0
        for a in range(accum):
            bi=(step-1)*accum + a
            x = batches[bi]['input_ids'].cuda(non_blocking=True)
            logits = model(x)
            loss, n_tok = loss_for_batch(logits, x, pad_id)
            (loss / n_tok / accum if n_tok>0 else loss*0.0).backward()  # normalize by tokens
            step_loss_acc += (float(loss.item())/n_tok) if n_tok>0 else 0.0
        grad_norm = torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        opt.step(); opt.zero_grad(set_to_none=True)
        step_loss = step_loss_acc / accum
        if not math.isfinite(step_loss) or not math.isfinite(float(grad_norm)):
            nan_inf=True
        rec={'step':step,'loss':step_loss,'lr':lr,'grad_norm':float(grad_norm)}
        if step in (1,10,50,100,500,1000,1500,2000,2441) or step % 100 == 0:
            step_records.append(rec)
        if step in (1,10,50,100,500,1000,2000,2441):
            losses_at[str(step)]=step_loss
        if nan_inf:
            break

    # final checkpoint
    ckpt_path = out / 'final_checkpoint.pt'
    torch.save({'step':total_steps,'model_state_dict':model.state_dict(),'optimizer_state_dict':opt.state_dict(),'config_sha256':expected_cfg,'seed':seed,'arm_id':arm_id}, ckpt_path)
    ckpt_hash = sha256_file(ckpt_path)
    final_hash = hash_state_dict(model.state_dict())

    # evaluation (final checkpoint only) on validation/test using dbpb (nats/token -> bits/token). Also report as bits per scored token.
    def make_eval_batches(rows):
        bs=[]
        # deterministic order, no shuffle
        for i in range(0, len(rows), micro):
            chunk = rows[i:i+micro]
            x,_ = pad_batch(chunk, pad_id, seq_len)
            bs.append({'input_ids':x})
        return bs
    val_batches = make_eval_batches(val_rows)
    test_batches = make_eval_batches(test_rows)
    model.eval()
    val_metrics = evaluate_dbpb(model, val_batches, pad_id, 'cuda')
    test_metrics = evaluate_dbpb(model, test_batches, pad_id, 'cuda')

    torch.cuda.synchronize(); gpu_t1.record(); torch.cuda.synchronize()
    gpu_ms = gpu_t0.elapsed_time(gpu_t1)
    wall = time.time()-wall0
    peak_alloc = torch.cuda.max_memory_allocated()
    peak_reserved = torch.cuda.max_memory_reserved()
    free_b,total_b = torch.cuda.mem_get_info()

    result = {
        'schema':'tbaf.phase4h.run_result.v1',
        'run_id':run_id,'arm_id':arm_id,'seed':seed,
        'status':'COMPLETED' if not nan_inf else 'FAILED_NAN_INF',
        'config_sha256':cfg_sha,
        'artifact_path':str(art_path),'artifact_sha256':art_sha,
        'tokenizer_identity_sha256':arm_entry.get('identity_sha256'),
        'vocab_sha256':arm_entry.get('vocab_sha256'),
        'expected_vocab_size':expected_vocab,
        'actual_vocab_size':vocab_size,
        'pad_id':pad_id,'eos_id':eos_id,
        'n_params':n_params,
        'max_train_len':max_train,'max_val_len':max_val,'max_test_len':max_test,'overflow':overflow,
        'n_train_windows':len(train_rows),'n_val_windows':len(val_rows),'n_test_windows':len(test_rows),
        'fit_protocol':{'document_words':32,'split':'train','document_count':len(fit_docs_32),'documents_sha256':fit_docs_32_sha},
        'model_window_protocol':{'document_words':36,'source':'windows_36.json','train_windows':len(train_windows),'validation_windows':len(val_windows),'test_windows':len(test_windows)},
        'total_steps':total_steps,'completed_steps':step if not nan_inf else step,
        'losses_at_steps':losses_at,
        'step_records':step_records,
        'final_checkpoint_sha256':ckpt_hash,
        'final_checkpoint_path':str(ckpt_path),
        'initial_model_state_hash':init_hash,
        'final_model_state_hash':final_hash,
        'val_metrics':val_metrics,
        'test_metrics':test_metrics,
        'nan_inf_detected':nan_inf,
        'gpu_ms':gpu_ms,'gpu_hours':gpu_ms/1000.0/3600.0,
        'wall_seconds':wall,
        'peak_alloc_bytes':int(peak_alloc),'peak_reserved_bytes':int(peak_reserved),
        'vram_free_bytes_end':int(free_b),'vram_total_bytes':int(total_b),
        'env':get_env_identity(),
    }
    (out/'run_result.json').write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding='utf-8')
    print(json.dumps({'status':result['status'],'run_id':run_id,'gpu_hours':result['gpu_hours'],'final_loss':losses_at.get(str(total_steps)),'val_bpb':val_metrics.get('bits_per_token'),'test_bpb':test_metrics.get('bits_per_token')}))

    if adapter_holder is not None:
        try: adapter_holder.close()
        except Exception: pass

if __name__=='__main__':
    main()
