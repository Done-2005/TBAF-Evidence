
import json, hashlib, sys, os, platform
from pathlib import Path

def sha256_file(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def canonical_json(obj): return json.dumps(obj, sort_keys=True, separators=(',',':'), ensure_ascii=False)

def build_windows(text, window_words):
    words=text.split(); out=[]
    for i in range(0,len(words),window_words):
        chunk=words[i:i+window_words]
        if chunk: out.append(' '.join(chunk))
    return out

class SimpleCtx:
    def __init__(self, workspace_root): self.workspace_root=Path(workspace_root)
    def artifact_path(self, rel):
        p=self.workspace_root/rel
        if p.exists(): return p
        p2=self.workspace_root/'RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001'/rel
        if p2.exists(): return p2
        return p

def main():
    ws=Path(r"<user_home>/RTF-V5")
    phase=ws/'RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001'
    tbaf=phase/'TBAF'
    sys.path.insert(0,str(tbaf))
    sys.path.insert(0,str(tbaf/'tokenizer_adapters'))

    ident=json.loads((tbaf/'evidence/tokenizer_identity/tokenizer_identity.json').read_text(encoding='utf-8'))
    arms=ident['arms']
    if isinstance(arms, dict): arms=list(arms.values())
    cfg=json.loads((phase/'TBAF_PHASE4_FINAL_READINESS_001'/'RESOLVED_MODEL_CONFIGURATION.json').read_text(encoding='utf-8'))
    lock=json.loads((phase/'TBAF_PHASE4G_PREREGISTRATION_LOCK_001'/'PREREGISTRATION_LOCK.json').read_text(encoding='utf-8'))

    train_text=(tbaf/'corpus/data/train.txt').read_text(encoding='utf-8')
    fit_docs_32=build_windows(train_text,32)
    fit_docs_32_sha=sha256_file_bytes = hashlib.sha256(canonical_json(fit_docs_32).encode()).hexdigest()

    win=json.loads((phase/'TBAF_PHASE3C_ISOLATED_ENVIRONMENTS_001/windows_36.json').read_text(encoding='utf-8'))
    train36=win['train']; val36=win['validation']; test36=win['test']

    # hash checks
    checks={}
    checks['config_sha256']=hashlib.sha256(json.dumps({k:v for k,v in cfg['resolved_config'].items() if k!='config_sha256'}, sort_keys=True, separators=(',',':'), ensure_ascii=False).encode()).hexdigest()
    checks['config_sha256_expected']='1c1c2308b10a5b9bd837d9b69488ab1c45a02fffb4c7a6fafd867a4c232a3ce8'
    checks['config_match']=checks['config_sha256']==checks['config_sha256_expected']
    checks['fit_docs_32_count']=len(fit_docs_32)
    checks['fit_docs_32_total_words']=sum(len(d.split()) for d in fit_docs_32)
    checks['fit_docs_32_sha256']=fit_docs_32_sha
    checks['fit_docs_32_sha_expected']='feae52eeeb94d9192977137c387d4cd3b36411d855f15c330a04b2e6b21059ff'
    checks['fit_docs_32_match']=fit_docs_32_sha==checks['fit_docs_32_sha_expected']
    checks['windows36_sha256']=sha256_file(phase/'TBAF_PHASE3C_ISOLATED_ENVIRONMENTS_001/windows_36.json')
    checks['windows36_sha_expected']='f95d9dd97a9034de4488d68a449cd097c01a06f1f160067d88843c5b3ca98ad6'
    checks['windows36_match']=checks['windows36_sha256']==checks['windows36_sha_expected']
    checks['train_sha256']=sha256_file(tbaf/'corpus/data/train.txt')
    checks['val_sha256']=sha256_file(tbaf/'corpus/data/validation.txt')
    checks['test_sha256']=sha256_file(tbaf/'corpus/data/test.txt')
    checks['train_match']=checks['train_sha256']=='b56169677a09ecf2e8c31b88b2df40f1c889e545945da712aaffb3d850a26d16'
    checks['val_match']=checks['val_sha256']=='a39996815f6706d406cc0f029313a50e375dcfadd31a992b03f216e5d36022c0'
    checks['test_match']=checks['test_sha256']=='fd39642b93f31c6f919e754828c760733008cc51d81cbabc50494768d0e316e7'
    checks['identity_source_sha256']=sha256_file(tbaf/'evidence/tokenizer_identity/tokenizer_identity.json')
    checks['identity_source_match']=checks['identity_source_sha256']=='3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7'
    checks['lock_id']=lock.get('lock_id')
    checks['lock_status']=lock.get('status')

    # 36-word window gate (structure/overflow) - model windowing remains 36
    def max_len(tok, windows):
        mx=0
        for w in windows:
            ids=tok.encode(w)
            if hasattr(ids,'tolist'): ids=ids.tolist()
            mx=max(mx,len(ids))
        return mx

    results=[]
    for a in arms:
        arm=a['arm_id']
        row={'arm_id':arm,'adapter':a.get('adapter')}
        # artifact hash
        rel=a['artifact']['path']
        art=None
        for cand in [ws/rel, phase/rel, tbaf/rel]:
            if cand.exists(): art=cand; break
        row['artifact_path']=str(art) if art else rel
        row['artifact_exists']=art is not None and art.exists()
        row['artifact_sha256']=sha256_file(art) if art and art.exists() else None
        row['artifact_sha_expected']=a['artifact'].get('actual_sha256')
        row['artifact_match']=row['artifact_sha256']==row['artifact_sha_expected']

        # load & fit using canonical 32-word protocol
        if arm=='char_reference':
            from tokenizer_adapters.reference_char import CharTokenizer
            tok=CharTokenizer(); tok.fit(fit_docs_32)
        elif arm=='bpe_reference':
            import importlib.util
            spec=importlib.util.spec_from_file_location('bpe_tokenizer', str(tbaf/'tokenizer_adapters/vendor/bpe_tokenizer.py'))
            mod=importlib.util.module_from_spec(spec); spec.loader.exec_module(mod)
            tok=mod.ByteBpeTokenizer(target_vocab_size=2048); tok.fit(fit_docs_32)
        elif arm in ('rtf_published','rtf_candidate'):
            ctx=SimpleCtx(ws)
            definition={'arm_id':arm,'id':arm,'name':a.get('package',''),'role':a.get('role'),'adapter':a.get('adapter'),'artifact':a['artifact']['path'],'artifact_sha256':a['artifact']['actual_sha256'],'tokenizer_kind':'atoms','package':a.get('package'),'version':a.get('version'),'identity_status':a.get('identity_status'),'required':a.get('required',True),'notes':a.get('notes',[])}
            from tokenizer_adapters.rtf_adapter import RTFWheelAdapter
            tok=RTFWheelAdapter(definition,ctx); tok.load(); tok.fit(list(fit_docs_32))
        elif arm=='aww_candidate':
            ctx=SimpleCtx(ws)
            aww_cfg=a.get('config') or {'atomic_whole_word': True, 'bpe_merges': False, 'byte_fallback': False, 'dynamic_vocab': False, 'strict_decode': True, 'unicode_normalization': 'NFC', 'unknown_policy': 'unk'}
            definition={'arm_id':arm,'id':arm,'name':a.get('package',''),'role':a.get('role'),'adapter':a.get('adapter'),'artifact':a['artifact']['path'],'artifact_sha256':a['artifact']['actual_sha256'],'config':aww_cfg,'package':a.get('package'),'version':a.get('version'),'identity_status':a.get('identity_status'),'required':a.get('required',True),'notes':a.get('notes',[])}
            from tokenizer_adapters.aww_adapter import AWWWheelAdapter
            tok=AWWWheelAdapter(definition,ctx); tok.load(); tok.fit(list(fit_docs_32))
        else:
            raise RuntimeError(arm)

        v = tok.vocab() if callable(tok.vocab) else tok.vocab
        v = {str(k):int(val) for k,val in v.items()}
        vsha=hashlib.sha256(canonical_json(v).encode()).hexdigest()
        row['vocab_size']=len(v)
        row['expected_vocab_size']=a.get('vocab_size')
        row['vocab_size_match']=len(v)==a.get('vocab_size')
        row['vocab_sha256']=vsha
        row['expected_vocab_sha256']=a.get('vocab_sha256')
        row['vocab_sha256_match']=vsha==a.get('vocab_sha256')
        row['fit_protocol']={'document_words':32,'split':'train','document_count':len(fit_docs_32),'total_words':sum(len(d.split()) for d in fit_docs_32),'documents_sha256':fit_docs_32_sha}

        # 36-word model-window gate check (max encoded length <= 256)
        row['window36_train_count']=len(train36)
        row['window36_val_count']=len(val36)
        row['window36_test_count']=len(test36)
        row['max_train_len_36w']=max_len(tok, train36)
        row['max_val_len_36w']=max_len(tok, val36)
        row['max_test_len_36w']=max_len(tok, test36)
        row['window36_overflow']=(row['max_train_len_36w']>256 or row['max_val_len_36w']>256 or row['max_test_len_36w']>256)
        row['window36_gate_pass']=(row['window36_train_count']==267 and row['window36_val_count']==34 and row['window36_test_count']==34 and not row['window36_overflow'])

        if hasattr(tok,'close'):
            try: tok.close()
            except: pass
        results.append(row)

    all_vocab_ok=all(r['vocab_size_match'] and r['vocab_sha256_match'] and r['artifact_match'] for r in results)
    all_window_ok=all(r['window36_gate_pass'] for r in results)
    out={'schema':'tbaf.phase4i.preflight_results.v1','checks':checks,'arms':results,'all_vocab_identity_ok':all_vocab_ok,'all_window36_gate_ok':all_window_ok,'all_ok':all_vocab_ok and all_window_ok and checks['config_match'] and checks['fit_docs_32_match'] and checks['windows36_match'] and checks['train_match'] and checks['val_match'] and checks['test_match'] and checks['identity_source_match']}
    base=phase/'TBAF_PHASE4I_FIT_PROTOCOL_ALIGNMENT_001'
    (base/'PREFLIGHT_RESULTS.json').write_text(json.dumps(out, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
    # identity comparison
    comp={'schema':'tbaf.phase4i.identity_comparison.v1','arms':[{ 'arm_id':r['arm_id'],'artifact_match':r['artifact_match'],'expected_vocab_size':r['expected_vocab_size'],'actual_vocab_size':r['vocab_size'],'vocab_size_match':r['vocab_size_match'],'expected_vocab_sha256':r['expected_vocab_sha256'],'actual_vocab_sha256':r['vocab_sha256'],'vocab_sha256_match':r['vocab_sha256_match'],'fit_protocol':r['fit_protocol'],'window36_gate_pass':r['window36_gate_pass']} for r in results], 'all_pass':all_vocab_ok and all_window_ok}
    (base/'IDENTITY_COMPARISON.json').write_text(json.dumps(comp, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
    print(json.dumps({'all_ok':out['all_ok'],'all_vocab_identity_ok':all_vocab_ok,'all_window36_gate_ok':all_window_ok}))

if __name__=='__main__':
    main()
