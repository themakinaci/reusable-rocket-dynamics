"""Şekiller: output/iki_cozucu.png ve output/yuksek_re.png.

Çalıştırma: python figures.py
"""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

from solve import COZUCU, FLUENT, KOK, donemler, oku

plt.rcParams.update({
    "font.family": ["Inter", "DejaVu Sans"], "font.size": 11, "axes.titlesize": 11, "axes.labelsize": 11,
    "legend.fontsize": 10, "xtick.labelsize": 9, "ytick.labelsize": 9, "axes.spines.top": False,
    "axes.spines.right": False, "legend.frameon": False, "savefig.dpi": 200,
})
MAVI, TURUNCU, GRI = "#1F4E9E", "#C4500F", "#6B6B6B"


def son_gecis(t, y, n):
    """Son n dönemin başladığı ve bittiği yükselen sıfır geçişleri."""
    y = y - y[t > t[0] + 0.7 * (t[-1] - t[0])].mean()
    i = np.where((y[:-1] < 0) & (y[1:] >= 0))[0]
    z = t[i] - y[i] * (t[i + 1] - t[i]) / (y[i + 1] - y[i])
    return z[-n - 1], z[-1]


def iki_cozucu():
    f, c = oku(FLUENT / "re100_s3.csv"), oku(COZUCU / "re100_R100_h2.csv")
    fig, ax = plt.subplots(2, 1, sharex=True, figsize=(7.2, 4.8), layout="constrained")
    for t, cl, cd, ad, renk, st in (
            (c["t"], c["Cl"], c["Cd_basinc"] + c["Cd_surtunme"], "Bağımsız çözücü", TURUNCU, "-"),
            (f["sure_s"], f["Cl"], f["Cd"], "Fluent", MAVI, (0, (4, 3)))):
        a, b = son_gecis(t, cl, 3)
        s = np.r_[a, t[(t > a) & (t < b)], b]
        kal = dict(color=renk, ls=st, lw=3.2 if st == "-" else 1.6, alpha=0.55 if st == "-" else 1)
        ax[0].plot(s - a, np.interp(s, t, cl), label=ad, **kal)
        ax[1].plot(s - a, np.interp(s, t, cd), **kal)
    ax[0].set_ylabel("Kaldırma katsayısı, $C_l$")
    ax[1].set_ylabel("Sürükleme katsayısı, $C_d$")
    ax[1].set_xlabel("Süre, $tU/D$")
    ax[0].set_title("Re = 100: iki ayrı yöntem aynı salınımı veriyor", loc="left")
    fig.legend(*ax[0].get_legend_handles_labels(), loc="outside lower center", ncols=2)
    for x in ax:
        x.margins(x=0.02, y=0.08)
    return fig


def yuksek_re():
    U, D, rho, mu, A = 94.0, 9.0, 1.15, 1.8e-5, 52.1 * 9.0
    a = oku(FLUENT / "gemi_capi_d2.csv")
    iki = donemler(a["sure_s"], a["Cd"], a["Cl"], 10, U, D)["Cd"]
    a = oku(FLUENT / "govde_90.csv")
    uc = a["Cd"][a["sure_s"] >= 4.4].mean()
    Re = rho * U * D / mu
    v = np.linspace(90, 98, 50)                    # süzülme hızı; C_d, sabit kütlede 1/v² ile değişir
    alt, ust = (m * 9.81 / (0.5 * rho * v**2) / A for m in (126e3, 140e3))

    fig, ax = plt.subplots(figsize=(7.2, 4.6), layout="constrained")
    ax.plot([3.5e6, 1e7], [0.7, 0.7], color=GRI, lw=2.5)
    ax.annotate("Roshko 1961, deney\n(kumlanmış yüzey)", (5.9e6, 0.7), xytext=(0, 6), textcoords="offset points", ha="center")
    ax.plot([3e6, 1e7], [0.54, 0.52], "s-", color=GRI, lw=1.5, ms=7)
    ax.annotate("Jones ve ark. 1969, deney\n(pürüzsüz yüzey)", (1e7, 0.52), xytext=(10, 0), textcoords="offset points", va="center")
    ax.plot(3.6e6, 0.42, "^", color=TURUNCU, ms=9)
    ax.annotate("Viré ve ark. 2020,\n2 boyutlu hesap", (3.6e6, 0.42), xytext=(10, -2), textcoords="offset points", va="center")
    ax.plot(Re, iki, "o", color=MAVI, ms=9)
    ax.annotate(f"Bu çalışma, 2 boyutlu silindir: {iki:.3f}", (Re, iki), xytext=(-12, -9), textcoords="offset points", ha="right", va="center")
    ax.plot(Re, uc, "D", mfc="none", mec=MAVI, mew=1.6, ms=15)
    ax.annotate(f"Bu çalışma, 3 boyutlu gövde: {uc:.3f}", (Re, uc), xytext=(-12, 9), textcoords="offset points", ha="right", va="center")
    ax.fill_between(Re * v / U, alt, ust, color=MAVI, alpha=0.3, lw=0)
    ax.annotate("Süzülme hızından\nbulunan aralık", (Re, ust[0]), xytext=(0, 7), textcoords="offset points", ha="center")
    ax.set_xscale("log")
    ax.set_xlim(2.4e6, 1.05e8)
    ax.set_ylim(0, 0.85)
    ax.set_xticks([3e6, 1e7, 3e7, 1e8], ["3 milyon", "10 milyon", "30 milyon", "100 milyon"])
    ax.minorticks_off()
    ax.set_xlabel("Reynolds sayısı")
    ax.set_ylabel("Ortalama sürükleme katsayısı, $C_d$")
    ax.set_title("Gemi ölçeğinde hesap, deneylerin altında kalıyor", loc="left")
    return fig


if __name__ == "__main__":
    for ad, ciz in (("iki_cozucu", iki_cozucu), ("yuksek_re", yuksek_re)):
        fig = ciz()
        fig.savefig(KOK / "output" / f"{ad}.png")
        plt.close(fig)
