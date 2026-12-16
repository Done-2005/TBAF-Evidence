"""Render the corrected and supplementary paper figures from data/figure_data.json.

All numeric inputs are sealed TBAF evidence. No benchmark, tokenizer or model code is imported.
Layout is computed from explicit budgets; no coordinate is hand-tuned per data value.
"""

import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import meta  # noqa: E402
from svgkit import Axes, Canvas, INK, MUTED, PT, band, series  # noqa: E402

D = json.loads((HERE.parent / "data" / "figure_data.json").read_text(encoding="utf-8"))
FIG = HERE.parent / "figures"

ARMS = [a["id"] for a in D["arm_order"]]
LABEL = {a["id"]: a["label"] for a in D["arm_order"]}
COLOR = {a["id"]: a["color"] for a in D["arm_order"]}
SHORT = {
    "rtf_published": ("RTF", "published"),
    "rtf_candidate": ("RTF", "candidate"),
    "aww_candidate": ("AWW", "atom"),
    "bpe_reference": ("BPE", "reference"),
    "char_reference": ("Char", "reference"),
}
ROWL = {
    "rtf_published": "RTF\npublished",
    "rtf_candidate": "RTF\ncandidate",
    "aww_candidate": "AWW\natom",
    "bpe_reference": "BPE\nreference",
    "char_reference": "Char\nreference",
}
JITTER = [-0.15, -0.10, -0.05, 0.0, 0.05, 0.10, 0.15]

LEFT = 45
RIGHT = 1750
WIDTH = RIGHT - LEFT
CAPW = 1600
TOP = 200

CAT_COLOR = {
    "value": "#4E79A7",
    "whole_word_atom": "#59A14F",
    "byte": "#B07AA1",
    "merge": "#F28E2B",
    "character": "#76B7B2",
    "row_role_tag": "#EDC948",
    "type_tag": "#FF9DA7",
    "special": "#BAB0AC",
}
CAT_LABEL = {
    "value": "value",
    "whole_word_atom": "word atom",
    "byte": "byte",
    "merge": "merge",
    "character": "character",
    "row_role_tag": "row-role",
    "type_tag": "type tag",
    "special": "special",
}
CAT_ORDER = ["value", "whole_word_atom", "byte", "merge", "character",
             "row_role_tag", "type_tag", "special"]

BASIS = {
    "fig01_capability_matrix": "Basis: declared contracts plus sealed test-split measurements; no timing.",
    "fig02_fertility": "Basis: tokenizer-intrinsic measurement on the frozen test split; not a host-timing result.",
    "fig03_vocabulary_composition": "Basis: declared vocabulary artefacts; no measurement variance.",
    "fig04_unk_and_oov": "Basis: tokenizer-intrinsic measurement on the frozen test split; not a host-timing result.",
    "fig05_preservation": "Basis: tokenizer-intrinsic measurement on the frozen test split; not a host-timing result.",
    "fig06_encode_latency": "Basis: single-host CPU timing (Windows 11); absolute milliseconds are host-dependent.",
    "fig07_decode_latency": "Basis: single-host CPU timing (Windows 11); absolute milliseconds are host-dependent.",
    "fig08_encode_throughput": "Basis: single-host CPU timing (Windows 11); absolute MB/s is host-dependent.",
    "fig09_length_scaling": "Basis: single-host CPU timing (Windows 11); absolute milliseconds are host-dependent.",
    "fig10_memory": "Basis: one tracemalloc measurement per arm on one host; not process RSS.",
    "fig11_robustness": "Basis: probe outcomes on the frozen test split; single host and single process pair.",
}


def wrap_lines(text, width, size):
    words = str(text).split()
    out, line = [], ""
    for w in words:
        trial = (line + " " + w).strip()
        if 0.58 * size * PT * len(trial) <= width or not line:
            line = trial
        else:
            out.append(line)
            line = w
    if line:
        out.append(line)
    return out


def plan_caption(m):
    lines = sum(len(wrap_lines(t, CAPW, 6.4)) for t in m["caption"])
    note = len(wrap_lines(meta.GLOBAL_NOTE, CAPW, 6.0))
    gaps = 6 * (len(m["caption"]) - 1)
    return lines * 6.4 * PT * 1.32 + gaps + note * 6.0 * PT * 1.32 + 28


def draw_caption(c, m, y0, width=CAPW, size=6.4):
    y = y0
    for t in m["caption"]:
        y = c.wrapped(LEFT, y, width, t, size=size, lh=1.32)
        y += 6
    c.text(LEFT, y + 6, meta.GLOBAL_NOTE, size=6.0, fill=MUTED, style="italic")


def footer(c, m):
    src = []
    for sid in m["sources"]:
        s = meta.SOURCES[sid]
        src.append("%s (%s)" % (Path(s["path"]).name, s["sha256"][:8]))
    c.text(LEFT, c.H - 27,
           "Sources: " + "; ".join(src) + "  |  sealed TBAF run tbaf-20261213T050535Z-607ee1de",
           size=4.4, fill=MUTED)
    c.text(LEFT, c.H - 9,
           "Rendered by scripts/render.py from data/figure_data.json  |  0 new measurements  |  "
           "no aggregate score, no ranking, no winner", size=4.4, fill=MUTED)


def new_canvas(fid, h_mm):
    m = meta.FIGURES[fid]
    c = Canvas(180, h_mm, fid, "Figure %d. %s" % (m["number"], m["title"]))
    cap_h = plan_caption(m)
    py1 = c.H - 56 - cap_h
    if py1 < 500:
        raise SystemExit("figure %s too short: py1=%s cap=%s" % (fid, py1, cap_h))
    c.text(LEFT, 44, "Figure %d." % m["number"], size=8.5, weight="bold", fill="#0072B2")
    c.text(212, 44, m["title"], size=12, weight="bold")
    c.wrapped(LEFT, 70, CAPW, m["sample"], size=7.2, fill=MUTED)
    c.text(LEFT, 90, BASIS[fid], size=6.2, fill=MUTED, style="italic")
    c.line(LEFT, py1 + 8, RIGHT, py1 + 8, stroke="#d0d0d0", sw=0.8)
    c.metadata({
        "figure_id": fid,
        "figure_number": m["number"],
        "title": m["title"],
        "addresses_audit_items": m["addresses"],
        "sources": [{"path": meta.SOURCES[s]["path"], "sha256": meta.SOURCES[s]["sha256"]}
                    for s in m["sources"]],
        "metric": m["metric"],
        "sample": m["sample"],
        "measurement_basis": BASIS[fid],
        "transformations": m["transformations"],
        "limitations": m["limitations"],
        "desc": m["title"] + ". " + m["caption"][0],
    })
    return c, m, py1


def cat_axis(ax, labels, size=6.7):
    c = ax.c
    for i, (a, b) in enumerate(labels):
        x = ax.sx(i)
        c.line(x, ax.y1, x, ax.y1 + 4, stroke="#333333", sw=1.0)
        c.text(x, ax.y1 + 16, a, size=size, anchor="middle")
        c.text(x, ax.y1 + 16 + size * PT * 1.12, b, size=size, anchor="middle")


def row_labels(ax, texts, size=6.6):
    for i, t in enumerate(texts):
        ax.c.text(ax.x0 - 10, ax.sy(i) + size * PT * 0.30, t, size=size, anchor="end")


def hbar_frac(ax, row, value, frac, span, fill, stroke=None, dash=None, opacity=None):
    c = ax.c
    h = frac * (ax.y1 - ax.y0) / span
    y = ax.sy(row)
    c.rect(ax.sx(0), y - h / 2.0, ax.sx(value) - ax.sx(0), h,
           fill=fill, stroke=stroke, sw=0.8, dash=dash, opacity=opacity)


def vbar(ax, x, value, width, fill, base=0.0, opacity=None, stroke=None, dash=None):
    c = ax.c
    c.rect(ax.sx(x - width / 2.0), ax.sy(value),
           ax.sx(x + width / 2.0) - ax.sx(x - width / 2.0), ax.sy(base) - ax.sy(value),
           fill=fill, opacity=opacity, stroke=stroke, sw=0.8, dash=dash)


def errbar_v(ax, x, lo, hi, colour, cap=0.07, sw=1.4):
    c = ax.c
    c.line(ax.sx(x), ax.sy(lo), ax.sx(x), ax.sy(hi), stroke=colour, sw=sw)
    for v in (lo, hi):
        c.line(ax.sx(x - cap), ax.sy(v), ax.sx(x + cap), ax.sy(v), stroke=colour, sw=sw)


def pct(v):
    return "%.3g%%" % (v * 100.0)


def fmt_g(v):
    return "%g" % v


# ---------------------------------------------------------------- figure 1
def render_capabilities():
    fid = "fig01_capability_matrix"
    c, m, py1 = new_canvas(fid, 155)

    # state legend
    lx = LEFT
    for label, col in (("MEASURED", "#0072B2"), ("NOT SUPPORTED", "#D55E00"),
                       ("NOT MEASURED", "#8c8c8c"), ("NOT APPLICABLE", "#a6a6a6")):
        c.rect(lx, 132, 16, 11, fill=col, rx=1)
        c.text(lx + 22, 141, label, size=6.2)
        lx += 34 + 0.58 * 6.2 * 3.528 * len(label)
    c.wrapped(LEFT, 160, 1680,
              "Three distinct non-values are kept apart: not supported (no contract), "
              "not measured (no value produced), not applicable (undefined for the class).",
              size=5.8, fill=MUTED)

    rows = []

    def rt_text(arm):
        rt = D["intrinsic"][arm]["round_trip"]
        if rt["status"] == "NOT SUPPORTED":
            return ("NOT SUPPORTED", "declared atom decode")
        return ("MEASURED", "%.2f%% exact (%d/38)" % (rt["exact_rate"] * 100, rt["exact_documents"]))

    caps = {a: D["identity"]["arms"][a].get("capabilities") or {} for a in ARMS}
    ub = {a: D["robustness"][a]["unsupported_operations"] for a in ARMS}

    def add(label, fn):
        rows.append((label, [fn(a) for a in ARMS]))

    add("Load / save artifact", lambda a: ("SUPPORTED" if caps[a].get("load") and caps[a].get("save")
                                           else "NOT SUPPORTED", "load + save"))
    add("Encode", lambda a: ("SUPPORTED" if caps[a].get("encode") else "NOT SUPPORTED", "text input"))
    add("Decode", lambda a: ("SUPPORTED" if caps[a].get("decode") else "NOT SUPPORTED",
                             "atom symbols" if a.startswith("rtf") else "text"))
    add("Source-text round trip", rt_text)
    add("Unknown-token rate", lambda a: ("MEASURED", pct(D["intrinsic"][a]["unknown_token_rate"])
                                         + " of tokens"))
    add("Source-word OOV", lambda a: (
        "MEASURED" if D["intrinsic"][a]["source_word_oov"]["status"] == "MEASURED" else "NOT APPLICABLE",
        "%.1f%% of types" % (D["intrinsic"][a]["source_word_oov"]["unknown_type_rate"] * 100)
        if D["intrinsic"][a]["source_word_oov"]["status"] == "MEASURED" else "undefined"))
    add("Word-form coverage", lambda a: (
        D["intrinsic"][a]["word_form_coverage_status"],
        pct(D["intrinsic"][a]["word_form_coverage"])
        if D["intrinsic"][a]["word_form_coverage"] is not None else "undefined"))
    add("Byte coverage", lambda a: (
        D["intrinsic"][a]["byte_coverage_status"],
        pct(D["intrinsic"][a]["byte_coverage"])
        if D["intrinsic"][a]["byte_coverage"] is not None else "undefined"))
    add("OOV report API", lambda a: ("SUPPORTED" if caps[a].get("oov_report") else "NOT SUPPORTED",
                                     "adapter API"))
    add("Byte-fallback API", lambda a: ("SUPPORTED" if ub[a]["byte_fallback"].get("declared_supported")
                                        else "NOT SUPPORTED", "adapter API"))

    label_w = 300
    col_w = (WIDTH - label_w) / 5.0
    head_top = 200
    head_h = 56
    rows_top = head_top + head_h
    row_h = (py1 - 14 - rows_top) / float(len(rows))

    c.text(LEFT, head_top + 22, "Capability / metric", size=6.8, weight="bold", fill=MUTED)
    for i, a in enumerate(ARMS):
        x = LEFT + label_w + i * col_w + col_w / 2.0
        c.text(x, head_top + 8, SHORT[a][0], size=6.6, anchor="middle", weight="bold")
        c.text(x, head_top + 36, SHORT[a][1], size=6.6, anchor="middle")
    c.line(LEFT, rows_top - 8, RIGHT, rows_top - 8, stroke="#333333", sw=0.9)

    for r, (label, cells) in enumerate(rows):
        ry = rows_top + r * row_h
        if r % 2 == 1:
            c.rect(LEFT, ry, WIDTH, row_h, fill="#fafafa")
        c.text(LEFT + 4, ry + row_h / 2.0 + 2.6, label, size=6.6, weight="bold")
        for i, (status, detail) in enumerate(cells):
            x0 = LEFT + label_w + i * col_w
            if status.startswith("NOT SUPPORTED"):
                state = "NOT SUPPORTED"
            elif status.startswith("NOT APPLICABLE"):
                state = "NOT APPLICABLE"
            elif status.startswith("NOT MEASURED"):
                state = "NOT MEASURED"
            else:
                state = "MEASURED"
            base = {"MEASURED": "#0072B2", "NOT SUPPORTED": "#D55E00",
                    "NOT MEASURED": "#8c8c8c", "NOT APPLICABLE": "#a6a6a6"}[state]
            fill = {"MEASURED": "#eaf2f8", "NOT SUPPORTED": "#fbeae2",
                    "NOT MEASURED": "#f0f0f0", "NOT APPLICABLE": "#f4f4f4"}[state]
            c.rect(x0 + 2, ry + 4, col_w - 4, row_h - 8, fill=fill, stroke="#ffffff", sw=1.0, rx=2)
            c.rect(x0 + 2, ry + 4, 4, row_h - 8, fill=base)
            cx = x0 + col_w / 2.0
            st_size = 5.0 if len(status) > 20 else (5.6 if len(status) > 14 else 6.0)
            c.text(cx, ry + row_h / 2.0 - 2, status, size=st_size, anchor="middle",
                   weight="bold", fill=INK)
            if detail:
                c.text(cx, ry + row_h / 2.0 + row_h * 0.22, detail, size=5.2, anchor="middle", fill=MUTED)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    FIG.mkdir(parents=True, exist_ok=True)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 2
def render_fertility():
    fid = "fig02_fertility"
    c, m, py1 = new_canvas(fid, 140)
    bottom = py1 - 48

    ax_a = Axes(c, 250, TOP, 870, bottom)
    ax_a.xlim_set(-0.55, 4.55)
    ax_a.ylim_set(0, 700)
    ax_a.frame(grid_y=True)
    ax_a.y_axis("tokens per 100 source words", fmtf=fmt_g)
    cat_axis(ax_a, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        v = D["intrinsic"][a]["tokens_per_100_words"]
        sd = D["intrinsic"][a]["token_density_documents"]["stdev_tokens_per_100_words"]
        vbar(ax_a, i, v, 0.54, COLOR[a])
        errbar_v(ax_a, i, max(0, v - sd), v + sd, "#333333", cap=0.09)
        c.text(ax_a.sx(i), ax_a.sy(v + sd) - 7, "%.1f" % v, size=6.2, anchor="middle")
    ax_a.panel_title("A. Token fertility",
                     "bar = ratio; whisker = 1 SD across the 38 documents; tokens include EOS/special IDs",
                     width=620)

    ax_b = Axes(c, 1140, TOP, 1750, bottom)
    ax_b.xlim_set(-0.55, 4.55)
    ax_b.ylim_set(0, 6.5)
    ax_b.frame(grid_y=True)
    ax_b.y_axis("UTF-8 bytes per token", fmtf=fmt_g)
    cat_axis(ax_b, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        v = D["intrinsic"][a]["bytes_per_token"]
        vbar(ax_b, i, v, 0.54, COLOR[a])
        c.text(ax_b.sx(i), ax_b.sy(v) - 7, "%.2f" % v, size=6.2, anchor="middle")
    ax_b.panel_title("B. Bytes per emitted token",
                     "higher = fewer tokens per byte; no per-document dispersion was measured",
                     width=610)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 3
def render_composition():
    fid = "fig03_vocabulary_composition"
    c, m, py1 = new_canvas(fid, 145)
    bottom = py1 - 96

    ax_a = Axes(c, 360, TOP, 840, bottom)
    ax_a.xlim_set(0, 3700)
    ax_a.ylim_set(4.55, -0.55)
    ax_a.frame(grid_y=False, grid_x=True)
    ax_a.x_axis("declared vocabulary entries", fmtf=fmt_g, ticks=[0, 1000, 2000, 3000])
    row_labels(ax_a, [ROWL[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        v = D["intrinsic"][a]["vocab_size"]
        hbar_frac(ax_a, i, v, 0.50, 5.1, COLOR[a])
        c.text(ax_a.sx(v) + 6, ax_a.sy(i) + 2.4, "%d" % v, size=6.4, weight="bold")
    ax_a.panel_title("A. Total declared size", "entries; linear scale", width=480)

    ax_b = Axes(c, 1180, TOP, 1700, bottom)
    ax_b.xlim_set(0, 3700)
    ax_b.ylim_set(4.55, -0.55)
    ax_b.frame(grid_y=False, grid_x=True)
    ax_b.x_axis("declared vocabulary entries", fmtf=fmt_g, ticks=[0, 1000, 2000, 3000])
    row_labels(ax_b, [ROWL[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        comp = D["intrinsic"][a]["vocab_composition"]
        x = 0.0
        for cat in CAT_ORDER:
            n = comp.get(cat, 0)
            if not n:
                continue
            x0, x1 = x, x + n
            h = 0.50 * (ax_b.y1 - ax_b.y0) / 5.1
            c.rect(ax_b.sx(x0), ax_b.sy(i) - h / 2.0, ax_b.sx(x1) - ax_b.sx(x0), h,
                   fill=CAT_COLOR[cat], stroke="#ffffff", sw=0.7)
            if n >= 40 and (ax_b.sx(x1) - ax_b.sx(x0)) > 54:
                c.text((ax_b.sx(x0) + ax_b.sx(x1)) / 2.0, ax_b.sy(i) + 2.3, "%d" % n,
                       size=5.2, anchor="middle", fill="#ffffff")
            x = x1
        c.text(ax_b.sx(x) + 6, ax_b.sy(i) + 2.4, "%d" % x, size=6.2, weight="bold")
    ax_b.panel_title("B. Category composition", "stacked; categories are tokenizer-specific", width=520)

    items = [(CAT_LABEL[k], CAT_COLOR[k], "box") for k in CAT_ORDER]
    c.legend(LEFT, py1 - 18, items, size=6.2, sw=9, gap=2.4, per_row=8, max_width=WIDTH)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 4
def render_unk():
    fid = "fig04_unk_and_oov"
    c, m, py1 = new_canvas(fid, 145)
    bottom = py1 - 62

    ax_a = Axes(c, 250, TOP, 860, bottom)
    ax_a.xlim_set(-0.55, 4.55)
    ax_a.ylim_set(0, 30)
    ax_a.frame(grid_y=True)
    ax_a.y_axis("UNK IDs / emitted tokens (%)", fmtf=fmt_g)
    cat_axis(ax_a, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        v = D["intrinsic"][a]["unknown_token_rate"] * 100
        vbar(ax_a, i, v, 0.54, COLOR[a])
        if v >= 3:
            c.text(ax_a.sx(i), ax_a.sy(v) - 7, "%.2f%%" % v, size=6.2, anchor="middle")
        else:
            c.text(ax_a.sx(i), ax_a.sy(0) - 8, "%.3f%%" % v, size=5.8, anchor="middle")
    c.text(ax_a.sx(4), ax_a.sy(3.0), "0.015%: bar below\nvisible height", size=5.2,
           anchor="middle", fill=MUTED)
    ax_a.panel_title("A. Unknown-token rate",
                     "all emitted IDs including specials; exact 0.000% for BPE, 0.015% for the character arm",
                     width=610)

    ax_b = Axes(c, 1120, TOP, 1750, bottom)
    ax_b.xlim_set(0, 60)
    ax_b.ylim_set(3.55, -0.55)
    ax_b.frame(grid_y=False, grid_x=True)
    ax_b.x_axis("percent", fmtf=fmt_g)
    oov = D["intrinsic"]["aww_candidate"]["source_word_oov"]
    rows = [
        ("unknown source\ntypes\n(%d / %d)" % (oov["unique_unknown_types"], oov["unique_source_types"]),
         oov["unknown_type_rate"] * 100),
        ("unknown source\noccurrences\n(%d / 1200)" % oov["unknown_token_occurrences"],
         oov["unknown_token_rate"] * 100),
    ]
    for i, (lab, v) in enumerate(rows):
        c.text(ax_b.x0 - 10, ax_b.sy(i) + 2.2, lab, size=6.0, anchor="end")
        hbar_frac(ax_b, i, v, 0.44, 4.1, "#009E73")
        c.text(ax_b.sx(v) + 5, ax_b.sy(i) + 2.4, "%.1f%%" % v, size=6.4, weight="bold")
    by = oov["by_category"]
    labels = [("alphabetic", "alphabetic %d" % by["alphabetic"], "#59A14F"),
              ("mixed", "mixed %d" % by["mixed"], "#EDC948")]
    x = 0.0
    for key, lab, colour in labels:
        n = by[key]
        w = n / oov["unique_source_types"] * 100.0
        h = 0.44 * (ax_b.y1 - ax_b.y0) / 4.1
        c.rect(ax_b.sx(x), ax_b.sy(2.55) - h / 2.0, ax_b.sx(x + w) - ax_b.sx(x), h,
               fill=colour, stroke="#ffffff", sw=0.7)
        c.text(ax_b.sx(x + w / 2.0), ax_b.sy(2.55) + 2.2, lab, size=5.0, anchor="middle",
               fill="#ffffff" if key == "alphabetic" else INK)
        x += w
    c.text(ax_b.x0 - 10, ax_b.sy(2.55) + 2.2, "unknown types\nby category", size=6.0, anchor="end")
    ax_b.panel_title("B. Source-word OOV (AWW only)",
                     "measured at fit time over 618 unique source types; bars are shares of types/occurrences",
                     width=620)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 5
def render_preservation():
    fid = "fig05_preservation"
    c, m, py1 = new_canvas(fid, 145)

    ax_a = Axes(c, 250, TOP, 870, py1 - 48)
    ax_a.xlim_set(-0.55, 4.55)
    ax_a.ylim_set(0, 100)
    ax_a.frame(grid_y=True)
    ax_a.y_axis("documents reconstructed exactly (%)", fmtf=fmt_g)
    cat_axis(ax_a, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        rt = D["intrinsic"][a]["round_trip"]
        if rt["status"] == "NOT SUPPORTED":
            c.rect(ax_a.sx(i - 0.27), ax_a.sy(21), ax_a.sx(i + 0.27) - ax_a.sx(i - 0.27),
                   ax_a.sy(0) - ax_a.sy(21), fill="#fdf1ec", stroke="#D55E00", sw=1.0, dash="4,3")
            c.text(ax_a.sx(i), ax_a.sy(9), "NOT\nSUPPORTED", size=5.6, anchor="middle",
                   fill="#D55E00", weight="bold")
        else:
            v = rt["exact_rate"] * 100
            vbar(ax_a, i, v, 0.52, COLOR[a])
            c.text(ax_a.sx(i), ax_a.sy(v) - 7, "%.2f%%" % v, size=6.2, anchor="middle")
    ax_a.panel_title("A. Exact source-text round trip",
                     "100% axis; hatched slot = no declared contract, never 0%",
                     width=620)

    ax_b = Axes(c, 1120, TOP, 1750, py1 - 96)
    ax_b.xlim_set(0, 100)
    ax_b.ylim_set(4.55, -0.55)
    ax_b.frame(grid_y=False, grid_x=True)
    ax_b.x_axis("score (%)", fmtf=fmt_g)
    row_labels(ax_b, [ROWL[a] for a in ARMS], size=6.2)
    series_defs = [
        ("word F1", "mean_word_multiset_f1", "#0072B2", -0.26),
        ("character F1", "mean_char_multiset_f1", "#009E73", 0.0),
        ("character sequence", "mean_char_sequence_similarity", "#E69F00", 0.26),
    ]
    for i, a in enumerate(ARMS):
        wm = D["intrinsic"][a]["word_metrics"]["mean_word_multiset_f1"]
        cm = D["intrinsic"][a]["char_metrics"]
        vals = {"mean_word_multiset_f1": wm,
                "mean_char_multiset_f1": cm["mean_char_multiset_f1"],
                "mean_char_sequence_similarity": cm["mean_char_sequence_similarity"]}
        for label, key, colour, off in series_defs:
            v = vals[key] * 100
            h = 0.17 * (ax_b.y1 - ax_b.y0) / 5.1
            c.rect(ax_b.sx(0), ax_b.sy(i + off) - h / 2.0, ax_b.sx(v) - ax_b.sx(0), h,
                   fill=colour)
            if key == "mean_word_multiset_f1":
                if v > 94:
                    c.text(ax_b.sx(v) - 4, ax_b.sy(i + off) + 2.0, "%.3f" % (v / 100.0),
                           size=5.2, anchor="end", fill="#ffffff")
                else:
                    c.text(ax_b.sx(v) + 4, ax_b.sy(i + off) + 2.0, "%.3f" % (v / 100.0), size=5.2)
        if a.startswith("rtf"):
            c.text(ax_b.sx(100) + 5, ax_b.sy(i) + 2.4, "†", size=6.4, fill="#D55E00")
    items = [("word F1", "#0072B2", "box"),
             ("char F1", "#009E73", "box"),
             ("char sequence", "#E69F00", "box")]
    c.legend(1120, py1 - 28, items, size=6.0, sw=9, gap=2.4, max_width=620)
    ax_b.panel_title("B. Word and character preservation",
                     "bars, 0-100%: word multiset F1, character multiset F1, character sequence similarity",
                     width=620)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figures 6/7
def render_latency(direction):
    fid = "fig06_encode_latency" if direction == "encode" else "fig07_decode_latency"
    c, m, py1 = new_canvas(fid, 150)
    if direction == "encode":
        ylim = (0.004, 70.0)
        ylab = "encode latency (ms, log scale)"
    else:
        ylim = (0.0025, 0.2)
        ylab = "decode latency (ms, log scale)"
    bottom = py1 - 48

    ax_a = Axes(c, 250, TOP, 870, bottom, ylog=True)
    ax_a.xlim_set(-0.55, 4.55)
    ax_a.ylim_set(*ylim)
    ax_a.frame(grid_y=True)
    ax_a.y_axis(ylab, fmtf=fmt_g)
    cat_axis(ax_a, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        st = D["latency"][a][direction]
        p50, p95, p99 = st["pooled"]["p50_ms"], st["pooled"]["p95_ms"], st["pooled"]["p99_ms"]
        colour = COLOR[a]
        c.line(ax_a.sx(i), ax_a.sy(p50), ax_a.sx(i), ax_a.sy(p99), stroke=colour, sw=2.4)
        for v, cap in ((p99, 0.11), (p95, 0.07), (p50, 0.11)):
            c.line(ax_a.sx(i - cap), ax_a.sy(v), ax_a.sx(i + cap), ax_a.sy(v), stroke=colour, sw=1.3)
        c.circle(ax_a.sx(i), ax_a.sy(p50), 4.0, fill=colour, stroke="#ffffff", sw=0.9)
        c.text(ax_a.sx(i) + 0.16, ax_a.sy(p50) + 2.2, ("%.4g" % p50), size=6.0)
    ax_a.panel_title("A. Pooled percentiles over 266 operations",
                     "dot = p50, tick = p95, whisker end = p99; 266 = 38 documents x 7 runs, not 266 independent runs",
                     width=620)

    ax_b = Axes(c, 1120, TOP, 1750, bottom, ylog=True)
    ax_b.xlim_set(-0.55, 4.55)
    ax_b.ylim_set(*ylim)
    ax_b.frame(grid_y=True)
    ax_b.y_axis(ylab, fmtf=fmt_g)
    cat_axis(ax_b, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        st = D["latency"][a][direction]
        colour = COLOR[a]
        for j, r in enumerate(st["per_run"]):
            c.circle(ax_b.sx(i + JITTER[j]), ax_b.sy(r["mean_ms"]), 3.0, fill=colour,
                     stroke="#ffffff", sw=0.6, opacity=0.9)
        rl = st["run_level"]
        lo = max(ylim[0], rl["mean_ms"] - rl["sd_ms"])
        errbar_v(ax_b, i, lo, rl["mean_ms"] + rl["sd_ms"], "#333333", cap=0.11, sw=1.3)
        c.line(ax_b.sx(i - 0.24), ax_b.sy(rl["mean_ms"]), ax_b.sx(i + 0.24), ax_b.sy(rl["mean_ms"]),
               stroke="#333333", sw=1.8)
        c.text(ax_b.sx(i), ax_b.sy(rl["max_ms"]) - 7, "x%.2f" % rl["max_over_min"],
               size=5.6, anchor="middle", fill=MUTED)
    ax_b.panel_title("B. Per-run means (7 x 38)",
                     "dots = run means; bar = mean of run means with +/-1 SD across runs; xN = max/min run mean",
                     width=620)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 8
def render_throughput():
    fid = "fig08_encode_throughput"
    c, m, py1 = new_canvas(fid, 135)
    ax = Axes(c, 270, TOP, 1740, py1 - 48, ylog=True)
    ax.xlim_set(-0.55, 4.55)
    ax.ylim_set(0.004, 60.0)
    ax.frame(grid_y=True)
    ax.y_axis("encode throughput (MB/s, log scale)", fmtf=fmt_g)
    cat_axis(ax, [SHORT[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        t = D["throughput"][a]["encode_mb_s"]
        colour = COLOR[a]
        for j, r in enumerate(t["per_run"]):
            c.circle(ax.sx(i + JITTER[j]), ax.sy(r["encode_mb_s"]), 3.2, fill=colour,
                     stroke="#ffffff", sw=0.6)
        rl = t["run_level"]
        errbar_v(ax, i, max(0.004, rl["mean"] - rl["sd"]), rl["mean"] + rl["sd"], "#333333", cap=0.11)
        c.line(ax.sx(i - 0.24), ax.sy(rl["mean"]), ax.sx(i + 0.24), ax.sy(rl["mean"]),
               stroke="#333333", sw=1.8)
        c.text(ax.sx(i) + 0.16, ax.sy(rl["mean"]) + 2.2, "%.3g" % rl["mean"], size=6.2, weight="bold")
        c.text(ax.sx(i), ax.sy(rl["min"]) + 13, "%.2fx" % (rl["max"] / rl["min"]), size=5.4,
               anchor="middle", fill=MUTED)
    ax.panel_title("Encode throughput by run",
                   "dots = 7 run throughputs (source bytes / encode seconds); bar = mean with +/-1 SD across runs; "
                   "xN = max/min run throughput",
                   width=1470)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 9
def render_scaling():
    fid = "fig09_length_scaling"
    c, m, py1 = new_canvas(fid, 150)
    bottom = py1 - 100

    ax_a = Axes(c, 250, TOP, 860, bottom, xlog=True, ylog=True)
    ax_a.xlim_set(7.5, 290)
    ax_a.ylim_set(0.0015, 400)
    ax_a.frame(grid_y=True, grid_x=True)
    ax_a.y_axis("median encode latency (ms, log)", fmtf=fmt_g)
    ax_a.x_axis("input length (words, log)", fmtf=fmt_g, ticks=[8, 16, 32, 64, 128, 256])
    for a in ARMS:
        pts = D["scaling"][a]["points"]
        xs = [p["input_words"] for p in pts]
        band(ax_a, xs, [p["encode_min_ms"] for p in pts], [p["encode_max_ms"] for p in pts],
             COLOR[a], opacity=0.13)
        series(ax_a, xs, [p["encode_median_ms"] for p in pts], COLOR[a], sw=1.7, r=2.7)
    ax_a.panel_title("A. Absolute latency", "line = median of 15 repeats; band = sealed min-max", width=610)

    ax_b = Axes(c, 1140, TOP, 1750, bottom, xlog=True, ylog=True)
    ax_b.xlim_set(7.5, 290)
    ax_b.ylim_set(1, 100)
    ax_b.frame(grid_y=True, grid_x=True)
    ax_b.y_axis("relative to each arm's 8-word median (log)", fmtf=fmt_g)
    ax_b.x_axis("input length (words, log)", fmtf=fmt_g, ticks=[8, 16, 32, 64, 128, 256])
    for a in ARMS:
        pts = D["scaling"][a]["points"]
        series(ax_b, [p["input_words"] for p in pts], [p["encode_normalized"] for p in pts],
               COLOR[a], sw=1.7, r=2.7)
    ax_b.panel_title("B. Normalised growth", "all curves start at 1.0; descriptive log-log fit", width=610)
    items = [("%s %.2f" % (SHORT[a][0] + " " + SHORT[a][1], D["scaling"][a]["encode_loglog_slope"]),
              COLOR[a], "line") for a in ARMS]
    c.legend(LEFT, py1 - 26, items, size=5.9, sw=11, gap=2.2, per_row=5, max_width=WIDTH)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 10
def render_memory():
    fid = "fig10_memory"
    c, m, py1 = new_canvas(fid, 130)
    ax = Axes(c, 390, TOP, 1660, py1 - 100)
    ax.xlim_set(0, 0.30)
    ax.ylim_set(4.55, -0.55)
    ax.frame(grid_y=False, grid_x=True)
    ax.x_axis("peak Python allocation (MB)", fmtf=fmt_g, ticks=[0, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30])
    row_labels(ax, [ROWL[a] for a in ARMS])
    for i, a in enumerate(ARMS):
        mm = D["memory"][a]
        for off, key, colour in ((-0.22, "encode_peak_mb", "#0072B2"),
                                 (0.22, "encode_plus_decode_peak_mb", "#56B4E9")):
            v = mm[key]
            h = 0.17 * (ax.y1 - ax.y0) / 5.1
            c.rect(ax.sx(0), ax.sy(i + off) - h / 2.0, ax.sx(v) - ax.sx(0), h,
                   fill=colour, stroke="#ffffff", sw=0.6)
            if key == "encode_peak_mb" or abs(v - mm["encode_peak_mb"]) > 0.002:
                c.text(ax.sx(v) + 5, ax.sy(i + off) + 2.0, "%.3f" % v, size=5.4)
            else:
                c.text(ax.sx(v) + 5, ax.sy(i + off) + 2.0, "%.3f*" % v, size=5.4)
    items = [("encode peak", "#0072B2", "box"), ("encode + decode peak", "#56B4E9", "box")]
    c.legend(LEFT + 360, py1 - 30, items, size=6.2, sw=10, gap=3.0)
    ax.panel_title("Peak Python allocation: encode vs encode + decode",
                   "tracemalloc peaks, MB; n = 1 per arm; decode-only peak is NOT MEASURED; * = combined peak within 0.002 MB of encode peak",
                   width=1270)
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


# ---------------------------------------------------------------- figure 11
def render_robustness():
    fid = "fig11_robustness"
    c, m, py1 = new_canvas(fid, 165)
    col_label_w = 340
    col_w = (WIDTH - col_label_w) / 5.0

    def header(top, title, subtitle):
        c.text(LEFT, top, title, size=8.6, weight="bold")
        c.text(LEFT, top + 24, subtitle, size=6.0, fill=MUTED)
        c.text(LEFT + 2, top + 50, "probe", size=6.2, weight="bold", fill=MUTED)
        for j, a in enumerate(ARMS):
            c.text(LEFT + col_label_w + j * col_w + col_w / 2.0, top + 50,
                   SHORT[a][0] + " " + SHORT[a][1], size=6.0, anchor="middle", weight="bold")
        return top + 68

    def cell(x0, y, state, text, row_h=30):
        fill = {"ok": "#eaf2f8", "error": "#fbeae2", "accepted": "#fbeae2", "na": "#f4f4f4"}[state]
        c.rect(x0 + 2, y + 2, col_w - 4, row_h - 4, fill=fill, stroke="#ffffff", sw=0.8)
        c.text(x0 + col_w / 2.0, y + row_h / 2.0 + 2.2, text, size=5.8, anchor="middle",
               weight="bold" if state in ("error", "accepted") else "normal",
               fill="#D55E00" if state in ("error", "accepted") else INK)

    top = 200
    y = header(top, "A. Adversarial text inputs: encode outcome",
               "13 inputs per arm; RTF source-text round trip remains NOT SUPPORTED for every input")
    probes = list(D["robustness"]["rtf_published"]["adversarial_inputs"].keys())
    for i, pb in enumerate(probes):
        c.text(LEFT + 2, y + 19, pb.replace("_", " "), size=5.8)
        for j, a in enumerate(ARMS):
            rec = D["robustness"][a]["adversarial_inputs"][pb]
            if rec["encode"] == "ok":
                state, text = "ok", "ok"
            else:
                state, text = "error", "error"
            cell(LEFT + col_label_w + j * col_w, y, state, text)
        y += 30
    y += 44

    y = header(y, "B. Malformed saved-state probes",
               "load/save contract must reject malformed state; ACCEPTED* = unexpected acceptance")
    states = ["load_valid", "save_valid", "wrong_version", "duplicate_ids", "empty_file", "not_json",
              "truncated_file", "json_scalar", "null_json"]
    for st in states:
        c.text(LEFT + 2, y + 19, st.replace("_", " "), size=5.8)
        for j, a in enumerate(ARMS):
            rec = D["robustness"][a]["malformed_state"].get(st, {})
            if rec.get("unexpected_acceptance"):
                state, text = "accepted", "ACCEPTED*"
            elif rec.get("outcome") == "ok":
                state, text = "ok", "accepted"
            else:
                state, text = "ok", "rejected"
            cell(LEFT + col_label_w + j * col_w, y, state, text)
        y += 30
    y += 44

    c.text(LEFT, y, "C. Invalid-ID handling, determinism and sealed findings", size=8.6, weight="bold")
    c.text(LEFT + 2, y + 22, "invalid-ID probes (9 per arm)", size=6.0, weight="bold")
    ly = y + 40
    for a in ARMS:
        inv = D["robustness"][a]["invalid_ids"]
        c.text(LEFT + 6, ly, LABEL[a], size=5.6)
        c.text(LEFT + 250, ly, "%d accepted, %d errored" % (inv["accepted_count"], inv["error_count"]),
               size=5.6)
        ly += 18
    det = D["determinism"]
    n_all = sum(1 for a in ARMS if det[a]["all_identical"])
    xproc = sum(1 for a in ARMS if D["robustness"][a]["cross_process_match"])
    c.text(LEFT + 2, ly + 6,
           "Repeat cycles: %d/%d arms bit-identical; cross-process ID hash match: %d/%d arms."
           % (n_all, len(ARMS), xproc, len(ARMS)), size=5.6)
    c.text(LEFT + 2, ly + 24, "Accepted invalid IDs are observations: the decode contract does not require an exception.",
           size=5.2, fill=MUTED)

    fx = LEFT + 830
    c.text(fx, y + 22, "Sealed findings (verbatim, %d total)"
           % sum(len(D["robustness"][a]["findings"]) for a in ARMS), size=6.0, weight="bold")
    fy = y + 42
    for a in ARMS:
        for f in D["robustness"][a]["findings"]:
            for line in wrap_lines("- " + f, RIGHT - fx, 5.6):
                c.text(fx, fy, line, size=5.6)
                fy += 26
            fy += 4
    c.text(fx, fy + 4, "A finding count is not a severity score.", size=5.4, fill=MUTED)
    if fy + 16 > py1:
        raise SystemExit("fig11 findings overflow: %s > %s" % (fy, py1))
    draw_caption(c, m, py1 + 18)
    footer(c, m)
    c.save(FIG / (fid + ".svg"))


RENDERERS = [
    render_capabilities,
    render_fertility,
    render_composition,
    render_unk,
    render_preservation,
    lambda: render_latency("encode"),
    lambda: render_latency("decode"),
    render_throughput,
    render_scaling,
    render_memory,
    render_robustness,
]


def main():
    FIG.mkdir(parents=True, exist_ok=True)
    for fn in RENDERERS:
        fn()
        print("rendered", getattr(fn, "__name__", "latency"))
    for p in sorted(FIG.glob("*.svg")):
        print(p.name, p.stat().st_size)


if __name__ == "__main__":
    main()
