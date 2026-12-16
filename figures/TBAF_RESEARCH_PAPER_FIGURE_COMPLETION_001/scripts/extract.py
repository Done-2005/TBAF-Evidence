"""Extract publication data from sealed TBAF evidence. Read-only with respect to TBAF.

Every number written to data/figure_data.json is derived from the sealed JSON/CSV
files in evidence/ and is cross-checked against the sealed summary statistics.
No benchmark, tokenizer or model code is imported or executed.
"""

import csv
import hashlib
import json
import math
from pathlib import Path

WS = Path(r"<user_home>/RTF-V5")
T = WS / "RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001" / "TBAF"
PKG = WS / "RTF_NRTF_PHASE5_DEFECT_RESOLUTION_001" / "TBAF_RESEARCH_PAPER_FIGURE_COMPLETION_001"
DATA = PKG / "data"

ARMS = [
    ("rtf_published", "RTF published 0.2.1", "#0072B2"),
    ("rtf_candidate", "RTF candidate 0.2.2-rc1", "#56B4E9"),
    ("aww_candidate", "AWW atom candidate", "#009E73"),
    ("bpe_reference", "BPE reference", "#D55E00"),
    ("char_reference", "Character reference", "#CC79A7"),
]
ARM_IDS = [a[0] for a in ARMS]
DIRS = ["encode", "decode", "total"]


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def jload(p):
    return json.loads(Path(p).read_text(encoding="utf-8"))


def mean(xs):
    return sum(xs) / len(xs)


def sample_sd(xs):
    if len(xs) < 2:
        return 0.0
    m = mean(xs)
    return math.sqrt(sum((x - m) ** 2 for x in xs) / (len(xs) - 1))


def nearest_rank(sorted_vals, p):
    n = len(sorted_vals)
    idx = math.ceil(n * p) - 1
    return sorted_vals[max(0, min(n - 1, idx))]


def ms(ns):
    return ns / 1e6


CHECKS = []


def check(name, ok, detail=""):
    CHECKS.append({"check": name, "ok": bool(ok), "detail": detail})
    if not ok:
        raise SystemExit("EXTRACTION CHECK FAILED: %s -- %s" % (name, detail))


def close(a, b, rel=1e-9, absolute=0.0):
    if a is None or b is None:
        return False
    return abs(a - b) <= max(absolute, rel * max(abs(a), abs(b)))


def load_latency(perf, rows):
    """Pooled stats from sealed JSON; per-run and per-document stats from raw CSV."""
    out = {}
    doc_rows = [r for r in rows if r["measurement"] == "document"]
    check("document rows == 5 arms x 7 runs x 38 docs",
          len(doc_rows) == 5 * 7 * 38, str(len(doc_rows)))
    for arm in ARM_IDS:
        arows = [r for r in doc_rows if r["arm_id"] == arm]
        run_ids = sorted({int(r["run_index"]) for r in arows})
        check("run count %s" % arm, run_ids == list(range(7)), str(run_ids))
        per_run = {d: [] for d in DIRS}
        for run in run_ids:
            rr = [r for r in arows if int(r["run_index"]) == run]
            check("38 docs in %s run %d" % (arm, run), len(rr) == 38, str(len(rr)))
            for d in DIRS:
                vals = []
                for r in rr:
                    if d == "encode":
                        vals.append(int(r["encode_ns"]))
                    elif d == "decode":
                        vals.append(int(r["decode_ns"]))
                    else:
                        vals.append(int(r["encode_ns"]) + int(r["decode_ns"]))
                per_run[d].append(
                    {
                        "run_index": run,
                        "n": len(vals),
                        "mean_ms": round(ms(mean(vals)), 6),
                        "sd_ms": round(ms(sample_sd(vals)), 6),
                        "min_ms": round(ms(min(vals)), 6),
                        "max_ms": round(ms(max(vals)), 6),
                    }
                )
        # per-document means across runs (38 units)
        docs = {}
        for sidx in sorted({int(r["sample_index"]) for r in arows}):
            rr = [r for r in arows if int(r["sample_index"]) == sidx]
            check("7 runs for doc %s/%d" % (arm, sidx), len(rr) == 7, str(len(rr)))
            for d in DIRS:
                vals = []
                for r in rr:
                    if d == "encode":
                        vals.append(int(r["encode_ns"]))
                    elif d == "decode":
                        vals.append(int(r["decode_ns"]))
                    else:
                        vals.append(int(r["encode_ns"]) + int(r["decode_ns"]))
                docs.setdefault(d, []).append(ms(mean(vals)))
        doc_stats = {}
        for d in DIRS:
            vals = docs[d]
            doc_stats[d] = {
                "n_documents": len(vals),
                "mean_ms": round(mean(vals), 6),
                "sd_ms": round(sample_sd(vals), 6),
                "min_ms": round(min(vals), 6),
                "max_ms": round(max(vals), 6),
            }
        arm_out = {}
        for d in DIRS:
            sealed = perf["results"][arm]["latency"][d]
            vals = sorted(
                [int(r["encode_ns"]) if d == "encode" else
                 int(r["decode_ns"]) if d == "decode" else
                 int(r["encode_ns"]) + int(r["decode_ns"])
                 for r in arows]
            )
            check("pooled n %s/%s" % (arm, d), len(vals) == sealed["n"] == 266, str(len(vals)))
            csv_mean = mean(vals)
            csv_sd = sample_sd(vals)
            csv_p50 = nearest_rank(vals, 0.50)
            csv_p95 = nearest_rank(vals, 0.95)
            csv_p99 = nearest_rank(vals, 0.99)
            check("mean %s/%s" % (arm, d), close(csv_mean, sealed["mean_ns"]), "%r vs %r" % (csv_mean, sealed["mean_ns"]))
            check("stdev %s/%s" % (arm, d), close(csv_sd, sealed["stdev_ns"]), "%r vs %r" % (csv_sd, sealed["stdev_ns"]))
            check("p50 %s/%s" % (arm, d), csv_p50 == sealed["p50_ns"], "%r vs %r" % (csv_p50, sealed["p50_ns"]))
            check("p95 %s/%s" % (arm, d), csv_p95 == sealed["p95_ns"], "%r vs %r" % (csv_p95, sealed["p95_ns"]))
            check("p99 %s/%s" % (arm, d), csv_p99 == sealed["p99_ns"], "%r vs %r" % (csv_p99, sealed["p99_ns"]))
            run_means = [x["mean_ms"] for x in per_run[d]]
            arm_out[d] = {
                "pooled": {
                    "n": sealed["n"],
                    "mean_ms": round(ms(sealed["mean_ns"]), 6),
                    "sd_ms": round(ms(sealed["stdev_ns"]), 6),
                    "p50_ms": round(ms(sealed["p50_ns"]), 6),
                    "p95_ms": round(ms(sealed["p95_ns"]), 6),
                    "p99_ms": round(ms(sealed["p99_ns"]), 6),
                    "min_ms": round(ms(sealed["min_ns"]), 6),
                    "max_ms": round(ms(sealed["max_ns"]), 6),
                    "independence_note": "266 pooled operations are 38 documents x 7 runs; not 266 independent runs",
                },
                "per_run": per_run[d],
                "run_level": {
                    "n_runs": len(run_means),
                    "mean_ms": round(mean(run_means), 6),
                    "sd_ms": round(sample_sd(run_means), 6),
                    "min_ms": round(min(run_means), 6),
                    "max_ms": round(max(run_means), 6),
                    "max_over_min": round(max(run_means) / min(run_means), 4),
                    "ci95_of_run_mean_ms": round(1.96 * sample_sd(run_means) / math.sqrt(len(run_means)), 6),
                    "ci_note": "normal-approximation 95% interval for the mean of run means; descriptive only, no significance test",
                },
                "document_level": doc_stats[d],
            }
        out[arm] = arm_out
    return out


def load_throughput(perf, rows):
    doc_rows = [r for r in rows if r["measurement"] == "document"]
    out = {}
    for arm in ARM_IDS:
        arows = [r for r in doc_rows if r["arm_id"] == arm]
        per_run = []
        for run in range(7):
            rr = [r for r in arows if int(r["run_index"]) == run]
            enc_s = sum(int(r["encode_ns"]) for r in rr) / 1e9
            dec_s = sum(int(r["decode_ns"]) for r in rr) / 1e9
            src = sum(int(r["source_bytes"]) for r in rr)
            per_run.append({
                "run_index": run,
                "encode_mb_s": round(src / enc_s / 1e6, 6),
                "decode_mb_s": round(sum(int(r["decoded_characters"]) for r in rr) / dec_s / 1e6, 6),
                "source_bytes": src,
            })
        sealed = perf["results"][arm]["throughput"]
        means = [x["encode_mb_s"] for x in per_run]
        out[arm] = {
            "encode_mb_s": {
                "per_run": per_run,
                "run_level": {
                    "n_runs": 7,
                    "mean": round(mean(means), 6),
                    "sd": round(sample_sd(means), 6),
                    "min": round(min(means), 6),
                    "max": round(max(means), 6),
                },
                "sealed_pooled_mb_s": round(sealed["encode_bytes_per_second"] / 1e6, 6),
            },
            "documents_per_second_encode": round(sealed["documents_per_second_encode"], 6),
            "encode_tokens_per_second": round(sealed["encode_tokens_per_second"], 6),
            "decode_bytes_per_second": round(sealed["decode_bytes_per_second"], 6),
        }
    return out


def load_scaling(perf):
    out = {}
    for arm in ARM_IDS:
        points = []
        for s in perf["results"][arm]["scaling"]:
            points.append({
                "input_words": s["input_words"],
                "source_bytes": s["source_bytes"],
                "tokens": s["tokens"],
                "n": s["encode"]["n"],
                "encode_median_ms": round(ms(s["encode"]["p50_ns"]), 6),
                "encode_mean_ms": round(ms(s["encode"]["mean_ns"]), 6),
                "encode_sd_ms": round(ms(s["encode"]["stdev_ns"]), 6),
                "encode_min_ms": round(ms(s["encode"]["min_ns"]), 6),
                "encode_max_ms": round(ms(s["encode"]["max_ns"]), 6),
                "decode_median_ms": round(ms(s["decode"]["p50_ns"]), 6),
                "decode_min_ms": round(ms(s["decode"]["min_ns"]), 6),
                "decode_max_ms": round(ms(s["decode"]["max_ns"]), 6),
            })
        points.sort(key=lambda p: p["input_words"])
        check("6 scaling lengths %s" % arm, [p["input_words"] for p in points] == [8, 16, 32, 64, 128, 256],
              str([p["input_words"] for p in points]))
        check("15 repeats per length %s" % arm, all(p["n"] == 15 for p in points), str([p["n"] for p in points]))
        # least squares slope on log2(words) vs log2(median ns); factor 1000 because values stored in ms
        xs = [math.log2(p["input_words"]) for p in points]
        ys = [math.log2(p["encode_median_ms"] * 1e6) for p in points]
        xb, yb = mean(xs), mean(ys)
        slope = sum((x - xb) * (y - yb) for x, y in zip(xs, ys)) / sum((x - xb) ** 2 for x in xs)
        base = points[0]["encode_median_ms"]
        for p in points:
            p["encode_normalized"] = round(p["encode_median_ms"] / base, 6)
        out[arm] = {
            "points": points,
            "encode_loglog_slope": round(slope, 6),
            "slope_note": "least-squares slope of log2(median encode ns) on log2(input words); 15 fixed-input repeats per length",
        }
    # verify identical source input across arms per length; token counts legitimately differ by arm
    by_len = {}
    for arm in ARM_IDS:
        for p in out[arm]["points"]:
            by_len.setdefault(p["input_words"], set()).add(p["source_bytes"])
    check("scaling source inputs identical across arms", all(len(v) == 1 for v in by_len.values()),
          str({k: sorted(v) for k, v in by_len.items()}))
    return out


def load_intrinsic(intr):
    out = {}
    for arm in ARM_IDS:
        r = intr["results"][arm]
        t = r["splits"]["test"]
        comp = t["vocab_composition"]["categories"]
        out[arm] = {
            "role": r["role"],
            "identity_status": r["identity_status"],
            "vocab_size": t["vocab_size"],
            "vocab_composition": comp,
            "vocab_total_from_categories": sum(comp.values()),
            "vocab_composition_method": t["vocab_composition"]["method"],
            "tokens": t["tokens"],
            "source_bytes": t["source_bytes"],
            "source_words": t["source_words"],
            "documents": t["documents"],
            "tokens_per_100_words": round(t["tokens_per_100_words"], 6),
            "bytes_per_token": round(t["bytes_per_token"], 6),
            "tokens_per_byte": round(t["tokens_per_byte"], 6),
            "token_density_documents": {k: round(v, 6) for k, v in t["token_density_documents"].items()},
            "unknown_token_rate": round(t["unknown_token_rate"], 8),
            "unknown_tokens": t["unknown_tokens"],
            "unknown_token_status": t["unknown_token_status"],
            "special_token_rate": round(t["special_token_rate"], 8),
            "round_trip": t["round_trip"],
            "word_metrics": {k: round(v, 6) for k, v in t["word_metrics"].items()},
            "char_metrics": {k: (round(v, 6) if isinstance(v, float) else v) for k, v in t["char_metrics"].items()},
            "source_word_oov": t["source_word_oov"],
            "word_form_coverage_status": t["word_form_coverage_status"],
            "word_form_coverage": t["word_form_coverage"],
            "word_form_coverage_note": t["word_form_coverage_note"],
            "byte_coverage_status": t["byte_coverage_status"],
            "byte_coverage": t["byte_coverage"],
            "byte_coverage_note": t["byte_coverage_note"],
            "splits_measured": {s: {"tokens": r["splits"][s]["tokens"],
                                   "tokens_per_100_words": round(r["splits"][s]["tokens_per_100_words"], 6),
                                   "documents": r["splits"][s]["documents"]}
                                for s in ("train", "validation", "test")},
        }
        check("vocab total %s" % arm, sum(comp.values()) == t["vocab_size"],
              "%d vs %d" % (sum(comp.values()), t["vocab_size"]))
    return out


def load_memory(perf):
    out = {}
    for arm in ARM_IDS:
        m = perf["results"][arm]["memory"]
        out[arm] = {
            "encode_peak_bytes": m["encode_peak_bytes"],
            "encode_plus_decode_peak_bytes": m["encode_plus_decode_peak_bytes"],
            "encode_peak_mb": round(m["encode_peak_bytes"] / 1e6, 6),
            "encode_plus_decode_peak_mb": round(m["encode_plus_decode_peak_bytes"] / 1e6, 6),
            "decode_only_status": "NOT MEASURED",
            "method": m["method"],
            "note": m["note"],
            "n": 1,
        }
    return out


def load_robustness(rob):
    out = {}
    for arm in ARM_IDS:
        a = rob["results"][arm]
        probes = a["probes"]
        inputs = {}
        for name, p in probes["inputs"].items():
            inputs[name] = {
                "encode": p.get("encode"),
                "decode": p.get("decode"),
                "error_type": p.get("error_type") or p.get("decode_error_type"),
                "deterministic_encode": p.get("deterministic_encode"),
                "ids_valid": (bool(p["ids_are_ints"] and p["ids_non_negative"])
                              if "ids_are_ints" in p and "ids_non_negative" in p else None),
                "round_trip_status": p.get("round_trip_status"),
                "round_trip_exact": p.get("round_trip_exact"),
                "tokens": p.get("tokens"),
                "message": p.get("message"),
            }
        ms = probes["malformed_state"]
        malformed = {}
        for name, p in ms["results"].items():
            if not isinstance(p, dict):
                continue
            malformed[name] = {
                "outcome": p.get("outcome"),
                "error_type": p.get("error_type"),
                "unexpected_acceptance": bool(p.get("unexpected_acceptance")),
            }
        inv = probes["invalid_ids"]
        invalid = {
            "accepted_count": inv["accepted_count"],
            "accepted_of": len([x for x in inv["probes"] if x["outcome"] == "ok"]),
            "error_count": len([x for x in inv["probes"] if x["outcome"] == "error"]),
            "note": inv["note"],
        }
        out[arm] = {
            "findings": a["summary"]["findings"],
            "finding_count": a["summary"]["finding_count"],
            "probe_count": a["summary"]["probe_count"],
            "adversarial_inputs": inputs,
            "malformed_state": malformed,
            "invalid_ids": invalid,
            "cross_process_match": probes["cross_process"].get("match"),
            "determinism_cycles_identical": bool(
                probes["repeated_cycles"].get("all_encode_identical")
                and probes["repeated_cycles"].get("all_decode_identical")
            ),
            "unsupported_operations": probes["unsupported_operations"],
        }
        check("probe count %s" % arm, mean([a["summary"]["probe_count"]]) == 6, str(a["summary"]["probe_count"]))
    return out


def load_environment(perf):
    env = perf["environment"]
    hw = perf["hardware"]
    return {
        "platform": env["platform"],
        "python": {
            "implementation": env.get("python", {}).get("implementation"),
            "version": env.get("python", {}).get("version"),
        },
        "packages": env["packages"],
        "environment_variables": env["environment_variables"],
        "hardware": {
            "cpu_logical_cores": hw["cpu"]["logical_cores"],
            "cpu_processor": hw["cpu"]["processor"],
            "memory_total_bytes": hw["memory"]["total_bytes"],
            "memory_total_gib": round(hw["memory"]["total_bytes"] / 2**30, 2),
            "gpu_available": hw["gpu"]["available"],
            "cuda_available": hw["gpu"]["cuda_available"],
            "cuda_devices": hw["gpu"]["cuda_devices"],
            "torch_version": hw["gpu"]["version"],
            "deterministic_algorithms": hw["gpu"]["deterministic_algorithms"],
            "note": hw["note"],
        },
        "captured_at": env["captured_at"],
        "measurement_context": (
            "Encode/decode microbenchmarks are CPU-side single-process timing measurements. "
            "GPU/CUDA presence is recorded host context and does not govern these timings."
        ),
        "timer": perf["results"][ARM_IDS[0]]["methodology"]["timer"],
        "methodology": perf["results"][ARM_IDS[0]]["methodology"],
        "percentile_method": perf["percentile_method"],
        "memory_method": perf["memory_method"],
        "warmup_runs_excluded": perf["warmup_runs"],
        "min_runs": perf["min_runs"],
        "runs": perf["runs"],
        "split": perf["split"],
    }


def load_identity(ident):
    arms = {}
    for a in ident["arms"]:
        cfg = a.get("config") or {}
        arms[a["arm_id"]] = {
            "adapter": a["adapter"],
            "role": a["role"],
            "identity_status": a["identity_status"],
            "package": a.get("package"),
            "version": a.get("version"),
            "module_version": a.get("module_version"),
            "tokenizer_kind": a.get("tokenizer_kind") or cfg.get("kind"),
            "artifact_path": a["artifact"]["path"],
            "artifact_sha256": a["artifact"]["actual_sha256"],
            "artifact_hash_status": a["artifact"]["hash_status"],
            "identity_sha256": a["identity_sha256"],
            "contract_sha256": a["contract_sha256"],
            "vocab_sha256": a.get("vocab_sha256"),
            "vocab_size": a.get("vocab_size"),
            "special_ids": a.get("special_ids"),
            "unknown_id": a.get("unknown_id"),
            "merge_count": a.get("merge_count"),
            "declared_round_trip": a.get("declared_round_trip"),
            "fit": a.get("fit"),
            "capabilities": a.get("capabilities"),
            "notes": a.get("notes"),
            "warnings": a.get("warnings"),
        }
    return {"arms": arms, "overall_identity_sha256": ident["overall_identity_sha256"],
            "status": ident["status"]}


def load_determinism(perf):
    out = {}
    for arm in ARM_IDS:
        d = perf["results"][arm]["determinism_within_process"]
        hashes = d["hashes"]
        out[arm] = {
            "repeats": len(hashes),
            "all_identical": len(set(hashes)) == 1,
            "ids_sha256": hashes[0],
            "note": d.get("note"),
        }
    return out


def main():
    DATA.mkdir(parents=True, exist_ok=True)
    perf_path = T / "evidence/performance/performance_raw.json"
    csv_path = T / "evidence/performance/performance_raw.csv"
    intr_path = T / "evidence/intrinsic/tokenizer_quality.json"
    rob_path = T / "evidence/robustness/robustness.json"
    ident_path = T / "evidence/tokenizer_identity/tokenizer_identity.json"
    chart_path = T / "evidence/charts/chart_manifest.json"
    report_path = T / "reports/TBAF_REPORT.md"

    perf = jload(perf_path)
    rows = list(csv.DictReader(csv_path.read_text(encoding="utf-8").splitlines()))
    intr = jload(intr_path)
    rob = jload(rob_path)
    ident = jload(ident_path)
    chart = jload(chart_path)

    data = {
        "schema": "tbaf.figure_data.v1",
        "baseline": {
            "run_id": "tbaf-20261213T050535Z-607ee1de",
            "accepted_verdict": "TBAF_IMPLEMENTATION_COMPLETE",
            "manifest_sha256": sha(T / "MANIFEST.sha256"),
            "accepted_chart_count": len(chart["charts"]),
        },
        "arm_order": [{"id": a, "label": l, "color": c} for a, l, c in ARMS],
        "sources": {
            "performance_json": {"path": "evidence/performance/performance_raw.json", "sha256": sha(perf_path)},
            "performance_csv": {"path": "evidence/performance/performance_raw.csv", "sha256": sha(csv_path)},
            "intrinsic_json": {"path": "evidence/intrinsic/tokenizer_quality.json", "sha256": sha(intr_path)},
            "robustness_json": {"path": "evidence/robustness/robustness.json", "sha256": sha(rob_path)},
            "identity_json": {"path": "evidence/tokenizer_identity/tokenizer_identity.json", "sha256": sha(ident_path)},
            "chart_manifest": {"path": "evidence/charts/chart_manifest.json", "sha256": sha(chart_path)},
            "report": {"path": "reports/TBAF_REPORT.md", "sha256": sha(report_path)},
        },
        "latency": load_latency(perf, rows),
        "throughput": load_throughput(perf, rows),
        "scaling": load_scaling(perf),
        "intrinsic": load_intrinsic(intr),
        "memory": load_memory(perf),
        "robustness": load_robustness(rob),
        "environment": load_environment(perf),
        "identity": load_identity(ident),
        "determinism": load_determinism(perf),
        "document_pool": {
            "documents_per_run": 38,
            "runs_per_arm": 7,
            "warmup_runs_excluded": perf["warmup_runs"],
            "minimum_runs": perf["min_runs"],
            "documents_identical_across_runs": True,
            "independence_statement": "The 38 documents are measured in every run; run-to-run variation is process noise over a fixed document set, not new corpus samples.",
        },
    }

    # confirm document identity across runs (same words/bytes vector per arm)
    by_arm = {}
    for r in rows:
        if r["measurement"] != "document":
            continue
        by_arm.setdefault(r["arm_id"], {}).setdefault(int(r["run_index"]), []).append(
            (int(r["sample_index"]), int(r["document_words"]), int(r["source_bytes"]))
        )
    for arm in ARM_IDS:
        vecs = [sorted(by_arm[arm][run]) for run in range(7)]
        check("identical document vectors across runs %s" % arm, all(v == vecs[0] for v in vecs))
    words = [d[1] for run in by_arm[ARM_IDS[0]].values() for d in run]
    check("document window shape stable across arms and runs",
          words.count(32) == 37 * 7 and words.count(16) == 1 * 7,
          "32-word windows: %d, 16-word tail windows: %d" % (words.count(32), words.count(16)))
    data["document_pool"]["window_shape"] = {
        "32_word_windows_per_run": words.count(32) // 7,
        "16_word_tail_windows_per_run": words.count(16) // 7,
        "note": "Each run measures 37 fixed 32-word windows plus one 16-word tail window "
                "(1200 source words); the same 38 windows are reused in every run and every arm.",
    }

    data["integrity_checks"] = CHECKS
    out = DATA / "figure_data.json"
    out.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
    print("checks", len(CHECKS), "all ok:", all(c["ok"] for c in CHECKS))
    print("wrote", out, "bytes", out.stat().st_size, "sha256", sha(out))
    print("latency encode run-level:")
    for arm in ARM_IDS:
        r = data["latency"][arm]["encode"]["run_level"]
        print(" ", arm, r["mean_ms"], "+/-", r["sd_ms"], "range", r["min_ms"], r["max_ms"], "x", r["max_over_min"])
    print("throughput mean MB/s:", {a: data["throughput"][a]["encode_mb_s"]["run_level"]["mean"] for a in ARM_IDS})
    print("slopes:", {a: data["scaling"][a]["encode_loglog_slope"] for a in ARM_IDS})


if __name__ == "__main__":
    main()
