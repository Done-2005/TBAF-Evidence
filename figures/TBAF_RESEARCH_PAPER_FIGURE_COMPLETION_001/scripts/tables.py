"""Render tables T01-T09 from data/figure_data.json (Markdown + CSV).

Every numeric cell is copied or directly derived from sealed TBAF evidence. No benchmark,
tokenizer or model code is imported and no new measurement is taken.
"""

import csv
import json
import math
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import meta  # noqa: E402

ROOT = HERE.parent
D = json.loads((ROOT / "data" / "figure_data.json").read_text(encoding="utf-8"))
OUT = ROOT / "tables"

ARMS = [a["id"] for a in D["arm_order"]]
LABEL = {a["id"]: a["label"] for a in D["arm_order"]}

RATE_KEYS = ("unknown_token_rate", "word_form_coverage", "byte_coverage")


def fnum(v, nd=4):
    if v is None:
        return "—"
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, float):
        if v != v:
            return "NaN"
        if abs(v) >= 1e5 or (v != 0 and abs(v) < 1e-3):
            return "%.3e" % v
        s = ("%%.%df" % nd) % v
        if s.startswith("0."):
            s = s
        return s.rstrip("0").rstrip(".") if "." in s else s
    return str(v)


def pct(v, nd=2):
    return "—" if v is None else ("%%.%df%%%%" % nd) % (v * 100.0)


def md_table(cols, rows):
    out = ["| " + " | ".join(cols) + " |",
           "|" + "|".join(["---"] * len(cols)) + "|"]
    for r in rows:
        out.append("| " + " | ".join(str(c) for c in r) + " |")
    return "\n".join(out)


def write_table(tid, cols, rows, notes, csv_cols=None, csv_rows=None):
    m = meta.TABLES[tid]
    OUT.mkdir(parents=True, exist_ok=True)
    md = ROOT / m["md"]
    cp = ROOT / m["csv"]
    src = "; ".join("%s (%s)" % (Path(meta.SOURCES[s]["path"]).name,
                                 meta.SOURCES[s]["sha256"][:12]) for s in m["sources"])
    lines = [
        "# Table %d. %s" % (m["number"], m["title"]),
        "",
        "**Audit items addressed:** %s  " % ", ".join(m["addresses"]),
        "**Metric:** %s  " % m["metric"],
        "**Sources:** %s  " % src,
        "**Sealed run:** `tbaf-20261213T050535Z-607ee1de`  ",
        "**Method:** `scripts/tables.py` from `data/figure_data.json`; 0 new measurements.",
        "",
    ]
    for n in notes:
        lines.append(n)
        lines.append("")
    lines.append(md_table(cols, rows))
    lines.append("")
    lines.append("**Transformations:** " + " ".join(m["transformations"]))
    lines.append("")
    lines.append("**Limitations:** " + " ".join(m["limitations"]))
    lines.append("")
    md.write_text("\n".join(lines), encoding="utf-8", newline="\n")

    with cp.open("w", encoding="utf-8", newline="") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(csv_cols or cols)
        for r in (csv_rows if csv_rows is not None else rows):
            w.writerow(["" if v is None or v == "—" else v for v in r])
    print("%-34s %d rows -> %s" % (tid, len(rows), m["md"]))


# ------------------------------------------------------------------ T01
def table_environment():
    e = D["environment"]
    pf, py, hw = e["platform"], e["python"], e["hardware"]
    gpu = hw
    pkg = {p.split("==")[0]: p.split("==")[1] for p in e["packages"] if "==" in p}
    method = e.get("methodology") or {}
    rows = [
        ("Benchmark run id", D["baseline"]["run_id"]),
        ("Accepted verdict", D["baseline"]["accepted_verdict"]),
        ("TBAF manifest SHA-256", D["baseline"]["manifest_sha256"]),
        ("Environment captured at", e["captured_at"]),
        ("Operating system", "%s %s (%s)" % (pf["system"], pf["release"], pf["version"])),
        ("Platform string", pf["platform"]),
        ("Processor", hw["cpu_processor"]),
        ("Logical cores", hw["cpu_logical_cores"]),
        ("Installed RAM", "%.2f GiB (%d bytes)" % (hw["memory_total_gib"], hw["memory_total_bytes"])),
        ("GPU", ", ".join(hw["cuda_devices"]) if hw.get("cuda_devices") else "not detected"),
        ("CUDA available", fnum(hw.get("cuda_available"))),
        ("Torch version", hw.get("torch_version")),
        ("deterministic_algorithms", fnum(hw.get("deterministic_algorithms"))),
        ("Python", "%s %s" % (py["implementation"], py["version"].split(" ")[0])),
        ("numpy", pkg.get("numpy", "—")),
        ("pyarrow", pkg.get("pyarrow", "—")),
        ("matplotlib", pkg.get("matplotlib", "not installed")),
        ("Timer", e.get("timer", "time.perf_counter_ns")),
        ("Measured runs per arm", e.get("runs", D["document_pool"]["runs_per_arm"])),
        ("Warm-up runs excluded", e.get("warmup_runs_excluded", D["document_pool"]["warmup_runs_excluded"])),
        ("Minimum runs required", e.get("min_runs", D["document_pool"]["minimum_runs"])),
        ("Documents per run", D["document_pool"]["documents_per_run"]),
        ("Windows per run", "37 x 32-word + 1 x 16-word tail (1200 words)"),
        ("Percentile method", e.get("percentile_method", "nearest-rank")),
        ("Garbage collection", method.get("garbage_collection", "—")),
        ("Threading", method.get("threading", "—")),
        ("Measurement unit", method.get("unit", "one fixed-window document")),
        ("Timing scope", e.get("measurement_context", "—")),
    ]
    notes = [
        "Host observations are point-in-time and are not a benchmarked hardware specification. "
        "Absolute times are host-dependent and are not transferable performance claims.",
        "`matplotlib` is not installed in the recorded package set, so the completion package uses a "
        "dependency-free deterministic SVG toolkit.",
    ]
    labeled = [("%s" % k, fnum(v) if not isinstance(v, str) else v) for k, v in rows]
    write_table("table01_environment", ["Item", "Value"], labeled, notes,
                csv_cols=["item", "value"])


# ------------------------------------------------------------------ T02
def table_identity():
    rows = []
    fields = ["role", "identity_status", "adapter", "package", "version", "module_version",
              "tokenizer_kind", "vocab_size", "artifact_path", "artifact_sha256",
              "artifact_hash_status", "identity_sha256", "contract_sha256", "vocab_sha256",
              "unknown_id", "special_ids", "merge_count"]
    for a in ARMS:
        i = D["identity"]["arms"][a]
        for f in fields:
            v = i.get(f)
            if isinstance(v, list):
                v = ", ".join(str(x) for x in v)
            rows.append((LABEL[a], a, f, fnum(v)))
        rt = i.get("declared_round_trip") or {}
        rows.append((LABEL[a], a, "declared_round_trip.contract", rt.get("contract", "—")))
        rows.append((LABEL[a], a, "declared_round_trip.description", rt.get("description", "—")))
    notes = [
        "Hashes attest artifact identity, not tokenizer quality. The published arm is an immutable "
        "released wheel; the candidate arm is explicitly labelled as non-canonical.",
    ]
    write_table("table02_identity", ["Arm", "arm_id", "Field", "Value"], rows, notes,
                csv_cols=["arm", "arm_id", "field", "value"])


# ------------------------------------------------------------------ T03
def stat_block(vals):
    n = len(vals)
    mean = sum(vals) / n
    var = sum((v - mean) ** 2 for v in vals) / (n - 1)
    sd = math.sqrt(var)
    half = 1.96 * sd / math.sqrt(n) if n > 1 else float("nan")
    return n, mean, sd, min(vals), max(vals), half


def table_latency_summary():
    rows = []
    for a in ARMS:
        for direction in ("encode", "decode", "total"):
            st = D["latency"][a][direction]
            p = st["pooled"]
            means = [r["mean_ms"] for r in st["per_run"]]
            n, mean, sd, lo, hi, half = stat_block(means)
            rows.append((
                LABEL[a], a, direction,
                p["n"], fnum(p["mean_ms"], 6), fnum(p["sd_ms"], 6), fnum(p["p50_ms"], 6),
                fnum(p["p95_ms"], 6), fnum(p["p99_ms"], 6), fnum(p["min_ms"], 6),
                fnum(p["max_ms"], 6),
                n, fnum(mean, 6), fnum(sd, 6), fnum(lo, 6), fnum(hi, 6),
                fnum(half, 6), fnum(hi / lo, 3) if lo else "—",
            ))
    notes = [
        "**n = 266 pooled operations = 38 documents x 7 runs, not 266 independent runs.** The 38 "
        "documents are the same in every run; run-level columns treat the 7 run means as the replicate "
        "units. The 95% interval is a descriptive normal approximation, not a population inference.",
    ]
    cols = ["Arm", "arm_id", "Op", "pooled n", "pooled mean", "pooled SD", "p50", "p95", "p99",
            "pooled min", "pooled max", "runs", "run-mean mean", "run-mean SD", "run min",
            "run max", "CI95 half-width", "max/min"]
    csvs = ["arm", "arm_id", "operation", "pooled_n", "pooled_mean_ms", "pooled_sd_ms", "p50_ms",
            "p95_ms", "p99_ms", "pooled_min_ms", "pooled_max_ms", "n_runs", "run_mean_ms",
            "run_sd_ms", "run_min_ms", "run_max_ms", "ci95_half_ms", "max_over_min"]
    write_table("table03_latency_summary", cols, rows, notes, csv_cols=csvs)


# ------------------------------------------------------------------ T04
def table_run_latency():
    rows = []
    for a in ARMS:
        for direction in ("encode", "decode", "total"):
            for r in D["latency"][a][direction]["per_run"]:
                rows.append((LABEL[a], a, direction, r["run_index"], r["n"],
                             fnum(r["mean_ms"], 6), fnum(r["sd_ms"], 6),
                             fnum(r["min_ms"], 6), fnum(r["max_ms"], 6)))
    notes = [
        "Each row summarises 38 document operations in one measured run. Sample SD uses n-1.",
        "Documents are identical across runs, so variation between rows is process noise, not new data.",
    ]
    cols = ["Arm", "arm_id", "Op", "run", "n", "mean ms", "SD ms", "min ms", "max ms"]
    write_table("table04_run_level_latency", cols, rows, notes,
                csv_cols=["arm", "arm_id", "operation", "run_index", "n_documents",
                          "mean_ms", "sd_ms", "min_ms", "max_ms"])


# ------------------------------------------------------------------ T05
def status_pair(status, value, nd=4):
    if status in ("MEASURED", "MEASURED_BY_CONSTRUCTION"):
        return "%s (%.4f)" % (status, value) if value is not None else status
    return status


def table_intrinsic():
    rows, csv_rows = [], []
    for a in ARMS:
        i = D["intrinsic"][a]
        rt = i["round_trip"]
        rt_cell = rt["status"] if rt["status"] == "NOT SUPPORTED" else \
            "%s %s (%d/%d)" % (rt["status"], pct(rt["exact_rate"]), rt["exact_documents"],
                               rt["measured_documents"])
        rows.append((
            LABEL[a], a, i["vocab_size"], i["tokens"], i["source_words"],
            fnum(i["tokens_per_100_words"], 3),
            fnum(i["token_density_documents"]["stdev_tokens_per_100_words"], 3),
            fnum(i["bytes_per_token"], 4), pct(i["unknown_token_rate"], 3),
            rt_cell,
            fnum(i["word_metrics"]["mean_word_multiset_f1"], 6),
            fnum(i["char_metrics"]["mean_char_multiset_f1"], 6),
            fnum(i["char_metrics"]["mean_char_sequence_similarity"], 6),
            status_pair(i["word_form_coverage_status"], i["word_form_coverage"]),
            status_pair(i["byte_coverage_status"], i["byte_coverage"]),
            i["char_metrics"].get("basis", "—"),
        ))
        csv_rows.append((
            LABEL[a], a, i["vocab_size"], i["tokens"], i["source_words"],
            i["tokens_per_100_words"],
            i["token_density_documents"]["stdev_tokens_per_100_words"],
            i["bytes_per_token"], i["unknown_token_rate"], rt["status"],
            rt["exact_rate"] if rt["status"] != "NOT SUPPORTED" else None,
            rt["exact_documents"] if rt["status"] != "NOT SUPPORTED" else None,
            i["word_metrics"]["mean_word_multiset_f1"],
            i["char_metrics"]["mean_char_multiset_f1"],
            i["char_metrics"]["mean_char_sequence_similarity"],
            i["word_form_coverage_status"], i["word_form_coverage"],
            i["byte_coverage_status"], i["byte_coverage"],
            i["char_metrics"].get("basis"),
        ))
    notes = [
        "RTF word and character scores use the sealed derived value-only surface basis (structural "
        "atoms omitted); they are **not** the declared RTF decode contract and must not be read as "
        "source-text reconstruction.",
        "`NOT SUPPORTED` and `NOT APPLICABLE` are kept as text; no numeric zero is substituted.",
    ]
    cols = ["Arm", "arm_id", "Vocab", "Tokens", "Words", "Tokens/100 words",
            "Doc SD tokens/100 words", "Bytes/token", "UNK rate", "Source-text round trip",
            "Word multiset F1", "Char multiset F1", "Char sequence", "Word-form coverage",
            "Byte coverage", "Char metric basis"]
    csvs = ["arm", "arm_id", "vocab_size", "tokens", "source_words", "tokens_per_100_words",
            "sd_tokens_per_100_words", "bytes_per_token", "unknown_token_rate",
            "round_trip_status", "round_trip_exact_rate", "round_trip_exact_documents",
            "word_multiset_f1", "char_multiset_f1", "char_sequence_similarity",
            "word_form_coverage_status", "word_form_coverage", "byte_coverage_status",
            "byte_coverage", "char_metric_basis"]
    write_table("table05_intrinsic_summary", cols, rows, notes, csv_cols=csvs,
                csv_rows=csv_rows)


# ------------------------------------------------------------------ T06
def table_vocab():
    rows = []
    for a in ARMS:
        i = D["intrinsic"][a]
        total = i["vocab_size"]
        seen = 0
        for cat, n in i["vocab_composition"].items():
            seen += n
            rows.append((LABEL[a], a, cat, n, fnum(n / float(total), 6), total))
        rows.append((LABEL[a], a, "TOTAL", seen, fnum(seen / float(total), 6), total))
    notes = [
        "Category names are tokenizer-specific: a RTF `value` atom, an AWW `whole_word_atom`, a BPE "
        "`merge` and a character `character` entry are not equivalent units.",
    ]
    cols = ["Arm", "arm_id", "Category", "Entries", "Share of arm", "Arm total"]
    write_table("table06_vocabulary_composition", cols, rows, notes,
                csv_cols=["arm", "arm_id", "category", "entries", "share", "arm_total"])


# ------------------------------------------------------------------ T07
def table_memory_throughput():
    rows = []
    for a in ARMS:
        mm = D["memory"][a]
        t = D["throughput"][a]
        tr = t["encode_mb_s"]
        rl = tr["run_level"]
        det = D["determinism"][a]
        rows.append((
            LABEL[a], a,
            fnum(mm["encode_peak_mb"], 6), fnum(mm["encode_plus_decode_peak_mb"], 6),
            mm["decode_only_status"], mm["n"],
            fnum(rl["mean"], 6), fnum(rl["sd"], 6), fnum(rl["min"], 6), fnum(rl["max"], 6),
            fnum(tr["sealed_pooled_mb_s"], 6),
            det["repeats"], fnum(det["all_identical"]),
            fnum(D["robustness"][a]["cross_process_match"]), det["ids_sha256"][:16],
        ))
    notes = [
        "Memory is one full-split tracemalloc peak per arm (n=1); it excludes interpreter baseline, "
        "native buffers and process RSS. Decode-only peak is **NOT MEASURED**.",
        "Throughput = 6673 source bytes per run divided by that run's summed encode seconds; the "
        "run-level mean/SD summarise 7 runs.",
        "Determinism is the sealed repeat-hash check (3 repeats) and the cross-process ID-hash "
        "comparison; it is not a timing-determinism claim.",
    ]
    cols = ["Arm", "arm_id", "Encode peak MB", "Encode+decode peak MB", "Decode-only",
            "n", "Throughput mean", "Throughput SD", "Throughput min", "Throughput max",
            "Sealed pooled MB/s", "Repeats", "All identical", "Cross-process match", "ID hash"]
    csvs = ["arm", "arm_id", "encode_peak_mb", "encode_plus_decode_peak_mb",
            "decode_only_status", "n", "throughput_mean_mb_s", "throughput_sd_mb_s",
            "throughput_min_mb_s", "throughput_max_mb_s", "sealed_pooled_mb_s",
            "determinism_repeats", "all_identical", "cross_process_match", "ids_sha256_prefix"]
    write_table("table07_memory_throughput", cols, rows, notes, csv_cols=csvs)


# ------------------------------------------------------------------ T08
def loglog_slope(points, key):
    xs = [math.log(p["input_words"], 2) for p in points]
    ys = [math.log(p[key], 2) for p in points]
    mx = sum(xs) / len(xs)
    my = sum(ys) / len(ys)
    num = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    den = sum((x - mx) ** 2 for x in xs)
    return num / den


def table_scaling():
    rows = []
    for a in ARMS:
        s = D["scaling"][a]
        dec_slope = loglog_slope(s["points"], "decode_median_ms")
        for p in s["points"]:
            rows.append((
                LABEL[a], a, p["input_words"], p["source_bytes"], p["tokens"], p["n"],
                fnum(p["encode_median_ms"], 6), fnum(p["encode_min_ms"], 6),
                fnum(p["encode_max_ms"], 6), fnum(p["decode_median_ms"], 6),
                fnum(p["decode_min_ms"], 6), fnum(p["decode_max_ms"], 6),
                fnum(p["encode_normalized"], 6),
                fnum(s["encode_loglog_slope"], 4), fnum(dec_slope, 4),
            ))
    notes = [
        "6 fixed input lengths x 15 repeats per arm. Repeats reuse one input per length, so min-max "
        "ranges describe timing noise only.",
        "Slopes are least-squares fits of log2(median ns) on log2(input words); the decode slope is "
        "computed here from the sealed decode medians, the encode slope is sealed. With six points "
        "this is a descriptive summary, not an inferred scaling law.",
    ]
    cols = ["Arm", "arm_id", "Words", "Bytes", "Tokens", "n", "Encode median ms",
            "Encode min ms", "Encode max ms", "Decode median ms", "Decode min ms",
            "Decode max ms", "Encode normalised", "Encode slope", "Decode slope"]
    csvs = ["arm", "arm_id", "input_words", "source_bytes", "tokens", "n",
            "encode_median_ms", "encode_min_ms", "encode_max_ms", "decode_median_ms",
            "decode_min_ms", "decode_max_ms", "encode_normalized", "encode_slope", "decode_slope"]
    write_table("table08_scaling", cols, rows, notes, csv_cols=csvs)


# ------------------------------------------------------------------ T09
def table_robustness():
    rows = []
    for a in ARMS:
        r = D["robustness"][a]
        for pb, rec in r["adversarial_inputs"].items():
            rows.append((LABEL[a], a, "adversarial_text", pb, rec["encode"],
                         "", ""))
        for pb, rec in r["malformed_state"].items():
            rows.append((LABEL[a], a, "malformed_state", pb, rec.get("outcome"),
                         fnum(rec.get("unexpected_acceptance")),
                         rec.get("error_type") or ""))
        inv = r["invalid_ids"]
        rows.append((LABEL[a], a, "invalid_ids", "9 probes",
                     "%d accepted / %d errored" % (inv["accepted_count"], inv["error_count"]),
                     "", ""))
        rows.append((LABEL[a], a, "determinism", "repeat cycles",
                     "identical" if D["determinism"][a]["all_identical"] else "DIFFERS", "", ""))
        rows.append((LABEL[a], a, "determinism", "cross-process id hash",
                     "match" if r["cross_process_match"] else "MISMATCH", "", ""))
        for f in r["findings"]:
            rows.append((LABEL[a], a, "finding", f, "", "", ""))
    notes = [
        "Outcomes are copied from the sealed robustness document. `ACCEPTED*` / true "
        "`unexpected_acceptance` marks a probe the contract expected to reject.",
        "A finding is an observation, not a severity or quality score. This is not a fuzz campaign "
        "and not a security assessment.",
    ]
    cols = ["Arm", "arm_id", "Family", "Probe", "Outcome", "Unexpected", "Error type"]
    write_table("table09_robustness", cols, rows, notes,
                csv_cols=["arm", "arm_id", "family", "probe", "outcome",
                          "unexpected", "error_type"])


def main():
    table_environment()
    table_identity()
    table_latency_summary()
    table_run_latency()
    table_intrinsic()
    table_vocab()
    table_memory_throughput()
    table_scaling()
    table_robustness()


if __name__ == "__main__":
    main()
