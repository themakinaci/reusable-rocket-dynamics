"""Ortak cizim duzeni: mavi izgarali zemin, solda cizim, sagda adim adim islem.

Duzen 1600x900 birimlik bir tuval uzerine kurulur (1 birim = 1 px, sol ust
koseden olculur). PNG ciktisi 2 kat cozunurlukte, 3200x1800 px olur.
"""

from pathlib import Path

import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
from matplotlib import font_manager
from matplotlib.animation import FuncAnimation, PillowWriter

# Renkler
BG = "#1F3F95"        # muhendislik mavisi
GRID = "#3C58A3"      # izgara cizgisi
INK = "#FFFFFF"       # yazi ve ana cizgi
MUTED = "#AFC0EA"     # ikincil yazi, yardimci cizgi
FAINT = "#6F86C6"     # silik yardimci cizgi

# Tuval
W, H = 1600, 900
GRID_STEP = 50
LAYOUT_DPI = 100
OUT_DPI = 200

# Bolgeler (x0, y0, x1, y1), sol ustten
LEFT = (80, 90, 800, 810)
RIGHT = (880, 90, 1520, 810)

# Yazi boylari (px)
SIZE_TITLE = 40
SIZE_SUB = 20
SIZE_HEAD = 19
SIZE_BODY = 18
SIZE_MATH = 24
SIZE_SMALL = 15


def _pick_font(*names):
    have = {f.name for f in font_manager.fontManager.ttflist}
    for name in names:
        if name in have:
            return name
    return "DejaVu Sans"


def setup():
    """Yazi tiplerini ayarlar. Inter yoksa DejaVu Sans kullanilir."""
    body = _pick_font("Inter", "DejaVu Sans")
    plt.rcParams.update({
        "font.family": body,
        "mathtext.fontset": "cm",   # Latin Modern / Computer Modern gorunumu
        "text.color": INK,
        "savefig.facecolor": BG,
        "figure.facecolor": BG,
    })
    return {
        "body": body,
        "display": _pick_font("Inter Display", body),
    }


FONTS = setup()


def pt(px):
    """Duzen pikselini yazi boyu (pt) cinsine cevirir."""
    return px * 72 / LAYOUT_DPI


def fx(x):
    return x / W


def fy(y):
    return 1 - y / H


def canvas():
    """Izgarali bos tuval."""
    fig = plt.figure(figsize=(W / LAYOUT_DPI, H / LAYOUT_DPI), dpi=LAYOUT_DPI)
    fig.patch.set_facecolor(BG)
    bg = fig.add_axes([0, 0, 1, 1], zorder=-10)
    bg.set_xlim(0, W)
    bg.set_ylim(H, 0)
    bg.axis("off")
    for x in range(0, W + 1, GRID_STEP):
        bg.axvline(x, color=GRID, lw=0.72, zorder=0)
    for y in range(0, H + 1, GRID_STEP):
        bg.axhline(y, color=GRID, lw=0.72, zorder=0)
    signature(fig, bg)
    return fig


def gnomon(ax, x, y, side, color=INK):
    """XYZ Eksen isareti: ici bos birim kare ve onu saran uc L.
    (x, y) sol alt kose, duzen pikseli; y asagi dogru artar."""
    total = 4 * 0.0852 + 3 * 0.0241
    u, g, t = (side * v / total for v in (0.0852, 0.0241, 0.0074))
    kw = dict(color=color, lw=0, zorder=5)
    for i in range(1, 4):
        s, c = i * (u + g) + u, i * (u + g)
        ax.fill([x, x, x + s, x + s, x + c, x + c],
                [y - c, y - s, y - s, y, y, y - c], **kw)
    for rx, ry, rw, rh in ((0, 0, u, t), (0, u - t, u, t), (0, 0, t, u), (u - t, 0, t, u)):
        ax.fill([x + rx, x + rx + rw, x + rx + rw, x + rx],
                [y - ry, y - ry, y - ry - rh, y - ry - rh], **kw)


def signature(fig, bg, size=SIZE_SMALL, right=RIGHT[2], baseline=H - 38):
    """Sag alt kosede kucuk 'XYZ Eksen' imzasi. Isaret yazinin 1,5 kati,
    aralari yazinin yarisi."""
    label = bg.text(right, baseline, "XYZ Eksen", fontsize=pt(size), color=INK,
                    fontweight="medium", family=FONTS["body"], ha="right",
                    va="baseline", zorder=5)
    r = fig.canvas.get_renderer()
    width = label.get_window_extent(r).width * LAYOUT_DPI / fig.dpi
    mark = 1.5 * size
    x = right - width - size / 2 - mark
    center = baseline - 0.36 * size
    gnomon(bg, x, center + mark / 2, mark)


def panel(fig, box=LEFT):
    """Verilen bolgede seffaf, eksensiz bir cizim alani acar."""
    x0, y0, x1, y1 = box
    ax = fig.add_axes([fx(x0), fy(y1), (x1 - x0) / W, (y1 - y0) / H])
    ax.set_facecolor("none")
    for s in ax.spines.values():
        s.set_visible(False)
    ax.set_xticks([])
    ax.set_yticks([])
    return ax


def text(fig, x, y, s, size=SIZE_BODY, color=INK, weight="regular",
         family=None, ha="left", va="baseline"):
    return fig.text(fx(x), fy(y), s, fontsize=pt(size), color=color,
                    fontweight=weight, family=family or FONTS["body"],
                    ha=ha, va=va)


class Column:
    """Sag sutunda yukaridan asagi akan metin."""

    def __init__(self, fig, box=RIGHT):
        self.fig = fig
        self.x0, self.y, self.x1, self.y1 = box

    def title(self, s, sub=None):
        self.y += SIZE_TITLE
        text(self.fig, self.x0, self.y, s, SIZE_TITLE, weight="semibold",
             family=FONTS["display"])
        if sub:
            self.y += SIZE_SUB + 14
            text(self.fig, self.x0, self.y, sub, SIZE_SUB, MUTED)
        self.y += 30

    def step(self, n, head, lines=(), math=()):
        """Numarali adim: baslik, aciklama satirlari, formul satirlari."""
        self.y += 18 + SIZE_HEAD
        text(self.fig, self.x0, self.y, str(n), SIZE_HEAD, MUTED, "semibold")
        text(self.fig, self.x0 + 30, self.y, head, SIZE_HEAD, weight="semibold")
        for s in lines:
            self.y += SIZE_BODY + 9
            text(self.fig, self.x0 + 30, self.y, s, SIZE_BODY, MUTED)
        for s in math:
            self.y += SIZE_MATH + 14
            text(self.fig, self.x0 + 30, self.y, s, SIZE_MATH)

    def note(self, s, size=SIZE_SMALL):
        self.y += size + 10
        text(self.fig, self.x0, self.y, s, size, MUTED)


def check_overflow(fig, box=RIGHT):
    """Sag sutundaki yazilarin bolge disina tasip tasmadigini olcer."""
    fig.canvas.draw()
    r = fig.canvas.get_renderer()
    x0, y0, x1, y1 = box
    bad = []
    for t in fig.texts:
        bb = t.get_window_extent(r)
        left, right = bb.x0, bb.x1
        top, bottom = H - bb.y1, H - bb.y0
        if fx(left) * W >= x0 - 1 and (right > x1 + 0.5 or bottom > y1 + 0.5
                                         or top < y0 - 0.5):
            bad.append(t.get_text())
    return bad


def save_png(fig, path):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    bad = check_overflow(fig)
    if bad:
        raise SystemExit(f"Tasan yazi: {bad}")
    fig.savefig(path, dpi=OUT_DPI, facecolor=BG)
    print(f"yazildi: {path}")


def save_gif(fig, update, frames, path, fps=20, dpi=LAYOUT_DPI):
    """update(i) her karede cizimi gunceller. GIF 1600x900 px yazilir."""
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    anim = FuncAnimation(fig, update, frames=frames, blit=False)
    anim.save(path, writer=PillowWriter(fps=fps), dpi=dpi,
              savefig_kwargs={"facecolor": BG})
    print(f"yazildi: {path}")
