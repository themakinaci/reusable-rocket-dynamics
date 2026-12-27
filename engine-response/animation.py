"""İki canlandırma: motorun tepki süresi ve 200 rastgele iniş.

Bütün hareket matlab/yorunge klasöründeki benzetim çıktısından gelir. Rastgele
inişlerin yörünge dosyası büyük olduğu için depoda yoktur; hepsini_kos.m üretir.
"""
import sys, subprocess
from pathlib import Path
import numpy as np, pandas as pd
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import style as S
import matplotlib.pyplot as plt
BURASI = Path(__file__).resolve().parent
K, OUT, g = BURASI / "matlab" / "yorunge", BURASI / "output", 9.81
FPS = 20
KIR, YES, SAR = "#FFA45C", "#7CE8B5", "#FFE08A"

def oku(ad):
    d = pd.read_csv(K / ad)
    u = d.u.to_numpy().copy()
    son = np.where(d.y.to_numpy() > 0.02)[0][-1]      # son 2 cm: v^2/(2y) 0/0'a gider
    if ad.startswith("asama1_1c"): u[son:] = u[son]
    return d.t.to_numpy(), d.y.to_numpy(), d.v.to_numpy(), u / g

def kodla(fig, guncelle, n, ad, son_tut=50):
    fig.canvas.draw(); w, h = fig.canvas.get_width_height()
    mp4 = OUT / f"{ad}.mp4"
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{w}x{h}",
        "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "17", "-pix_fmt", "yuv420p", str(mp4)], stdin=subprocess.PIPE)
    for i in range(n + son_tut):
        if i < n: guncelle(i); fig.canvas.draw(); kare = np.asarray(fig.canvas.buffer_rgba())[..., :3].tobytes()
        p.stdin.write(kare)
    p.stdin.close(); p.wait()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(mp4), "-vf",
        "fps=15,scale=1000:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=96:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle",
        str(OUT / f"{ad}.gif")])
    mp4.unlink()

def eksen(ax, xl, yl):
    for k in ("left", "bottom"): ax.spines[k].set_visible(True); ax.spines[k].set_color(S.MUTED)
    ax.tick_params(colors=S.MUTED, labelsize=S.pt(16)); ax.set_xlabel(xl, color=S.MUTED, fontsize=S.pt(17)); ax.set_ylabel(yl, color=S.MUTED, fontsize=S.pt(17))

def sahne1():
    V = [("asama0_A.csv", "Anında tepki", "291.7 m'de tam itki", S.INK, "-"),
         ("asama1_1a_tau0.3.csv", "Tepki süresi 0.3 s", "291.7 m'de tam itki", KIR, "--"),
         ("asama1_1c_tau0.3.csv", "Tepki süresi 0.3 s", "erken ateşleme, geri besleme", YES, "-.")]
    D = [oku(v[0]) for v in V]; Tson = max(d[0][-1] for d in D); n = int(np.ceil(Tson * FPS)) + 1
    fig = S.canvas()
    S.text(fig, 80, 66, "Motor geç tepki verirse", 36, weight="semibold", family=S.FONTS["display"])
    S.text(fig, 80, 98, "400 m, 60 m/s, en büyük itki 2g. Hareket benzetim verisidir; gemi yükseklik eksenine ölçekli.", 17, S.MUTED)
    ax = S.panel(fig, (150, 130, 900, 770)); eksen(ax, "", "yükseklik (m)")
    olc = 450 / 640; ax.set_xlim(0, 750 * olc); ax.set_ylim(0, 450); ax.set_xticks([]); ax.set_yticks([0, 100, 200, 300, 400])
    X = [95, 265, 435]; par = []
    for x, (_, b, a, r, _) in zip(X, V):
        S.text(fig, 150 + x / olc, 800, b, 18, r, "semibold", ha="center"); S.text(fig, 150 + x / olc, 824, a, 15, S.MUTED, ha="center")
        alev, = ax.fill([0, 0, 0], [0, 0, 0], color=SAR, lw=0, zorder=4)
        gov, = ax.fill([0] * 7, [0] * 7, facecolor=r, edgecolor=r, lw=0, zorder=5)
        yaz = ax.text(x + 16, 0, "", color=r, fontsize=S.pt(19), va="center", fontweight="semibold")
        par.append((alev, gov, yaz))
    a1 = S.panel(fig, (1010, 130, 1520, 420)); eksen(a1, "", "aşağı yönlü hız (m/s)"); a1.set_xlim(0, 11); a1.set_ylim(0, 85); a1.set_yticks([0, 20, 40, 60, 80]); a1.set_xticks(range(0, 11, 2))
    a2 = S.panel(fig, (1010, 480, 1520, 770)); eksen(a2, "zaman (s)", "itki ivmesi (g)"); a2.set_xlim(0, 11); a2.set_ylim(0, 2.25); a2.set_yticks([0, 1, 2]); a2.set_xticks(range(0, 11, 2))
    C = [(a1.plot([], [], v[4], color=v[3], lw=2.6)[0], a2.plot([], [], v[4], color=v[3], lw=2.6)[0], a1.plot([], [], "o", color=v[3], ms=8)[0]) for v in V]
    zam = S.text(fig, 1520, 66, "", 26, S.INK, "semibold", ha="right")
    def gun(i):
        t = i / FPS; zam.set_text(f"t = {min(t, Tson):4.1f} s")
        for x, d, (al, gv, yz), (c1, c2, c3), v in zip(X, D, par, C, V):
            T = min(t, d[0][-1]); y, hz, u = (np.interp(T, d[0], d[k]) for k in (1, 2, 3)); y = max(y, 0); bit = t >= d[0][-1]
            w = 4.5
            gv.set_xy(np.c_[[x - w, x + w, x + w, x + 2.6, x, x - 2.6, x - w], [y, y, y + 40, y + 48, y + 52.1, y + 48, y + 40]])
            uz = 0 if bit else 26 * u; al.set_xy(np.c_[[x - 3.2, x + 3.2, x], [y, y, max(y - uz, 0)]])
            yz.set_position((x + 12, y + 26)); yz.set_text(("çarptı\n" if hz > 1 else "durdu\n") + f"{hz:.1f} m/s" if bit else f"{hz:.0f} m/s")
            k = d[0] <= T + 1e-9
            for c, q in ((c1, 2), (c2, 3)): c.set_data(d[0][k], d[q][k])
            c3.set_data([T], [hz])
    kodla(fig, gun, n, "tepki_suresi")

def sahne2():
    d = pd.read_csv(K / "asama4_alfa1.7_ilk200.csv"); oz = pd.read_csv(K / "asama4_ozet.csv"); oz = oz[np.isclose(oz.alfa, 1.7)].iloc[:200]
    ve = oz.v_esdeger_ms.to_numpy(); renk = np.where(ve <= 2, YES, np.where(ve <= 5, SAR, KIR))
    L = [(q.t.to_numpy(), q.v.to_numpy(), q.y.to_numpy()) for _, q in d.groupby("inis_no")]; Tson = max(l[0][-1] for l in L); n = int(np.ceil(Tson * FPS)) + 1
    fig = S.canvas()
    S.text(fig, 80, 66, "200 rastgele iniş", 36, weight="semibold", family=S.FONTS["display"])
    S.text(fig, 80, 98, "Fren 1.7g'ye göre planlı. Gecikme, tepki süresi, itki ve ölçüm hatası her inişte farklı (örnek dağılımlar).", 17, S.MUTED)
    ax = S.panel(fig, (160, 140, 940, 770)); eksen(ax, "aşağı yönlü hız (m/s)", "yükseklik (m)"); ax.set_xlim(0, 85); ax.set_ylim(0, 410); ax.set_xticks(range(0, 81, 20)); ax.set_yticks(range(0, 401, 100))
    from matplotlib.collections import LineCollection
    lc = LineCollection([], linewidths=.9, alpha=.55, colors=S.MUTED); ax.add_collection(lc); nok = ax.scatter(np.zeros(200), np.zeros(200), s=22, color=S.INK, zorder=5)
    ah = S.panel(fig, (1040, 140, 1520, 560)); eksen(ah, "eşdeğer varış hızı (m/s)", "iniş sayısı")
    ken = np.arange(0, 11, 1.); kutu = np.minimum(ve.astype(int), 10); en = np.bincount(kutu, minlength=11).max()
    ah.set_xlim(-.6, 10.6); ah.set_ylim(0, en * 1.1); ah.set_yticks(range(0, int(en) + 1, 20)); ah.set_xticks(range(0, 11, 2)); ah.set_xticklabels(["0–1", "2–3", "4–5", "6–7", "8–9", ">10"])
    bar = ah.bar(range(11), np.zeros(11), .82, color=[YES, YES, SAR, SAR, SAR] + [KIR] * 6)
    say = [S.text(fig, 1040, 660 + 36 * j, "", 21, r, "semibold") for j, r in enumerate((YES, SAR, KIR))]
    zam = S.text(fig, 1520, 66, "", 26, S.INK, "semibold", ha="right"); ts = np.array([l[0][-1] for l in L]); ad = ("2 m/s ve altı", "2–5 m/s", "5 m/s üstü")
    sin = [ve <= 2, (ve > 2) & (ve <= 5), ve > 5]
    def gun(i):
        t = i / FPS; zam.set_text(f"t = {min(t, Tson):4.1f} s"); b = ts <= t
        seg = []; P = np.zeros((200, 2))
        for j, l in enumerate(L):
            k = l[0] <= t; seg.append(np.c_[l[1][k], l[2][k]] if k.sum() > 1 else np.zeros((2, 2)) + [60, 400]); P[j] = seg[-1][-1]
        c = np.where(b, renk, S.MUTED); lc.set_segments(seg); lc.set_color(c); nok.set_offsets(P); nok.set_color(np.where(b, renk, S.INK))
        for r, z in zip(bar, np.bincount(kutu[b], minlength=11)): r.set_height(z)
        for s, q, a in zip(say, sin, ad): s.set_text(f"{a}: {(q & b).sum()} iniş")
    kodla(fig, gun, n, "rastgele_inisler")

if __name__ == "__main__":
    sahne1(); sahne2()
