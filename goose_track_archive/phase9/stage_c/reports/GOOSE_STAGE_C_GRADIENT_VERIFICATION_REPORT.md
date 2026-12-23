# GOOSE_STAGE_C_GRADIENT_VERIFICATION_REPORT
- Generated: 2026-12-03T20:52:43.320687+05:30
- Method: central finite differences, eps=1e-4, atol=2e-3, rtol=1e-2 (small model f64; tolerances recorded).
- Model: cfg vocab=32 seq=16 d_model=16 heads=2 d_ff=32, seq_len=4 sample.

## Representative checks (ALL PASS)
loss3.5538907442019996truetrue
OKtok_embidx19diff1.9681677426719446e-08
OKpos_embidx37diff1.1325571092068998e-08
OKwqidx1diff1.3552813385442342e-12
OKwkidx50diff1.2438499666020397e-12
OKwvidx71diff5.1920037713593103e-11
OKwoidx86diff3.7844713474122216e-11
OKln1_gidx3diff2.582175792631425e-12
OKln1_bidx4diff3.066616405256184e-12
OKw1idx33diff2.6538796160657796e-10
OKw2idx34diff8.373199009148458e-11
OKlnf_gidx0diff1.841242436295687e-12
OKwvocabidx120diff5.739513031510768e-11
OKbvocabidx5diff5.296885152716868e-11
GRAD_PASS=13 GRAD_FAIL=0
ALL_GRAD_PASS


## Coverage
tok_emb, pos_emb, wq, wk, wv, wo, ln1_g, ln1_b, w1, w2, lnf_g, wvocab, bvocab. Gradients flow through embeddings, attention QKV/out, residuals, LN, FFN, vocab projection, softmax CE.
- Evidence: `logs/grad_check/grad_check.out.json`
