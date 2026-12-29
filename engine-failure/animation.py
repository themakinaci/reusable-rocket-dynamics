"""İki canlandırma: motor arızasında iki gemi ve planın yenilenmesiyle 200 rastgele iniş.

Bütün hareket model.py'nin çözümüdür. Çalıştırma: python animation.py (ffmpeg gerekir)
--en: İngilizce yazılarla output/en klasörüne; başarı oranı grafiği de çizilir.
"""

import csv
import subprocess
import sys
from pathlib import Path

import numpy as np
from matplotlib.collections import LineCollection

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import style as S
from model import Plan, inis, olcutler

BURASI = Path(__file__).resolve().parent
EN = "--en" in sys.argv
OUT = BURASI / "output" / "en" if EN else BURASI / "output"
FPS = 20
KIR, YES, SAR = "#FFA45C", "#7CE8B5", "#FFE08A"


CEVIRI = {
    "Üç motordan biri 6. saniyede sönerse": "One of three engines shuts down at 6 s",
    "Hareket benzetim çözümüdür. Gemi ve yatay uzaklık yükseklik eksenine ölçekli.": "The motion is the simulation result. Ship and lateral distance are to the scale of the height axis.",
    "yükseklik (m)": "height (m)",
    "aşağı yönlü hız (m/s)": "downward speed (m/s)",
    "zaman (s)": "time (s)",
    "itki ivmesi (g)": "thrust acceleration (g)",
    "bir motor söner": "one engine fails",
    "çarptı\n": "impact\n",
    "indi\n": "landed\n",
    "Aynı 200 iniş, iki yatay plan": "Same 200 landings, two lateral plans",
    "En büyük itki 2.5g, her inişte bir motor rastgele bir anda söner. Hatalar örnek dağılımlardandır.": "Maximum thrust 2.5g; one engine fails at a random time in each. Errors are drawn from assumed distributions.",
    "Plan her inişte 50 m'ye göre": "Plan from a fixed 50 m",
    "Plan ölçülen konuma ve hıza göre": "Plan from the measured position and velocity",
    "hedefe yatay uzaklık (m)": "lateral distance to the target (m)",
    "En büyük itki": "Maximum thrust",
    "iki motorla": "with two engines",
    "Başarılı": "Successful",
    "Başarısız": "Unsuccessful",
    "motor_arizasi": "engine_failure",
    "iki_plan": "two_plans",
}


def Y(s):
    return CEVIRI[s] if EN else s


def kodla(fig, guncelle, n, ad, son_tut=50):
    fig.canvas.draw()
    w, h = fig.canvas.get_width_height()
    OUT.mkdir(parents=True, exist_ok=True)
    mp4 = OUT / f"{ad}.mp4"
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{w}x{h}",
                          "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "17", "-pix_fmt", "yuv420p", str(mp4)],
                         stdin=subprocess.PIPE)
    for i in range(n + son_tut):
        if i < n:
            guncelle(i)
            fig.canvas.draw()
            kare = np.asarray(fig.canvas.buffer_rgba())[..., :3].tobytes()
        p.stdin.write(kare)
    p.stdin.close()
    p.wait()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(mp4), "-vf",
                    "fps=15,scale=1000:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=96:stats_mode=diff[p];"
                    "[b][p]paletteuse=dither=none:diff_mode=rectangle", str(OUT / f"{ad}.gif")], check=True)
    mp4.unlink()


def eksen(ax, xl, yl):
    for k in ("left", "bottom"):
        ax.spines[k].set_visible(True)
        ax.spines[k].set_color(S.MUTED)
    ax.tick_params(colors=S.MUTED, labelsize=S.pt(16))
    ax.set_xlabel(xl, color=S.MUTED, fontsize=S.pt(17))
    ax.set_ylabel(yl, color=S.MUTED, fontsize=S.pt(17))


def ornekle(R, iz, j):
    """j. inişin izi; son satır yere değme anıdır."""
    a = iz[:, :, j]
    a = a[~np.isnan(a[:, 0])]
    v, x, vx, aci, t = R[:, j]
    return np.vstack([a[a[:, 0] < t], [t, x, 0, vx, -v, a[-1, 5], np.radians(aci)]])


def ariza(T_A=6.0):
    """x0 = 50 m, motorlardan biri 6. saniyede söner."""
    A = np.array([2.0, 2.5])
    R, iz = inis(2, A=A, x0=50, t_a=T_A, dt=1e-3, kayit=10)
    D = [ornekle(R, iz, j) for j in range(2)]
    Tson = max(d[-1, 0] for d in D)
    fig = S.canvas()
    S.text(fig, 80, 66, Y("Üç motordan biri 6. saniyede sönerse"), 36, weight="semibold", family=S.FONTS["display"])
    S.text(fig, 80, 98, Y("Hareket benzetim çözümüdür. Gemi ve yatay uzaklık yükseklik eksenine ölçekli."), 17, S.MUTED)
    renk, X0 = (KIR, YES), (60, 215)
    ax = S.panel(fig, (150, 130, 760, 770))
    eksen(ax, "", Y("yükseklik (m)"))
    ax.set_xlim(0, 610 * 450 / 640)
    ax.set_ylim(0, 450)
    ax.set_xticks([])
    ax.set_yticks(range(0, 401, 100))
    olc, par = 450 / 640, []
    for d, r, x0, a in zip(D, renk, X0, A):
        ax.plot([x0 - 16, x0 + 16], [0.8, 0.8], color=S.INK, lw=4, solid_capstyle="butt")
        S.text(fig, 150 + (x0 + 25) / olc, 806, f"{Y('En büyük itki')} {a:.1f}g".replace("2.0g", "2g"), 19, r, "semibold", ha="center")
        S.text(fig, 150 + (x0 + 25) / olc, 832, f"{Y('iki motorla')} {a * 2 / 3:.2f}g", 16, S.MUTED, ha="center")
        iz_c, = ax.plot([], [], color=r, lw=1.6, alpha=.7)
        alev = [ax.fill([0] * 3, [0] * 3, color=SAR, lw=0, zorder=4)[0] for _ in range(3)]
        gov, = ax.fill([0] * 7, [0] * 7, facecolor=r, lw=0, zorder=5)
        par.append((iz_c, alev, gov, ax.text(0, 0, "", color=r, fontsize=S.pt(19), va="center", fontweight="semibold")))
    a1 = S.panel(fig, (880, 130, 1520, 420))
    a2 = S.panel(fig, (880, 480, 1520, 770))
    eksen(a1, "", Y("aşağı yönlü hız (m/s)"))
    eksen(a2, Y("zaman (s)"), Y("itki ivmesi (g)"))
    for a, u, y in ((a1, 72, (0, 20, 40, 60)), (a2, 2.1, (0, 0.5, 1, 1.5, 2))):
        a.set_xlim(0, 14.5)
        a.set_ylim(0, u)
        a.set_yticks(y)
        a.set_xticks(range(0, 15, 2))
        a.axvline(T_A, color=S.MUTED, lw=1.2, ls=(0, (4, 4)))
    a1.text(T_A + .15, 67, Y("bir motor söner"), color=S.MUTED, fontsize=S.pt(16), va="center")
    C = [(a1.plot([], [], color=r, lw=2.6, ls=ls)[0], a2.plot([], [], color=r, lw=2.6, ls=ls)[0], a1.plot([], [], "o", color=r, ms=8)[0])
         for r, ls in zip(renk, ("--", "-"))]
    zam = S.text(fig, 1520, 66, "", 26, S.INK, "semibold", ha="right")

    def gun(i):
        t = i / FPS
        zam.set_text(f"t = {min(t, Tson):4.1f} s")
        for d, x0, (iz_c, alev, gov, yaz), (c1, c2, c3) in zip(D, X0, par, C):
            T, bit = min(t, d[-1, 0]), t >= d[-1, 0]
            x, y, vx, vy, u, th = (np.interp(T, d[:, 0], d[:, k]) for k in range(1, 7))
            k = d[:, 0] <= T + 1e-9
            iz_c.set_data(x0 + d[k, 1], d[k, 2])
            M = np.array([[np.cos(th), np.sin(th)], [-np.sin(th), np.cos(th)]])

            def don(q):
                return np.array(q, float) @ M.T + [x0 + x, max(y, 0)]
            w = 4.5
            gov.set_xy(don([[-w, 0], [w, 0], [w, 40], [2.6, 48], [0, 52.1], [-2.6, 48], [-w, 40]]))
            yanan = 3 if T < T_A else 2
            uz = 0 if bit else min(78 * u / 9.81 / yanan, max(y, 0))
            for m, al in enumerate(alev):
                c = (m - 1) * 2.8
                al.set_xy(don([[c - 1.2, 0], [c + 1.2, 0], [c, -uz if m < yanan else 0]]))
            yaz.set_position((x0 + x + 12, y + 26))
            yaz.set_text(((Y("çarptı\n") if -vy > 2 else Y("indi\n")) + f"{-vy:.1f} m/s") if bit else f"{-vy:.0f} m/s")
            c1.set_data(d[k, 0], -d[k, 4])
            c2.set_data(d[k, 0], d[k, 5] / 9.81)
            c3.set_data([T], [-vy])
    kodla(fig, gun, int(np.ceil(Tson * FPS)) + 1, Y("motor_arizasi"))


def rastgele(n=200):
    """MATLAB'ın girdi dosyasındaki ilk 200 iniş, A = 2.5g, arızalı, PI; iki planla."""
    with open(BURASI / "matlab" / "asama4" / "girdiler.csv", encoding="utf-8-sig") as f:
        q = list(csv.DictReader(f))[:n]
    ad = dict(gecikme="gecikme", tau="tau", tau_th="tau_th", k="k", a_r="ar", x0="x0", vx0="vx0", b_x="bx", b_y="by", t_a="t_a")
    G = {a: np.array([float(r[b]) for r in q]) for a, b in ad.items()}
    Q = []
    for ek in (dict(x_b=50, v_b=0), {}):
        R, iz = inis(n, A=2.5, kayit=10, **G, **ek)
        Q.append(([ornekle(R, iz, j) for j in range(n)], olcutler(R).all(0), R[4]))
    Tson = max(t.max() for _, _, t in Q)
    fig = S.canvas()
    S.text(fig, 80, 66, Y("Aynı 200 iniş, iki yatay plan"), 36, weight="semibold", family=S.FONTS["display"])
    S.text(fig, 80, 98, Y("En büyük itki 2.5g, her inişte bir motor rastgele bir anda söner. Hatalar örnek dağılımlardandır."), 17, S.MUTED)
    par = []
    for (x0, x1), baslik in (((160, 800), Y("Plan her inişte 50 m'ye göre")), ((900, 1540), Y("Plan ölçülen konuma ve hıza göre"))):
        ax = S.panel(fig, (x0, 180, x1, 730))
        eksen(ax, Y("hedefe yatay uzaklık (m)"), Y("yükseklik (m)") if x0 < 500 else "")
        ax.set_xlim(-45, 80)
        ax.set_ylim(0, 410)
        ax.set_xticks(range(-40, 81, 20))
        ax.set_yticks(range(0, 401, 100))
        ax.axvline(0, color=S.MUTED, lw=1.2, ls=(0, (4, 4)))
        S.text(fig, x0, 156, baslik, 21, S.INK, "semibold")
        lc = LineCollection([], linewidths=.9, alpha=.6, colors=S.MUTED)
        ax.add_collection(lc)
        par.append((lc, ax.scatter(np.zeros(n), np.zeros(n), s=16, color=S.INK, zorder=5),
                    S.text(fig, x0, 830, "", 21, YES, "semibold"), S.text(fig, x0 + 250, 830, "", 21, KIR, "semibold")))
    zam = S.text(fig, 1540, 66, "", 26, S.INK, "semibold", ha="right")

    def gun(i):
        t = i / FPS
        zam.set_text(f"t = {min(t, Tson):4.1f} s")
        for (L, iyi, son), (lc, nok, s1, s2) in zip(Q, par):
            b = son <= t
            c = np.where(b, np.where(iyi, YES, KIR), S.MUTED)
            seg = [d[d[:, 0] <= t + 1e-9, 1:3] for d in L]
            seg = [np.vstack([q, q]) if len(q) == 1 else q for q in seg]
            lc.set_segments(seg)
            lc.set_color(c)
            nok.set_offsets([q[-1] for q in seg])
            nok.set_color(np.where(b, c, S.INK))
            s1.set_text(f"{Y('Başarılı')}: {(b & iyi).sum()}")
            s2.set_text(f"{Y('Başarısız')}: {(b & ~iyi).sum()}")
    print("başarılı:", [int(q[1].sum()) for q in Q])
    kodla(fig, gun, int(np.ceil(Tson * FPS)) + 1, Y("iki_plan"))


def basari_en():
    """matlab/asama5/x0_hatasi_5c.png'nin İngilizcesi, aynı CSV'den."""
    with open(BURASI / "matlab" / "asama5" / "x0_hatasi_5c.csv", encoding="utf-8-sig") as f:
        q = list(csv.DictReader(f))
    fig = S.canvas()
    S.text(fig, 80, 66, "Success against the initial position error", 36, weight="semibold", family=S.FONTS["display"])
    S.text(fig, 80, 98, "Landings that meet all four criteria; 2000 inputs, PID. Dashed: plan from a fixed 50 m. Solid: plan from the measured state.", 17, S.MUTED)
    ax = S.panel(fig, (160, 150, 1180, 770))
    eksen(ax, "|x₀ − 50 m| (m)", "success (%)")
    ax.set_ylim(0, 100)
    ax.set_yticks(range(0, 101, 20))
    ax.set_xlim(-0.2, 4.2)
    ax.set_xticks(range(5), ["0–2", "2–5", "5–10", "10–15", "15 and over"])
    for y in range(20, 101, 20):
        ax.axhline(y, color=S.FAINT, lw=.9, ls=(0, (2, 3)), zorder=0)
    for sutun, ad, renk, isaret in (("d2", "2g, no failure", SAR, "o"), ("d25", "2.5g, no failure", YES, "s"), ("d25a", "2.5g, one failure", KIR, "^")):
        for ek, cizgi in (("eski", "--"), ("yeni", "-")):
            ax.plot([100 * float(r[f"{sutun}_{ek}"]) for r in q], ls=cizgi, marker=isaret, color=renk, lw=2.4, ms=9,
                    label=ad if ek == "yeni" else None)
    lej = ax.legend(loc="center left", bbox_to_anchor=(1.03, .5), frameon=False, fontsize=S.pt(19))
    for t in lej.get_texts():
        t.set_color(S.INK)
    fig.savefig(OUT / "success_vs_offset.png", facecolor=S.BG)


if __name__ == "__main__":
    ariza()
    rastgele()
    if EN:
        basari_en()
