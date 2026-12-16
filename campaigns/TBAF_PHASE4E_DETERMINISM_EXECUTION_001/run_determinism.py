import argparse, json, hashlib, os, sys, time, math, random, copy, platform, subprocess
from pathlib import Path

def sha256_bytes(b): return hashlib.sha256(b).hexdigest()
def sha256_file(p): return sha256_bytes(Path(p).read_bytes())
def sha256_json_obj(obj): return sha256_bytes(json.dumps(obj, sort_keys=True, separators=(',',':'), ensure_ascii=False).encode('utf-8'))

def canonical_tensor_bytes(t):
    # deterministic CPU float32 bytes
    import torch
    t2 = t.detach().cpu().contiguous()
    if t2.dtype != torch.float32:
        t2 = t2.to(torch.float32)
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

def max_abs_diff_state(a,b):
    import torch
    m = 0.0
    for k in a.keys():
        d = (a[k].detach().cpu().float() - b[k].detach().cpu().float()).abs().max().item()
        if d > m: m = d
    return m

def set_determinism(seed):
    import torch
    os.environ['PYTHONHASHSEED'] = '0'
    os.environ['CUBLAS_WORKSPACE_CONFIG'] = ':4096:8'
    random.seed(seed)
    import numpy as np
    np.random.seed(seed)
    torch.manual_seed(seed)
    torch.cuda.manual_seed_all(seed)
    torch.backends.cuda.matmul.allow_tf32 = False
    torch.backends.cudnn.allow_tf32 = False
    torch.backends.cudnn.deterministic = True
    torch.backends.cudnn.benchmark = False
    torch.use_deterministic_algorithms(True, warn_only=False)

def get_env_identity():
    import torch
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

# --- tokenizer ---
def load_char_reference(module_path):
    import importlib.util
    spec = importlib.util.spec_from_file_location('char_reference', module_path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    # find class
    for name in ['CharReferenceTokenizer','CharTokenizer','Tokenizer']:
        if hasattr(mod, name):
            return getattr(mod, name)
    # fallback: first class with fit/encode
    for v in vars(mod).values():
        if isinstance(v, type) and hasattr(v,'fit') and hasattr(v,'encode'):
            return v
    raise RuntimeError('char tokenizer class not found')

def build_windows(text, window_words):
    words = text.split()
    out=[]
    for i in range(0, len(words), window_words):
        chunk = words[i:i+window_words]
        if not chunk: continue
        out.append(' '.join(chunk))
    return out

# --- model ---
import torch
import torch.nn as nn
import torch.nn.functional as F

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
        # lm_head tied to tok_emb; no bias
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
        logits = F.linear(x, self.tok_emb.weight, None) # tied, no bias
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
    # ensure no overlap/missing
    seen=set()
    d2=[]; n2=[]
    for p in decay:
        i=id(p); 
        if i not in seen: d2.append(p); seen.add(i)
    for p in nodecay:
        i=id(p);
        if i not in seen: n2.append(p); seen.add(i)
    # any missing?
    for n,p in model.named_parameters():
        if p.requires_grad and id(p) not in seen:
            n2.append(p); seen.add(id(p))
    groups=[{'params':d2,'weight_decay':weight_decay},{'params':n2,'weight_decay':0.0}]
    return torch.optim.AdamW(groups, lr=lr, betas=tuple(betas), eps=eps)

def lr_for_step(step, warmup, total, peak, min_lr):
    if step < warmup:
        return peak * (step + 1) / max(1, warmup)
    progress = (step - warmup) / max(1, total - warmup)
    return min_lr + 0.5 * (peak - min_lr) * (1.0 + math.cos(math.pi * progress))

def encode_windows(tok, windows):
    rows=[]
    for w in windows:
        ids = tok.encode(w)
        rows.append(list(ids))
    return rows

def pad_batch(rows, pad_id, seq_len):
    import torch
    B=len(rows)
    x = torch.full((B, seq_len), pad_id, dtype=torch.long)
    attn = torch.zeros((B, seq_len), dtype=torch.long)
    for i,r in enumerate(rows):
        rr = r[:seq_len]
        x[i,:len(rr)] = torch.tensor(rr, dtype=torch.long)
        attn[i,:len(rr)] = 1
    return x, attn

def loss_for_batch(logits, input_ids, pad_id):
    # next-token prediction; score positions t>=2 and not pad as per config (mask where target token t>=2)
    # logits: B,T,V ; targets are input_ids shifted
    # We score target positions 1..T-1 (0-based) where target token index >=2 in original? config says:
    # scoring_mask: loss_mask_t_is_1_iff_t_ge_2_and_not_pad ; first_token_scored false; eos_scored_when_t_ge_2 true
    # Interpret t as position in sequence (1-based). So positions 2.. are eligible if not pad.
    B,T,V = logits.shape
    shift_logits = logits[:, :-1, :].contiguous() # predicts pos 1..T-1
    shift_targets = input_ids[:, 1:].contiguous()
    # mask over shift positions corresponding to original positions 2..T => shift index 1..T-1
    mask = torch.zeros_like(shift_targets, dtype=torch.bool)
    if T > 2:
        mask[:, 1:] = shift_targets[:, 1:] != pad_id  # positions >=2 (1-based) => shift idx >=1
    # also exclude pad targets anywhere
    mask = mask & (shift_targets != pad_id)
    # but ensure first token not scored: shift idx 0 corresponds to original pos2? Wait.
    # original positions 1-based: pos1 first token, pos2 second...
    # target for predicting pos2 is at shift index 0 (predicts input_ids[:,1] from input_ids[:,0])
    # "first_token_scored false" and mask t>=2 => score when target position t >=2. So predicting token at pos2 (t=2) IS scored.
    # That means shift index 0 should be included if target not pad.
    mask2 = shift_targets != pad_id
    # exclude t==1: there is no prediction for position 1; our first prediction is for position 2 (shift_idx 0). So no exclusion needed except maybe none.
    # apply mask2
    if mask2.sum().item() == 0:
        return torch.tensor(0.0, device=logits.device), 0
    loss = F.cross_entropy(shift_logits[mask2], shift_targets[mask2], reduction='mean')
    return loss, int(mask2.sum().item())

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--run-id', required=True)
    ap.add_argument('--out-dir', required=True)
    args = ap.parse_args()
    out = Path(args.out_dir); out.mkdir(parents=True, exist_ok=True)

    # paths / identity
    workspace = Path(r"<user_home>/RTF-V5")
    phase4 = workspace / 'RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001'
    cfg_path = phase4 / 'TBAF_PHASE4_FINAL_READINESS_001' / 'RESOLVED_MODEL_CONFIGURATION.json'
    tok_path = phase4 / 'TBAF' / 'tokenizer_adapters' / 'reference_char.py'
    windows_path = phase4 / 'TBAF_PHASE3C_ISOLATED_ENVIRONMENTS_001' / 'windows_36.json'
    train_path = phase4 / 'TBAF' / 'corpus' / 'data' / 'train.txt'
    val_path = phase4 / 'TBAF' / 'corpus' / 'data' / 'validation.txt'
    test_path = phase4 / 'TBAF' / 'corpus' / 'data' / 'test.txt'
    ident_path = phase4 / 'TBAF' / 'evidence' / 'tokenizer_identity' / 'tokenizer_identity.json'

    # prechecks
    cfg = json.loads(cfg_path.read_text(encoding='utf-8'))
    resolved = cfg['resolved_config']
    cfg_sha = hashlib.sha256(json.dumps({k:v for k,v in resolved.items() if k!='config_sha256'}, sort_keys=True, separators=(',',':'), ensure_ascii=False).encode('utf-8')).hexdigest()
    expected_cfg_sha = '1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8'
    tok_sha = sha256_file(tok_path)
    expected_tok_sha = '2bbca865f3014e9433a88cda458dd6efb9a8e3156e2512fc7fb49ec5feed1934'
    train_sha = sha256_file(train_path)
    val_sha = sha256_file(val_path)
    test_sha = sha256_file(test_path)
    windows_sha = sha256_file(windows_path)
    ident = json.loads(ident_path.read_text(encoding='utf-8'))
    arms = ident['arms']
    char_ident = arms['char_reference'] if isinstance(arms, dict) else [a for a in arms if a.get('arm_id')=='char_reference'][0]

    checks = {
        'config_sha256_matches': cfg_sha == expected_cfg_sha,
        'config_sha256_actual': cfg_sha,
        'config_sha256_expected': expected_cfg_sha,
        'tokenizer_artifact_sha256_matches': tok_sha == expected_tok_sha,
        'tokenizer_artifact_sha256_actual': tok_sha,
        'tokenizer_artifact_sha256_expected': expected_tok_sha,
        'train_sha256': train_sha,
        'train_sha256_expected': 'b56169677a09ecf2e8c31b88b2df40f1c889e545945da712aaffb3d850a26d16',
        'train_sha256_matches': train_sha == 'b56169677a09ecf2e8c31b88b2df40f1c889e545945da712aaffb3d850a26d16',
        'validation_sha256': val_sha,
        'validation_sha256_expected': 'a39996815f6706d406cc0f029313a50e375dcfadd31a992b03f216e5d36022c0',
        'validation_sha256_matches': val_sha == 'a39996815f6706d406cc0f029313a50e375dcfadd31a992b03f216e5d36022c0',
        'test_sha256': test_sha,
        'test_sha256_expected': 'fd39642b93f31c6f919e754828c760733008cc51d81cbabc50494768d0e316e7',
        'test_sha256_matches': test_sha == 'fd39642b93f31c6f919e754828c760733008cc51d81cbabc50494768d0e316e7',
        'windows36_sha256': windows_sha,
        'windows36_sha256_expected': 'f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6',
        'windows36_sha256_matches': windows_sha == 'f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6',
        'sealed_char_vocab_size': char_ident['vocab_size'],
        'sealed_char_vocab_sha256': char_ident['vocab_sha256'],
        'sealed_char_identity_sha256': char_ident['identity_sha256'],
    }
    hard_fail = []
    for k in ['config_sha256_matches','tokenizer_artifact_sha256_matches','train_sha256_matches','validation_sha256_matches','test_sha256_matches','windows36_sha256_matches']:
        if not checks[k]: hard_fail.append(k)
    if char_ident['vocab_size'] != 61: hard_fail.append('sealed_vocab_size_not_61')
    if char_ident['vocab_sha256'] != '5eedf5ffc01e1e19e647210ea6a61c12aae4e5c35a4cb76ab04da7ad8a839ff1': hard_fail.append('sealed_vocab_sha_mismatch')
    if hard_fail:
        (out/'PRECHECK_FAILURE.json').write_text(json.dumps({'checks':checks,'hard_fail':hard_fail},indent=2), encoding='utf-8')
        print('PRECHECK_FAILED', hard_fail)
        sys.exit(2)

    # determinism env
    seed = 20261213
    set_determinism(seed)
    import numpy as np

    env = get_env_identity()
    if not env['cuda_available']:
        (out/'PRECHECK_FAILURE.json').write_text(json.dumps({'checks':checks,'env':env,'hard_fail':['cuda_not_available']},indent=2), encoding='utf-8')
        print('CUDA_NOT_AVAILABLE')
        sys.exit(3)

    # GPU memory/budget info
    import torch
    torch.cuda.reset_peak_memory_stats()
    free_b, total_b = torch.cuda.mem_get_info()
    gpu_info = {
        'device_name': torch.cuda.get_device_name(0),
        'total_vram_bytes': int(total_b),
        'free_vram_bytes_before': int(free_b),
        'device_capability': list(torch.cuda.get_device_capability(0)),
    }

    # load tokenizer and fit per sealed protocol (32-word train windows, 300 docs, 9600 words)
    Tok = load_char_reference(str(tok_path))
    tok = Tok()
    # build 32-word fit docs from train split
    train_text = train_path.read_text(encoding='utf-8')
    fit_windows = build_windows(train_text, 32)[:300]
    fit_text_docs = fit_windows
    # fit
    if hasattr(tok, 'fit'):
        try:
            tok.fit(fit_text_docs)
        except TypeError:
            tok.fit('\n'.join(fit_text_docs))
    else:
        raise RuntimeError('tokenizer has no fit')
    # get vocab size/hash via adapter conventions
    vocab_size = None
    for attr in ['vocab_size','size']:
        if hasattr(tok, attr):
            v = getattr(tok, attr)
            vocab_size = v() if callable(v) else v
            break
    if vocab_size is None and hasattr(tok,'vocab'):
        v = tok.vocab
        vocab_size = len(v() if callable(v) else v)
    # compute vocab hash like identity? try to reproduce
    # easiest: encode/decode checks + compare to sealed identity fields
    tok_runtime = {
        'vocab_size': vocab_size,
        'pad_id': getattr(tok,'pad_id', None),
        'unk_id': getattr(tok,'unk_id', None),
        'eos_id': getattr(tok,'eos_id', None),
    }
    if vocab_size != 61:
        (out/'PRECHECK_FAILURE.json').write_text(json.dumps({'checks':checks,'tok_runtime':tok_runtime,'hard_fail':['fitted_vocab_size_not_61']},indent=2), encoding='utf-8')
        print('VOCAB_SIZE_MISMATCH', vocab_size)
        sys.exit(4)

    # windows
    win = json.loads(windows_path.read_text(encoding='utf-8'))
    train_windows = win['train'] if isinstance(win, dict) and 'train' in win else (win if isinstance(win,list) else None)
    # determine structure
    if isinstance(train_windows, list) and len(train_windows) > 0 and isinstance(train_windows[0], dict):
        train_windows = [x['text'] if 'text' in x else x['window'] for x in train_windows]
    if train_windows is None:
        # maybe dict with splits
        train_windows = win.get('splits',{}).get('train',{}).get('windows',[])
        if train_windows and isinstance(train_windows[0], dict):
            train_windows = [x.get('text',x.get('window')) for x in train_windows]
    if not train_windows:
        # try common structure
        raise RuntimeError(f'cannot find train windows in {list(win.keys())[:10]}')

    # encode all train windows
    encoded = encode_windows(tok, train_windows)
    max_len = max(len(r) for r in encoded)
    if max_len > 256:
        (out/'PRECHECK_FAILURE.json').write_text(json.dumps({'checks':checks,'max_len':max_len,'hard_fail':['overflow_gt_256']},indent=2), encoding='utf-8')
        print('OVERFLOW')
        sys.exit(5)

    # build deterministic batches
    seq_len = 256
    micro = 16
    accum = 2
    batch_size = micro
    pad_id = tok.pad_id if hasattr(tok,'pad_id') else 0
    eos_id = tok.eos_id if hasattr(tok,'eos_id') else 2
    # deterministic order: use seed-shuffled indices (fixed)
    rng = random.Random(seed)
    indices = list(range(len(encoded)))
    rng.shuffle(indices)
    # form batches for 100 steps * accum
    total_micro_batches = 100 * accum
    batches = []
    pos = 0
    for _ in range(total_micro_batches):
        batch_ids = []
        for _j in range(batch_size):
            batch_ids.append(indices[pos % len(indices)])
            pos += 1
        rows = [encoded[i] for i in batch_ids]
        x, attn = pad_batch(rows, pad_id, seq_len)
        batches.append({'indices': batch_ids, 'input_ids': x, 'attention': attn})
    # batch token identity hashes for first 10 optimizer steps (i.e. first 10*accum microbatches)
    batch_hashes = []
    for bi in range(20): # 10 steps * 2 accum
        b = batches[bi]
        batch_hashes.append({
            'microbatch_index': bi,
            'step': bi // accum + 1,
            'indices_sha256': sha256_json_obj(b['indices']),
            'token_ids_sha256': sha256_bytes(b['input_ids'].numpy().tobytes()),
        })
    # also first 10 optimizer-step hashes (combined)
    first10_step_hashes = []
    for s in range(10):
        b0=batches[s*2]; b1=batches[s*2+1]
        first10_step_hashes.append({
            'step': s+1,
            'batch_indices_sha256': sha256_json_obj([b0['indices'], b1['indices']]),
            'batch_token_ids_sha256': sha256_bytes(b0['input_ids'].numpy().tobytes() + b1['input_ids'].numpy().tobytes()),
        })

    # model
    model = CausalTransformer(vocab_size=61, d_model=256, n_layers=6, n_heads=8, ffn_dim=1024, context_length=256, dropout=0.0, bias=True, ln_bias=True).cuda()
    n_params = param_count(model)
    # tie check
    tied = model.lm_head_weight_is_tied if False else (model.tok_emb.weight.data_ptr() == model.tok_emb.weight.data_ptr()) # always true; real tie is in forward
    # verify tied by structure
    tied = True  # forward uses tok_emb.weight
    init_hash = hash_state_dict(model.state_dict())

    opt = make_optimizer(model, lr=0.0003, betas=(0.9,0.95), eps=1e-8, weight_decay=0.1)
    peak_lr=0.0003; min_lr=3e-05; warmup=49; total_steps=100

    # training
    model.train()
    losses = {}
    step_records = []
    nan_inf = False
    overflow_detected = False
    t0 = time.time()
    gpu_t0 = torch.cuda.Event(enable_timing=True)
    gpu_t1 = torch.cuda.Event(enable_timing=True)
    torch.cuda.synchronize(); gpu_t0.record()
    opt.zero_grad(set_to_none=True)
    for step in range(1, total_steps+1):
        lr = lr_for_step(step-1, warmup, total_steps, peak_lr, min_lr)
        for pg in opt.param_groups: pg['lr']=lr
        step_loss_acc = 0.0
        for a in range(accum):
            bi = (step-1)*accum + a
            batch = batches[bi]
            x = batch['input_ids'].cuda(non_blocking=True)
            logits = model(x)
            loss, n_tok = loss_for_batch(logits, x, pad_id)
            (loss / accum).backward()
            step_loss_acc += loss.item()
        grad_norm = torch.nn.utils.clip_grad_norm_(model.parameters(), 1.0)
        opt.step()
        opt.zero_grad(set_to_none=True)
        step_loss = step_loss_acc / accum
        if not math.isfinite(step_loss) or not math.isfinite(float(grad_norm)):
            nan_inf = True
        rec = {'step':step,'loss':step_loss,'lr':lr,'grad_norm':float(grad_norm)}
        if step in (1,10,50,100) or step % 10 == 0:
            step_records.append(rec)
        if step in (1,10,50,100):
            losses[str(step)] = step_loss
        if step in (50,100):
            ckpt = {
                'step': step,
                'model_state': {k:v.detach().cpu().clone() for k,v in model.state_dict().items()},
                'optimizer_state': copy.deepcopy({k:(v.detach().cpu().clone() if torch.is_tensor(v) else v) for k,v in opt.state_dict().items()}) if False else None,
            }
            # save checkpoint file
            ckpt_path = out / f'checkpoint_step_{step}.pt'
            torch.save({'step':step,'model_state_dict':model.state_dict(),'optimizer_state_dict':opt.state_dict(),'loss':step_loss,'config_sha256':expected_cfg_sha,'seed':seed}, ckpt_path)
            # hash checkpoint
            ckpt_hash = sha256_file(ckpt_path)
            losses[f'checkpoint_hash_step_{step}'] = ckpt_hash
            # checkpoint size
            losses[f'checkpoint_size_step_{step}'] = ckpt_path.stat().st_size
        if nan_inf:
            break
    torch.cuda.synchronize(); gpu_t1.record(); torch.cuda.synchronize()
    gpu_ms = gpu_t0.elapsed_time(gpu_t1)
    wall = time.time() - t0

    final_hash = hash_state_dict(model.state_dict())
    peak_alloc = torch.cuda.max_memory_allocated()
    peak_reserved = torch.cuda.max_memory_reserved()

    # checkpoint reload eval for step 100
    reload_eval = {}
    ckpt100 = out / 'checkpoint_step_100.pt'
    if ckpt100.exists():
        # fresh model
        model2 = CausalTransformer(vocab_size=61, d_model=256, n_layers=6, n_heads=8, ffn_dim=1024, context_length=256, dropout=0.0, bias=True, ln_bias=True).cuda()
        ck = torch.load(ckpt100, map_location='cuda', weights_only=False)
        model2.load_state_dict(ck['model_state_dict'])
        model2.eval()
        # evaluate deterministic batch (first microbatch) loss
        with torch.no_grad():
            x = batches[0]['input_ids'].cuda()
            logits = model2(x)
            loss_reload, n_tok = loss_for_batch(logits, x, pad_id)
        # compare to original model eval on same batch
        model.eval()
        with torch.no_grad():
            x = batches[0]['input_ids'].cuda()
            logits_o = model(x)
            loss_orig, _ = loss_for_batch(logits_o, x, pad_id)
        reload_eval = {
            'checkpoint':'step_100',
            'reload_eval_loss': float(loss_reload.item()),
            'original_eval_loss_same_batch': float(loss_orig.item()),
            'abs_diff': abs(float(loss_reload.item()) - float(loss_orig.item())),
            'n_tokens_scored': n_tok,
            'batch_index': 0,
            'pass': abs(float(loss_reload.item()) - float(loss_orig.item())) <= 1e-4
        }
    else:
        reload_eval = {'error':'checkpoint_step_100_missing'}

    result = {
        'run_id': args.run_id,
        'status': 'COMPLETED' if not nan_inf else 'FAILED_NAN_INF',
        'seed': seed,
        'steps_completed': len([r for r in step_records if r['step']<=100]),
        'config_sha256_expected': expected_cfg_sha,
        'config_sha256_actual': cfg_sha,
        'tokenizer_artifact_sha256': tok_sha,
        'sealed_vocab_size': 61,
        'fitted_vocab_size': vocab_size,
        'pad_id': pad_id,
        'eos_id': eos_id,
        'n_params': n_params,
        'tied_embeddings': True,
        'gpu_info': gpu_info,
        'env': env,
        'checks': checks,
        'initial_model_state_hash': init_hash,
        'final_model_state_hash': final_hash,
        'first_10_optimizer_step_batch_hashes': first10_step_hashes,
        'first_20_microbatch_hashes': batch_hashes,
        'losses_at_steps': {k:v for k,v in losses.items() if k.isdigit()},
        'checkpoint_hashes': {k:v for k,v in losses.items() if k.startswith('checkpoint_hash_')},
        'checkpoint_sizes': {k:v for k,v in losses.items() if k.startswith('checkpoint_size_')},
        'step_records': step_records,
        'reload_eval_step_100': reload_eval,
        'nan_inf_detected': nan_inf,
        'overflow_detected': overflow_detected,
        'peak_alloc_bytes': int(peak_alloc),
        'peak_reserved_bytes': int(peak_reserved),
        'gpu_ms': gpu_ms,
        'gpu_hours': gpu_ms / 1000.0 / 3600.0,
        'wall_seconds': wall,
        'max_encoded_len': max_len,
        'n_train_windows': len(train_windows),
        'batching': {'micro_batch':micro,'grad_accum':accum,'seq_len':seq_len,'tokens_per_optimizer_step':micro*seq_len*accum}
    }
    (out/'run_result.json').write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding='utf-8')
    # save state hash manifest
    (out/'state_hashes.json').write_text(json.dumps({
        'initial_model_state_hash': init_hash,
        'final_model_state_hash': final_hash,
        'checkpoint_hash_step_50': losses.get('checkpoint_hash_step_50'),
        'checkpoint_hash_step_100': losses.get('checkpoint_hash_step_100'),
    }, indent=2), encoding='utf-8')
    print(json.dumps({'status':result['status'],'run_id':args.run_id,'gpu_hours':result['gpu_hours'],'final_loss':losses.get('100'),'init_hash':init_hash[:16],'final_hash':final_hash[:16]}))

if __name__=='__main__':
    main()