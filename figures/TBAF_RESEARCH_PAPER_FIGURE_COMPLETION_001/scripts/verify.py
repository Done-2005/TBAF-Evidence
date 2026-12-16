"""Independent verification of the TBAF figure-completion package.

Reads the sealed evidence and the frozen TBAF manifest directly; imports no package
generation module. Recomputes the statistics plotted in the figures, re-hashes every
packaged file, checks the SVG geometry, and confirms the baseline is byte-identical.

Writes FINAL_VERIFICATION.json next to this package's MANIFEST.sha256.
"""

import csv
import hashlib
import json
import math
import re
import sys
from datetime import datetime, timezone
from pathlib import Path
from xml.sax.saxutils import unescape

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
TBAF = ROOT.parent / "TBAF"
AUDIT = ROOT.parent / "TBAF_RESEARCH_PAPER_FIGURE_AUDIT_001"

EXPECTED_MANIFEST_SHA = "f8bd30f306a58eee58126d90d41a44094b34311b8b39ca3880e661b5cb070802"
EXPECTED_MANIFEST_ENTRIES = 105
EXPECTED_AUDIT_MATRIX_SHA = "648b1b9615e2bba4af83f011001018c63c6d1e73061845664ffe29b6b19b0a08"

SOURCES = {
    "perf_json": ("evidence/performance/performance_raw.json",
                  "d91d7f65234d7f96811c7dbc1f4f89665dc48120cd401fcef15e97c7cb80bd11"),
    "perf_csv": ("evidence/performance/performance_raw.csv",
                 "d0b8d7db4af7cf6d6fd4548e5306d67be89f8a4f25010ce4eaba083c74379b8c"),
    "intrinsic_json": ("evidence/intrinsic/tokenizer_quality.json",
                       "52a560ccf36fb33788328416502316ca05a51efbc8b851ac36290b6af585082b"),
    "robustness_json": ("evidence/robustness/robustness.json",
                        "3f49c3fed21651e4a4d98338779c65fe76142222d60e327210fce8ad23657b4b"),
    "identity_json": ("evidence/tokenizer_identity/tokenizer_identity.json",
                      "3c57b0fcd8f7f6ecdb47948d8893f5d0afe5df61792e465f85e9a3e7481724f7"),
    "chart_manifest": ("evidence/charts/chart_manifest.json",
                       "9bda83a5bdb4c99f2665c219a8e896e9a2e014c370dd39b15e92f5c1507b4842"),
}

ARMS = ["rtf_published", "rtf_candidate", "aww_candidate", "bpe_reference", "char_reference"]
FIGURES = {
    "fig01_capability_matrix": (1, ["MEASURED_BY_CONSTRUCTION", "NOT SUPPORTED", "NOT MEASURED"]),
    "fig02_fertility": (2, ["tokens per 100 source words", "UTF-8 bytes per token"]),
    "fig03_vocabulary_composition": (3, ["declared vocabulary entries"]),
    "fig04_unk_and_oov": (4, ["UNK IDs / emitted tokens", "Source-word OOV"]),
    "fig05_preservation": (5, ["documents reconstructed exactly", "NOT", "SUPPORTED"]),
    "fig06_encode_latency": (6, ["encode latency (ms", "266"]),
    "fig07_decode_latency": (7, ["decode latency (ms", "266"]),
    "fig08_encode_throughput": (8, ["encode throughput (MB/s"]),
    "fig09_length_scaling": (9, ["median encode latency", "input length (words"]),
    "fig10_memory": (10, ["peak Python allocation", "NOT MEASURED", "n = 1"]),
    "fig11_robustness": (11, ["13 inputs per arm", "invalid-ID"]),
}
EXPECTED_CSV_ROWS = {
    "table01_environment.csv": 28,
    "table02_tokenizer_identity.csv": 95,
    "table03_latency_summary.csv": 15,
    "table04_run_level_latency.csv": 105,
    "table05_intrinsic_summary.csv": 5,
    "table06_vocabulary_composition.csv": 24,
    "table07_memory_throughput.csv": 5,
    "table08_scaling.csv": 30,
    "table09_robustness.csv": 129,
}
FORBIDDEN = ["best tokenizer", "outperforms", "fastest overall",
             "ranked first", "aggregate score of", "we recommend"]

CHECKS = []
DETAIL = {}


def add(name, ok, detail=""):
    CHECKS.append({"check": name, "ok": bool(ok), "detail": detail})
    if not ok:
        print("FAIL %-46s %s" % (name, detail))


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def read_json(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def mean(xs):
    return sum(xs) / float(len(xs))


def sd(xs):
    m = mean(xs)
    return math.sqrt(sum((x - m) ** 2 for x in xs) / (len(xs) - 1))


def pctl(sorted_vals, p):
    return sorted_vals[max(0, int(math.ceil(len(sorted_vals) * p)) - 1)]


def close(a, b, tol):
    return abs(a - b) <= tol


def check_manifest_side(path, base, expected_sha=None, expected_entries=None,
                        exclude=(), label="manifest"):
    p = Path(path)
    if not p.exists():
        add(label + " exists", False, str(p))
        return []
    actual_sha = sha(p)
    if expected_sha:
        add(label + " sha256", actual_sha == expected_sha, actual_sha)
    lines = [ln for ln in p.read_text(encoding="utf-8").splitlines() if ln.strip()]
    if expected_entries is not None:
        add(label + " entry count", len(lines) == expected_entries, str(len(lines)))
    entries, problems = [], []
    for ln in lines:
        if len(ln) < 67 or ln[64:66] != "  ":
            problems.append("malformed line: " + ln[:80])
            continue
        want, rel = ln[:64], ln[66:]
        f = Path(base) / rel
        if not f.is_file():
            problems.append("missing: " + rel)
        elif sha(f) != want:
            problems.append("hash mismatch: " + rel)
        entries.append(rel)
    add(label + " files verified", not problems,
        "%d entries, %d problems" % (len(entries), len(problems)))
    if problems:
        DETAIL[label + "_problems"] = problems[:20]
    listed = set(entries)
    skip = set(exclude) | {p.name}
    unlisted = []
    for f in Path(base).rglob("*"):
        if not f.is_file():
            continue
        rel = f.relative_to(base).as_posix()
        if rel in skip or "__pycache__" in f.parts or f.suffix == ".pyc":
            continue
        if rel not in listed:
            unlisted.append(rel)
    add(label + " has no unlisted files", not unlisted,
        "%d unlisted" % len(unlisted))
    if unlisted:
        DETAIL[label + "_unlisted"] = sorted(unlisted)[:20]
    return entries


def svg_geometry(path):
    text = Path(path).read_text(encoding="utf-8")
    m = re.search(r'viewBox="0 0 ([\d.]+) ([\d.]+)"', text)
    if not m:
        return None
    W, H = float(m.group(1)), float(m.group(2))
    texts, bad = [], []
    for attrs, body in re.findall(r"<text ([^>]*)>(.*?)</text>", text, re.S):
        if not body.strip():
            continue
        def attr(name, default=None):
            mm = re.search(r'%s="([^"]*)"' % name, attrs)
            return mm.group(1) if mm else default
        try:
            x, y = float(attr("x", "0")), float(attr("y", "0"))
            size = float(attr("font-size", "6"))
        except ValueError:
            continue
        anchor = attr("text-anchor", "start")
        content = unescape(re.sub(r"<[^>]+>", "", body)).strip()
        if not content:
            continue
        w = 0.60 * size * len(content)
        if "rotate(-90" in attrs:
            box = (x - 0.86 * size, y - w / 2.0, x + 0.26 * size, y + w / 2.0)
        elif "rotate(90" in attrs:
            box = (x - 0.26 * size, y - w / 2.0, x + 0.86 * size, y + w / 2.0)
        else:
            if anchor == "middle":
                x0 = x - w / 2.0
            elif anchor == "end":
                x0 = x - w
            else:
                x0 = x
            box = (x0, y - 0.86 * size, x0 + w, y + 0.26 * size)
        texts.append((content, box))
        if box[0] < -1.5 or box[2] > W + 1.5 or box[1] < -1.5 or box[3] > H + 1.5:
            bad.append(content[:40])
    overlaps = 0
    for i in range(len(texts)):
        ax0, ay0, ax1, ay1 = texts[i][1]
        for j in range(i + 1, len(texts)):
            bx0, by0, bx1, by1 = texts[j][1]
            ox = min(ax1, bx1) - max(ax0, bx0)
            oy = min(ay1, by1) - max(ay0, by0)
            if ox <= 0 or oy <= 0:
                continue
            area = ox * oy
            small = min((ax1 - ax0) * (ay1 - ay0), (bx1 - bx0) * (by1 - by0))
            if small > 0 and area / small > 0.35:
                overlaps += 1
    return {"width": W, "height": H, "texts": len(texts),
            "out_of_bounds": bad, "overlaps": overlaps}


def loglog_slope(xs, ys):
    lx = [math.log(x, 2) for x in xs]
    ly = [math.log(y, 2) for y in ys]
    mx, my = mean(lx), mean(ly)
    num = sum((a - mx) * (b - my) for a, b in zip(lx, ly))
    den = sum((a - mx) ** 2 for a in lx)
    return num / den


def main():
    data = read_json(ROOT / "data" / "figure_data.json")
    perf = read_json(TBAF / SOURCES["perf_json"][0])
    qual = read_json(TBAF / SOURCES["intrinsic_json"][0])
    rob = read_json(TBAF / SOURCES["robustness_json"][0])
    ident = read_json(TBAF / SOURCES["identity_json"][0])
    charts = read_json(TBAF / SOURCES["chart_manifest"][0])
    prov = read_json(ROOT / "FIGURE_DATA_PROVENANCE.json")
    matrix = read_json(ROOT / "FIGURE_COMPLETION_MATRIX.json")
    report = (ROOT / "FIGURE_COMPLETION_REPORT.md").read_text(encoding="utf-8")

    # ---------------------------------------------------------- frozen baseline
    check_manifest_side(TBAF / "MANIFEST.sha256", TBAF, EXPECTED_MANIFEST_SHA,
                        EXPECTED_MANIFEST_ENTRIES, label="TBAF manifest")
    add("audit matrix unchanged", sha(AUDIT / "RESEARCH_PAPER_FIGURE_MATRIX.json")
        == EXPECTED_AUDIT_MATRIX_SHA)

    # ---------------------------------------------------------- sources
    src_out = []
    for sid, (rel, want) in SOURCES.items():
        p = TBAF / rel
        got = sha(p) if p.is_file() else None
        src_out.append({"id": sid, "path": rel, "expected": want, "actual": got,
                        "match": got == want})
        add("source " + sid, got == want, "%s" % (got or "missing"))
    DETAIL["sources"] = src_out
    add("data baseline run id",
        data["baseline"]["run_id"] == "tbaf-20261213T050535Z-607ee1de")
    add("data baseline manifest sha",
        data["baseline"]["manifest_sha256"] == EXPECTED_MANIFEST_SHA)
    add("derived data integrity checks",
        len(data["integrity_checks"]) == 348 and all(c["ok"] for c in data["integrity_checks"]),
        "%d checks" % len(data["integrity_checks"]))

    # ---------------------------------------------------------- package manifest
    packaged = check_manifest_side(ROOT / "MANIFEST.sha256", ROOT,
                                   exclude={"FINAL_VERIFICATION.json"}, label="package manifest")
    add("package manifest sha matches provenance record",
        prov["derived_data"]["sha256"] == sha(ROOT / "data" / "figure_data.json"))

    # ---------------------------------------------------------- provenance fidelity
    prov_fig = {f["figure_id"]: f for f in prov["figures"]}
    prov_tab = {t["table_id"]: t for t in prov["tables"]}
    add("provenance figure count", len(prov_fig) == 11, str(len(prov_fig)))
    add("provenance table count", len(prov_tab) == 9, str(len(prov_tab)))
    bad_hash, bad_src = [], []
    for key, rec in list(prov_fig.items()) + list(prov_tab.items()):
        files = ([rec["file"]] if "file" in rec else
                 [rec["markdown"]["file"], rec["csv"]["file"]])
        wants = ([rec["sha256"]] if "sha256" in rec else
                 [rec["markdown"]["sha256"], rec["csv"]["sha256"]])
        for rel, want in zip(files, wants):
            if sha(ROOT / rel) != want:
                bad_hash.append(rel)
        for s in rec["sources"]:
            if not s["match"]:
                bad_src.append(rel + ":" + s["path"])
    add("provenance output hashes", not bad_hash, ", ".join(bad_hash))
    add("provenance source references", not bad_src, ", ".join(bad_src))
    add("provenance records 0 new measurements",
        all(r["new_measurements"] == 0 for r in prov["figures"] + prov["tables"]))

    # ---------------------------------------------------------- historical charts
    bad_charts = []
    for ch in charts["charts"]:
        p = TBAF / ch["path"]
        if not p.is_file() or sha(p) != ch["sha256"]:
            bad_charts.append(ch["path"])
    add("13 historical charts unchanged", len(charts["charts"]) == 13 and not bad_charts,
        "%d charts, %d changed" % (len(charts["charts"]), len(bad_charts)))

    # ---------------------------------------------------------- latency recomputation
    rows = [r for r in csv.DictReader((TBAF / SOURCES["perf_csv"][0]).open(
        encoding="utf-8", newline="")) if r["measurement"] == "document"]
    worst = {"latency_pooled": 0.0, "latency_runs": 0.0, "throughput": 0.0,
             "scaling": 0.0, "slope": 0.0}
    for arm in ARMS:
        arows = [r for r in rows if r["arm_id"] == arm]
        add("latency document count " + arm, len(arows) == 266, str(len(arows)))
        for direction, ns_key in (("encode", "encode_ns"), ("decode", "decode_ns")):
            vals = sorted(int(r[ns_key]) for r in arows)
            if direction == "encode":
                pass
            sealed = perf["results"][arm]["latency"][direction]
            got = {"p50": pctl(vals, 0.50), "p95": pctl(vals, 0.95), "p99": pctl(vals, 0.99),
                   "mean": mean(vals), "stdev": sd(vals), "min": vals[0], "max": vals[-1]}
            for k, sk in (("p50", "p50_ns"), ("p95", "p95_ns"), ("p99", "p99_ns"),
                          ("mean", "mean_ns"), ("stdev", "stdev_ns"),
                          ("min", "min_ns"), ("max", "max_ns")):
                d = abs(got[k] - float(sealed[sk])) / 1e6
                worst["latency_pooled"] = max(worst["latency_pooled"], d)
                if d > 1e-5:
                    add("latency %s %s %s" % (arm, direction, k), False, "diff %.3g ms" % d)
            fd = data["latency"][arm][direction]
            for k in ("p50", "p95", "p99", "mean", "stdev", "min", "max"):
                d = abs(got[k] / 1e6 - fd["pooled"][{"p50": "p50_ms", "p95": "p95_ms",
                                                     "p99": "p99_ms", "mean": "mean_ms",
                                                     "stdev": "sd_ms", "min": "min_ms",
                                                     "max": "max_ms"}[k]])
                worst["latency_pooled"] = max(worst["latency_pooled"], d)
            run_means = []
            for ri in range(7):
                rv = [int(r[ns_key]) for r in arows if int(r["run_index"]) == ri]
                if len(rv) != 38:
                    add("run %d size %s/%s" % (ri, arm, direction), False, str(len(rv)))
                rm, rs = mean(rv) / 1e6, sd(rv) / 1e6
                run_means.append(rm)
                rec = fd["per_run"][ri]
                for got_v, want_v, tag in ((rm, rec["mean_ms"], "mean"),
                                           (rs, rec["sd_ms"], "sd"),
                                           (min(rv) / 1e6, rec["min_ms"], "min"),
                                           (max(rv) / 1e6, rec["max_ms"], "max")):
                    d = abs(got_v - want_v)
                    worst["latency_runs"] = max(worst["latency_runs"], d)
                    if d > 1e-5:
                        add("run record %s %s r%d %s" % (arm, direction, ri, tag),
                            False, "diff %.3g" % d)
            rl = fd["run_level"]
            for got_v, want_v, tag in ((mean(run_means), rl["mean_ms"], "mean"),
                                       (sd(run_means), rl["sd_ms"], "sd"),
                                       (min(run_means), rl["min_ms"], "min"),
                                       (max(run_means), rl["max_ms"], "max")):
                d = abs(got_v - want_v)
                worst["latency_runs"] = max(worst["latency_runs"], d)
                if d > 1e-5:
                    add("run level %s %s %s" % (arm, direction, tag), False, "diff %.3g" % d)
        # total = per-operation encode + decode
        tvals = sorted(int(r["encode_ns"]) + int(r["decode_ns"]) for r in arows)
        tfd = data["latency"][arm]["total"]["pooled"]
        for k, key in (("p50", "p50_ms"), ("p95", "p95_ms"), ("p99", "p99_ms"),
                       ("mean", "mean_ms"), ("stdev", "sd_ms")):
            want = {"p50": pctl(tvals, 0.50), "p95": pctl(tvals, 0.95),
                    "p99": pctl(tvals, 0.99), "mean": mean(tvals),
                    "stdev": sd(tvals)}[k] / 1e6
            d = abs(want - tfd[key])
            worst["latency_pooled"] = max(worst["latency_pooled"], d)
            if d > 1e-5:
                add("total pooled %s %s" % (arm, k), False, "diff %.3g" % d)
    add("pooled percentiles/mean/SD reproduced", worst["latency_pooled"] <= 1e-5,
        "max diff %.3g ms" % worst["latency_pooled"])
    add("run-level means/SD reproduced", worst["latency_runs"] <= 1e-5,
        "max diff %.3g ms" % worst["latency_runs"])

    # ---------------------------------------------------------- throughput recomputation
    for arm in ARMS:
        arows = [r for r in rows if r["arm_id"] == arm]
        rates, all_bytes, all_time = [], 0, 0.0
        for ri in range(7):
            rv = [r for r in arows if int(r["run_index"]) == ri]
            b = sum(int(r["source_bytes"]) for r in rv)
            ns = sum(int(r["encode_ns"]) for r in rv)
            rate = b / (ns / 1e9) / 1e6
            rates.append(rate)
            all_bytes += b
            all_time += ns / 1e9
            d = abs(rate - data["throughput"][arm]["encode_mb_s"]["per_run"][ri]["encode_mb_s"])
            worst["throughput"] = max(worst["throughput"], d)
        rl = data["throughput"][arm]["encode_mb_s"]["run_level"]
        for got_v, want_v, tag in ((mean(rates), rl["mean"], "mean"),
                                   (sd(rates), rl["sd"], "sd"),
                                   (min(rates), rl["min"], "min"),
                                   (max(rates), rl["max"], "max")):
            d = abs(got_v - want_v)
            worst["throughput"] = max(worst["throughput"], d)
            if d > 1e-5:
                add("throughput %s %s" % (arm, tag), False, "diff %.3g" % d)
        pooled = all_bytes / all_time / 1e6
        d = abs(pooled - data["throughput"][arm]["encode_mb_s"]["sealed_pooled_mb_s"])
        worst["throughput"] = max(worst["throughput"], d)
        sealed_pooled = perf["results"][arm]["throughput"]["encode_bytes_per_second"] / 1e6
        d2 = abs(pooled - sealed_pooled)
        worst["throughput"] = max(worst["throughput"], d2)
        if d > 1e-5 or d2 > 1e-5:
            add("throughput pooled " + arm, False, "d1=%.3g d2=%.3g" % (d, d2))
    add("throughput reproduced", worst["throughput"] <= 1e-5,
        "max diff %.3g MB/s" % worst["throughput"])

    # ---------------------------------------------------------- memory
    for arm in ARMS:
        m = perf["results"][arm]["memory"]
        fd = data["memory"][arm]
        ok = (close(fd["encode_peak_mb"], m["encode_peak_bytes"] / 1e6, 1e-12)
              and close(fd["encode_plus_decode_peak_mb"],
                        m["encode_plus_decode_peak_bytes"] / 1e6, 1e-12)
              and fd["decode_only_status"] == "NOT MEASURED"
              and fd["n"] == 1)
        add("memory conversion " + arm, ok)
    add("memory decode-only disclosed",
        "decode-only peak was not measured" in json.dumps(data["memory"]).lower()
        or all(v["decode_only_status"] == "NOT MEASURED" for v in data["memory"].values()))

    # ---------------------------------------------------------- scaling
    srows = [r for r in csv.DictReader((TBAF / SOURCES["perf_csv"][0]).open(
        encoding="utf-8", newline="")) if r["measurement"] == "scaling"]
    for arm in ARMS:
        fd = data["scaling"][arm]
        sealed_points = {int(p["input_words"]): p for p in perf["results"][arm]["scaling"]}
        xs, ys = [], []
        for rec in fd["points"]:
            words = int(rec["input_words"])
            rv = sorted(int(r[ns_key]) for r in srows
                        if r["arm_id"] == arm and int(r["document_words"]) == words
                        for ns_key in ("encode_ns",))
            med = pctl(rv, 0.50) / 1e6
            xs.append(words)
            ys.append(med)
            d = abs(med - rec["encode_median_ms"])
            worst["scaling"] = max(worst["scaling"], d)
            if d > 1e-5:
                add("scaling %s %dw median" % (arm, words), False, "diff %.3g" % d)
            d2 = abs(pctl(rv, 0.50) - sealed_points[words]["encode"]["p50_ns"]) / 1e6
            worst["scaling"] = max(worst["scaling"], d2)
            if d2 > 1e-5:
                add("scaling sealed %s %dw" % (arm, words), False, "diff %.3g" % d2)
            if len(rv) != 15:
                add("scaling repeats %s %dw" % (arm, words), False, str(len(rv)))
        slope = loglog_slope(xs, ys)
        d = abs(slope - fd["encode_loglog_slope"])
        worst["slope"] = max(worst["slope"], d)
        if d > 1e-4:
            add("scaling slope " + arm, False, "diff %.3g" % d)
    add("scaling medians reproduced", worst["scaling"] <= 1e-5,
        "max diff %.3g ms" % worst["scaling"])
    add("scaling log-log slopes reproduced", worst["slope"] <= 1e-4,
        "max diff %.4g" % worst["slope"])

    # ---------------------------------------------------------- intrinsic
    for arm in ARMS:
        t = qual["results"][arm]["splits"]["test"]
        fd = data["intrinsic"][arm]
        ok = (fd["vocab_size"] == t["vocab_size"]
              and close(fd["tokens_per_100_words"], t["tokens_per_100_words"], 1e-6)
              and close(fd["unknown_token_rate"], t["unknown_token_rate"], 1e-6)
              and close(fd["bytes_per_token"], t["bytes_per_token"], 1e-6)
              and fd["tokens"] == t["tokens"] and fd["documents"] == t["documents"])
        add("intrinsic scalars " + arm, ok)
        comp = t["vocab_composition"]["categories"]
        add("vocab composition " + arm,
            fd["vocab_composition"] == comp
            and sum(comp.values()) == t["vocab_size"]
            and sum(comp.values()) == t["vocab_composition"]["total"])
        rt = t["round_trip"]
        add("round trip status " + arm,
            fd["round_trip"]["status"] == rt["status"]
            and fd["round_trip"]["exact_documents"] == rt["exact_documents"]
            and fd["round_trip"]["measured_documents"] == rt["measured_documents"])
        add("word/char metrics " + arm,
            close(fd["word_metrics"]["mean_word_multiset_f1"],
                  t["word_metrics"]["mean_word_multiset_f1"], 1e-6)
            and close(fd["char_metrics"]["mean_char_multiset_f1"],
                      t["char_metrics"]["mean_char_multiset_f1"], 1e-6)
            and close(fd["char_metrics"]["mean_char_sequence_similarity"],
                      t["char_metrics"]["mean_char_sequence_similarity"], 1e-6))
    aww = qual["results"]["aww_candidate"]["splits"]["test"]["source_word_oov"]
    add("AWW source-word OOV recomputation",
        aww["unique_source_types"] == 618 and aww["unique_unknown_types"] == 279
        and aww["unknown_token_occurrences"] == 311
        and aww["by_category"]["alphabetic"] + aww["by_category"]["mixed"] == 279
        and close(aww["unknown_type_rate"], 279 / 618, 1e-12))
    add("source-word OOV statuses",
        qual["results"]["aww_candidate"]["splits"]["test"]["source_word_oov"]["status"]
        == "MEASURED"
        and all(qual["results"][a]["splits"]["test"]["source_word_oov"]["status"]
                != "MEASURED" for a in ARMS if a != "aww_candidate"))

    # ---------------------------------------------------------- robustness
    for arm in ARMS:
        r = rob["results"][arm]["probes"]
        fd = data["robustness"][arm]
        inv = r["invalid_ids"]
        inv_ok = sum(1 for p in inv["probes"] if p["outcome"] == "ok")
        inv_err = sum(1 for p in inv["probes"] if p["outcome"] == "error")
        add("robustness counts " + arm,
            len(fd["adversarial_inputs"]) == 13
            and len(inv["probes"]) == 9
            and inv_ok + inv_err == 9
            and inv_ok == inv["accepted_count"]
            and inv_ok == fd["invalid_ids"]["accepted_count"]
            and inv_err == fd["invalid_ids"]["error_count"]
            and len(fd["malformed_state"]) == 9
            and fd["cross_process_match"] == r["cross_process"]["match"])
    add("invalid-ID outcomes match sealed",
        rob["results"]["rtf_published"]["probes"]["invalid_ids"]["accepted_count"] == 6
        and rob["results"]["rtf_candidate"]["probes"]["invalid_ids"]["accepted_count"] == 9
        and all(rob["results"][a]["probes"]["invalid_ids"]["accepted_count"] == 0
                for a in ("aww_candidate", "bpe_reference", "char_reference")))
    add("sealed finding count", len(rob["findings"]) == 4 and rob["finding_count"] == 4)

    # ---------------------------------------------------------- identity
    imap = {a["arm_id"]: a for a in ident["arms"]}
    for arm in ARMS:
        i, fd = imap[arm], data["identity"]["arms"][arm]
        artifact_sha = i["artifact"].get("sha256") or i["artifact"].get("actual_sha256")
        ok = (fd["artifact_sha256"] == artifact_sha
              and fd["vocab_size"] == i["vocab_size"]
              and fd["identity_status"] == i["identity_status"]
              and fd["capabilities"] == i["capabilities"]
              and fd["declared_round_trip"]["status"] == i["declared_round_trip"]["status"])
        if "merge_count" in i:
            ok = ok and fd.get("merge_count") == i["merge_count"]
        add("identity " + arm, ok)

    # ---------------------------------------------------------- environment
    hw = perf["hardware"]
    env = data["environment"]
    add("environment cpu/memory",
        env["hardware"]["cpu_logical_cores"] == hw["cpu"]["logical_cores"]
        and env["hardware"]["memory_total_bytes"] == hw["memory"]["total_bytes"]
        and env["packages"] == perf["environment"]["packages"])

    # ---------------------------------------------------------- figures
    geoms, bad_text = {}, []
    for key, (num, required) in FIGURES.items():
        p = ROOT / "figures" / (key + ".svg")
        if not p.is_file():
            add("figure exists " + key, False)
            continue
        text = p.read_text(encoding="utf-8")
        plain = unescape(re.sub(r"<[^>]+>", " ", text))
        ok = ("Figure %d." % num) in plain
        ok = ok and "sealed TBAF run" in plain
        ok = ok and "no aggregate score" in plain and "no winner" in plain
        for token in required:
            ok = ok and token in plain
        for w in FORBIDDEN:
            if w in plain.lower():
                ok = False
                bad_text.append("%s contains %r" % (key, w))
        add("figure content " + key, ok)
        g = svg_geometry(p)
        geoms[key] = g
        if not g or g["out_of_bounds"]:
            add("figure geometry " + key, False,
                "%d out of bounds: %s" % (len(g["out_of_bounds"]) if g else -1,
                                          "; ".join(g["out_of_bounds"][:3]) if g else ""))
        elif g["overlaps"] > 0:
            add("figure geometry " + key, False, "%d text overlaps" % g["overlaps"])
        else:
            add("figure geometry " + key, True,
                "%dx%d, %d texts" % (g["width"], g["height"], g["texts"]))
    add("no forbidden ranking language", not bad_text, "; ".join(bad_text[:3]))
    DETAIL["svg_geometry"] = geoms

    # ---------------------------------------------------------- tables
    tdir = ROOT / "tables"
    for fname, n in EXPECTED_CSV_ROWS.items():
        p = tdir / fname
        with p.open(encoding="utf-8", newline="") as fh:
            rws = list(csv.reader(fh))
        add("table rows " + fname, len(rws) - 1 == n, "%d data rows" % (len(rws) - 1))
        cells = [c.strip().lower() for r in rws for c in r]
        add("table clean values " + fname,
            not any(c in ("nan", "none", "null", "\ufffd") for c in cells))
    t05 = (tdir / "table05_intrinsic_summary.md").read_text(encoding="utf-8")
    t09 = (tdir / "table09_robustness.md").read_text(encoding="utf-8")
    add("missing-value semantics preserved",
        "NOT SUPPORTED" in t05 and "NOT MEASURED" in t05 and "NOT APPLICABLE" in t05)
    add("robustness findings present",
        "wrong_version" in t09 and "duplicate_ids" in t09 and "invalid_surrogate" in t09)
    add("table provenance footers",
        all("0 new measurements" in (tdir / (k.replace("_", "_") + ".md")).read_text(
            encoding="utf-8") for k in
            ["table01_environment", "table02_tokenizer_identity", "table03_latency_summary",
             "table04_run_level_latency", "table05_intrinsic_summary",
             "table06_vocabulary_composition", "table07_memory_throughput",
             "table08_scaling", "table09_robustness"]))

    # ---------------------------------------------------------- matrix and report
    add("matrix verdict", matrix["verdict"] == "RESEARCH_FIGURES_COMPLETE",
        matrix["verdict"])
    add("matrix figure/table counts",
        matrix["counts"]["figures_delivered"] == 11
        and matrix["counts"]["tables_delivered"] == 9
        and matrix["counts"]["layout_problems"] == 0)
    fstat = {x["audit_item"]: x for x in matrix["historical_figures"]}
    add("all F01-F13 accounted for",
        set(fstat) == {"F%02d" % i for i in range(1, 14)}
        and all(x["status"] in ("RESOLVED", "NO_DEFECT_RECORDED") for x in fstat.values()))
    mstat = {x["audit_item"]: x for x in matrix["missing_items"]}
    add("all M01-M10 delivered",
        set(mstat) == {"M%02d" % i for i in range(1, 11)}
        and all(x["status"] != "NOT_PRODUCIBLE" for x in mstat.values()))
    add("M05 gap disclosed",
        mstat["M05"]["status"] == "COMPLETED_WITH_DISCLOSED_GAP"
        and "NOT MEASURED" in mstat["M05"]["note"])
    add("report contains verdict and gap",
        "RESEARCH_FIGURES_COMPLETE" in report and "M05" in report
        and "decode-only" in report.lower())
    add("report no forbidden ranking language",
        not any(w in report.lower() for w in FORBIDDEN))

    # ---------------------------------------------------------- summary
    failed = [c for c in CHECKS if not c["ok"]]
    verdict = "VERIFIED" if not failed else "VERIFICATION_FAILED"
    out = {
        "schema": "tbaf.figure_completion.final_verification.v1",
        "package": ROOT.name,
        "verified_at_utc": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
        "baseline": {
            "run_id": data["baseline"]["run_id"],
            "manifest_sha256": sha(TBAF / "MANIFEST.sha256"),
            "manifest_sha256_expected": EXPECTED_MANIFEST_SHA,
            "manifest_entries": EXPECTED_MANIFEST_ENTRIES,
            "byte_identical": sha(TBAF / "MANIFEST.sha256") == EXPECTED_MANIFEST_SHA,
        },
        "sources": src_out,
        "independent_recomputation": {
            "max_abs_diff": worst,
            "tolerance_ms_or_mb_s": 1e-5,
            "notes": "Recomputed directly from performance_raw.csv/json; figure_data.json is only "
                     "compared against, never used as an input to the recomputation.",
        },
        "counts": {
            "checks": len(CHECKS),
            "passed": len(CHECKS) - len(failed),
            "failed": len(failed),
            "figures": len(FIGURES),
            "tables": len(EXPECTED_CSV_ROWS),
            "package_manifest_entries": len(packaged),
        },
        "checks": CHECKS,
        "details": DETAIL,
        "verdict": verdict,
        "conclusion": (
            "All packaged figures and tables reproduce the sealed statistics, every source and "
            "output hash matches, the frozen TBAF manifest is unchanged, and no aggregate score "
            "or winner is present." if not failed else
            "Verification failed; see failed checks."),
    }
    (ROOT / "FINAL_VERIFICATION.json").write_text(
        json.dumps(out, indent=2) + "\n", encoding="utf-8", newline="\n")
    print("checks %d passed %d failed %d" % (len(CHECKS), len(CHECKS) - len(failed), len(failed)))
    for f in failed:
        print(" -", f["check"], f["detail"])
    print("verdict:", verdict)
    return 0 if not failed else 1


if __name__ == "__main__":
    sys.exit(main())
