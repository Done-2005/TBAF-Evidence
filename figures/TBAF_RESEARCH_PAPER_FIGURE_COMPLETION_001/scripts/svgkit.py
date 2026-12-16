"""Minimal deterministic SVG plotting primitives (no third-party dependencies).

Units: 1 unit = 0.1 mm. Font sizes are given in points and converted at 1 pt = 3.5278 units,
so a 18 cm wide figure rendered at 1800 units prints at true physical size.
"""

import json
import math

PT = 3.5278
FONT = "'DejaVu Sans','Segoe UI',Verdana,Arial,Helvetica,sans-serif"

INK = "#1a1a1a"
MUTED = "#5c5c5c"
GRID = "#d9d9d9"
AXIS = "#333333"

# Colour-blind-safe palette (Okabe-Ito) plus neutral status colours.
STATUS = {
    "MEASURED": "#0072B2",
    "SUPPORTED": "#0072B2",
    "NOT SUPPORTED": "#D55E00",
    "NOT MEASURED": "#8c8c8c",
    "NOT APPLICABLE": "#b3b3b3",
    "ERROR": "#D55E00",
    "UNEXPECTED": "#D55E00",
}


def esc(s):
    return (str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
            .replace('"', "&quot;"))


def fmt(v, sig=3):
    if v is None:
        return "—"
    if v == 0:
        return "0"
    a = abs(v)
    if a >= 100:
        return "%.0f" % v
    if a >= 10:
        return "%.1f" % v
    if a >= 1:
        return "%.2f" % v
    return "%.3g" % v


GLYPH = 0.58  # conservative average glyph advance in em for DejaVu Sans


def text_width(s, size):
    return GLYPH * size * PT * len(str(s))


class Canvas:
    def __init__(self, w_mm, h_mm, fig_id, title):
        self.W = int(round(w_mm * 10))
        self.H = int(round(h_mm * 10))
        self.fig_id = fig_id
        self.title = title
        self.el = []
        self.meta = {}

    # ---------- primitives ----------
    def text(self, x, y, s, size=9, anchor="start", weight="normal", fill=INK,
             rotate=None, opacity=None, style=None):
        if s is None or str(s) == "":
            return
        if "\n" in str(s):
            lines = str(s).split("\n")
            for i, ln in enumerate(lines):
                self.text(x, y + i * size * PT * 1.16, ln, size=size, anchor=anchor,
                          weight=weight, fill=fill, rotate=rotate, opacity=opacity, style=style)
            return
        attrs = [
            'x="%.2f"' % x, 'y="%.2f"' % y,
            'font-family="%s"' % FONT, 'font-size="%.2f"' % (size * PT),
            'fill="%s"' % fill, 'text-anchor="%s"' % anchor,
        ]
        if weight != "normal":
            attrs.append('font-weight="%s"' % weight)
        if style:
            attrs.append('font-style="%s"' % style)
        if opacity is not None:
            attrs.append('fill-opacity="%.3f"' % opacity)
        if rotate:
            attrs.append('transform="rotate(%.2f %.2f %.2f)"' % (rotate, x, y))
        self.el.append("<text %s>%s</text>" % (" ".join(attrs), esc(s)))

    def line(self, x1, y1, x2, y2, stroke=AXIS, sw=1.0, dash=None, opacity=None):
        attrs = ['x1="%.2f"' % x1, 'y1="%.2f"' % y1, 'x2="%.2f"' % x2, 'y2="%.2f"' % y2,
                 'stroke="%s"' % stroke, 'stroke-width="%.2f"' % sw]
        if dash:
            attrs.append('stroke-dasharray="%s"' % dash)
        if opacity is not None:
            attrs.append('stroke-opacity="%.3f"' % opacity)
        self.el.append("<line %s/>" % " ".join(attrs))

    def rect(self, x, y, w, h, fill="none", stroke=None, sw=1.0, opacity=None,
             rx=0, dash=None):
        if w < 0:
            x += w
            w = -w
        if h < 0:
            y += h
            h = -h
        attrs = ['x="%.2f"' % x, 'y="%.2f"' % y, 'width="%.2f"' % w, 'height="%.2f"' % h,
                 'fill="%s"' % fill]
        if rx:
            attrs.append('rx="%.2f"' % rx)
        if stroke:
            attrs.append('stroke="%s"' % stroke)
            attrs.append('stroke-width="%.2f"' % sw)
        if opacity is not None:
            attrs.append('fill-opacity="%.3f"' % opacity)
        if dash:
            attrs.append('stroke-dasharray="%s"' % dash)
        self.el.append("<rect %s/>" % " ".join(attrs))

    def path(self, d, fill="none", stroke=AXIS, sw=1.2, opacity=None, dash=None):
        attrs = ['d="%s"' % d, 'fill="%s"' % fill, 'stroke="%s"' % stroke,
                 'stroke-width="%.2f"' % sw]
        if opacity is not None:
            attrs.append('stroke-opacity="%.3f"' % opacity)
        if dash:
            attrs.append('stroke-dasharray="%s"' % dash)
        self.el.append("<path %s/>" % " ".join(attrs))

    def circle(self, cx, cy, r, fill, stroke=None, sw=1.0, opacity=None):
        attrs = ['cx="%.2f"' % cx, 'cy="%.2f"' % cy, 'r="%.2f"' % r, 'fill="%s"' % fill]
        if stroke:
            attrs.append('stroke="%s"' % stroke)
            attrs.append('stroke-width="%.2f"' % sw)
        if opacity is not None:
            attrs.append('fill-opacity="%.3f"' % opacity)
        self.el.append("<circle %s/>" % " ".join(attrs))

    def polygon(self, pts, fill, opacity=None, stroke=None, sw=1.0):
        d = " ".join("%.2f,%.2f" % p for p in pts)
        attrs = ['points="%s"' % d, 'fill="%s"' % fill]
        if opacity is not None:
            attrs.append('fill-opacity="%.3f"' % opacity)
        if stroke:
            attrs.append('stroke="%s"' % stroke)
            attrs.append('stroke-width="%.2f"' % sw)
        self.el.append("<polygon %s/>" % " ".join(attrs))

    # ---------- text helpers ----------
    def wrapped(self, x, y, width, s, size=7, lh=1.35, fill=INK, anchor="start", weight="normal"):
        maxw = width
        words = str(s).split()
        line = ""
        out = []
        for w in words:
            trial = (line + " " + w).strip()
            if text_width(trial, size) <= maxw or not line:
                line = trial
            else:
                out.append(line)
                line = w
        if line:
            out.append(line)
        for i, ln in enumerate(out):
            self.text(x, y + i * size * PT * lh, ln, size=size, fill=fill, anchor=anchor, weight=weight)
        return y + len(out) * size * PT * lh

    def caption(self, x, y, width, items, size=7, lh=1.35, gap=2.2, bullet="•"):
        for it in items:
            if it is None:
                y += gap * 10
                continue
            y = self.wrapped(x, y, width, "%s %s" % (bullet, it) if bullet else it, size=size, lh=lh)
            y += gap * 10
        return y

    def legend(self, x, y, items, size=7.5, sw=11, gap=4, per_row=None, max_width=None):
        """items: list of (label, colour, kind) with kind in {'box','line','hatch'}."""
        cx = x
        cy = y
        row_start = x
        for i, (label, colour, kind) in enumerate(items):
            w = sw + 3 + text_width(label, size) + gap * 10
            if max_width and cx + w > x + max_width:
                cx = row_start
                cy += size * PT * 1.9
            if kind == "line":
                self.line(cx, cy - size * PT * 0.32, cx + sw, cy - size * PT * 0.32,
                          stroke=colour, sw=2.6)
            elif kind == "hatch":
                self.rect(cx, cy - size * PT * 0.85, sw, size * PT * 0.85, fill="#ffffff",
                          stroke=colour, sw=1.0, dash="3,2")
            else:
                self.rect(cx, cy - size * PT * 0.85, sw, size * PT * 0.85, fill=colour)
            self.text(cx + sw + 3, cy, label, size=size, fill=INK)
            cx += w
        return cy

    def metadata(self, obj):
        self.meta = obj

    def save(self, path):
        head = (
            '<?xml version="1.0" encoding="UTF-8"?>\n'
            '<svg xmlns="http://www.w3.org/2000/svg" width="%.1fmm" height="%.1fmm" '
            'viewBox="0 0 %.0f %.0f" role="img" aria-labelledby="t d">\n'
            % (self.W / 10.0, self.H / 10.0, self.W, self.H)
        )
        head += "<title id=\"t\">%s</title>\n" % esc(self.title)
        head += "<desc id=\"d\">%s</desc>\n" % esc(self.meta.get("desc", self.title))
        head += "<metadata>%s</metadata>\n" % esc(json.dumps(self.meta, sort_keys=True))
        head += '<rect x="0" y="0" width="%d" height="%d" fill="#ffffff"/>\n' % (self.W, self.H)
        tail = "</svg>\n"
        path.write_text(head + "\n".join(self.el) + "\n" + tail, encoding="utf-8", newline="\n")


def nice_ticks(lo, hi, target=5):
    if hi <= lo:
        hi = lo + 1
    raw = (hi - lo) / float(target)
    exp = math.floor(math.log10(raw))
    base = 10 ** exp
    for m in (1, 2, 2.5, 5, 10):
        step = m * base
        if (hi - lo) / step <= target + 2:
            break
    start = math.floor(lo / step) * step
    ticks = []
    v = start
    while v <= hi + step * 0.5:
        if v >= lo - step * 1e-9:
            ticks.append(round(v, 10))
        v += step
    return ticks


def log_decades(lo, hi):
    d0 = math.floor(math.log10(lo))
    d1 = math.ceil(math.log10(hi))
    majors = [10.0 ** e for e in range(d0, d1 + 1)]
    minors = []
    for e in range(d0, d1 + 1):
        for m in (2, 3, 4, 5, 6, 7, 8, 9):
            v = m * 10.0 ** e
            if lo * 0.999 <= v <= hi * 1.001:
                minors.append(v)
    return [m for m in majors if lo * 0.999 <= m <= hi * 1.001], minors


class Axes:
    def __init__(self, c, x0, y0, x1, y1, xlog=False, ylog=False):
        self.c = c
        self.x0, self.y0, self.x1, self.y1 = x0, y0, x1, y1
        self.xlog, self.ylog = xlog, ylog
        self.xlim = (0.0, 1.0)
        self.ylim = (0.0, 1.0)

    def xlim_set(self, lo, hi):
        self.xlim = (lo, hi)

    def ylim_set(self, lo, hi):
        self.ylim = (lo, hi)

    def sx(self, v):
        lo, hi = self.xlim
        if self.xlog:
            f = (math.log10(v) - math.log10(lo)) / (math.log10(hi) - math.log10(lo))
        else:
            f = (v - lo) / (hi - lo)
        return self.x0 + f * (self.x1 - self.x0)

    def sy(self, v):
        lo, hi = self.ylim
        if self.ylog:
            f = (math.log10(v) - math.log10(lo)) / (math.log10(hi) - math.log10(lo))
        else:
            f = (v - lo) / (hi - lo)
        return self.y1 - f * (self.y1 - self.y0)

    def frame(self, grid_y=True, grid_x=False):
        c = self.c
        if grid_y:
            if self.ylog:
                majors, minors = log_decades(self.ylim[0], self.ylim[1])
                for v in majors:
                    c.line(self.x0, self.sy(v), self.x1, self.sy(v), stroke=GRID, sw=0.8)
            else:
                for v in nice_ticks(*self.ylim):
                    c.line(self.x0, self.sy(v), self.x1, self.sy(v), stroke=GRID, sw=0.8)
        if grid_x:
            if self.xlog:
                majors, minors = log_decades(self.xlim[0], self.xlim[1])
                for v in majors:
                    c.line(self.sx(v), self.y0, self.sx(v), self.y1, stroke=GRID, sw=0.8)
            else:
                for v in nice_ticks(*self.xlim):
                    c.line(self.sx(v), self.y0, self.sx(v), self.y1, stroke=GRID, sw=0.8)
        c.line(self.x0, self.y0, self.x1, self.y0, stroke=AXIS, sw=1.1)
        c.line(self.x0, self.y0, self.x0, self.y1, stroke=AXIS, sw=1.1)

    def y_axis(self, label=None, fmtf=fmt, size=7.5, minor=True, ticks=None):
        c = self.c
        if self.ylog:
            majors, minors = log_decades(self.ylim[0], self.ylim[1])
            if ticks is not None:
                majors = ticks
            for v in majors:
                y = self.sy(v)
                c.line(self.x0 - 4, y, self.x0, y, stroke=AXIS, sw=1.0)
                c.text(self.x0 - 7, y + size * PT * 0.33, fmtf(v), size=size, anchor="end", fill=MUTED)
            if minor:
                for v in minors:
                    y = self.sy(v)
                    c.line(self.x0 - 2.2, y, self.x0, y, stroke=AXIS, sw=0.7)
        else:
            for v in (ticks if ticks is not None else nice_ticks(*self.ylim)):
                y = self.sy(v)
                c.line(self.x0 - 4, y, self.x0, y, stroke=AXIS, sw=1.0)
                c.text(self.x0 - 7, y + size * PT * 0.33, fmtf(v), size=size, anchor="end", fill=MUTED)
        if label:
            if self.ylog:
                majors, _ = log_decades(self.ylim[0], self.ylim[1])
            else:
                majors = ticks if ticks is not None else nice_ticks(*self.ylim)
            widest = max([text_width(fmtf(v), size) for v in majors] + [0.0])
            c.text(self.x0 - 12 - widest - 20, (self.y0 + self.y1) / 2.0, label, size=8,
                   anchor="middle", fill=INK, rotate=-90)

    def x_axis(self, label=None, fmtf=fmt, size=7.5, rotate=0, ticks=None):
        c = self.c
        if self.xlog:
            majors, minors = log_decades(self.xlim[0], self.xlim[1])
            if ticks is not None:
                majors = ticks
            for v in majors:
                x = self.sx(v)
                c.line(x, self.y1, x, self.y1 + 4, stroke=AXIS, sw=1.0)
                c.text(x, self.y1 + 14, fmtf(v), size=size, anchor="middle", fill=MUTED, rotate=rotate)
            for v in minors:
                x = self.sx(v)
                c.line(x, self.y1, x, self.y1 + 2.2, stroke=AXIS, sw=0.7)
        else:
            for v in (ticks if ticks is not None else nice_ticks(*self.xlim)):
                x = self.sx(v)
                c.line(x, self.y1, x, self.y1 + 4, stroke=AXIS, sw=1.0)
                c.text(x, self.y1 + 14, fmtf(v), size=size, anchor="middle", fill=MUTED, rotate=rotate)
        if label:
            c.text((self.x0 + self.x1) / 2.0, self.y1 + (42 if rotate == 0 else 52), label,
                   size=8, anchor="middle", fill=INK)

    def panel_title(self, title, subtitle=None, width=None, size=8.5, ssize=6.4):
        """Draw a panel title with a wrapped subtitle that never overflows the panel."""
        c = self.c
        w = width if width else (self.x1 - self.x0)
        lines = []
        if subtitle:
            words = str(subtitle).split()
            line = ""
            for word in words:
                trial = (line + " " + word).strip()
                if text_width(trial, ssize) <= w or not line:
                    line = trial
                else:
                    lines.append(line)
                    line = word
            if line:
                lines.append(line)
        title_y = self.y0 - (14 + len(lines) * ssize * PT * 1.25)
        c.text(self.x0, title_y, title, size=size, weight="bold")
        for i, ln in enumerate(lines):
            c.text(self.x0, title_y + ssize * PT * 1.35 + i * ssize * PT * 1.25,
                   ln, size=ssize, fill=MUTED)


def band(axes, xs, los, his, fill, opacity=0.18):
    pts = [(axes.sx(x), axes.sy(h)) for x, h in zip(xs, his)]
    pts += [(axes.sx(x), axes.sy(l)) for x, l in reversed(list(zip(xs, los)))]
    axes.c.polygon(pts, fill=fill, opacity=opacity)


def series(axes, xs, ys, colour, sw=1.8, dash=None, dots=True, r=3.0):
    c = axes.c
    for i in range(len(xs) - 1):
        c.line(axes.sx(xs[i]), axes.sy(ys[i]), axes.sx(xs[i + 1]), axes.sy(ys[i + 1]),
               stroke=colour, sw=sw, dash=dash)
    if dots:
        for x, y in zip(xs, ys):
            c.circle(axes.sx(x), axes.sy(y), r, fill=colour, stroke="#ffffff", sw=0.8)
