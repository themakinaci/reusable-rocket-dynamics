"""Starship ust kademesinin kule kollariyla yakalanmasi: sekiller ve hizli denetimler.

python solve.py            PNG'ler + GIF
python solve.py --no-gif   yalnizca PNG'ler

Uzun hesaplar sim/ altindadir; burada onlarin ciktilari (sim/sonuc) cizilir.
M1 inisi ve kontrol.py denetimleri her calistirmada yeniden hesaplanir.
"""

import json
import runpy
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[2]), str(HERE / "sim")]
import model_m1 as M1  # noqa: E402
from common import style as st  # noqa: E402

OUT = HERE / "output"
SONUC = HERE / "sim" / "sonuc"
ATES = 3.4                       # atesleme, kayit zamani (s)
IZ = "#FFC857"                   # vurgu: olcum noktalari

YOL = {k: {a: np.array(b) for a, b in v.items()} for k, v in json.loads((SONUC / "yollar.json").read_text()).items()}
OLC = np.load(SONUC / "olcum_sonuc.npz")
TEMAS = json.loads((HERE / "sim" / "olcum_temas.json").read_text())
M3 = np.load(SONUC / "m3_sonuc.npz")


def eksen(fig, box, xlim, ylim, xt, yt, xad, yad, xf="{:g}", yf="{:g}"):
    """Mavi zeminde sade eksen: yatay kilavuzlar, silik sayilar."""
    ax = st.panel(fig, box)
    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    for y in yt:
        ax.axhline(y, color=st.FAINT, lw=0.8, ls=(0, (2, 3)), zorder=0)
        ax.annotate(yf.format(y).replace("-", "−"), (0, y), xycoords=("axes fraction", "data"), xytext=(-8, 0), textcoords="offset points", ha="right", va="center", fontsize=st.pt(17), color=st.MUTED)
    for x in xt:
        ax.annotate(xf.format(x).replace("-", "−"), (x, 0), xycoords=("data", "axes fraction"), xytext=(0, -10), textcoords="offset points", ha="center", va="top", fontsize=st.pt(17), color=st.MUTED)
    st.text(fig, (box[0] + box[2]) / 2, box[3] + 58, xad, 18, st.MUTED, ha="center")
    st.text(fig, box[0] - 60, box[1] - 22, yad, 18, st.MUTED)
    return ax


def yaz(ax, x, y, s, color=st.INK, ha="left", va="center", size=16):
    return ax.text(x, y, s, color=color, ha=ha, va=va, fontsize=st.pt(size))


def gemi(x, z, aci, olcek=1.0):
    """Kutle merkezi (x, z), eksen dikeyle aci (burun +x): 52.1 m boyunda, 9 m capinda sade govde. olcek: yalniz kalinlik."""
    a = np.linspace(0, 1, 12)
    y = np.r_[-24, 12 + 16.1 * a, 12 + 16.1 * a[::-1], -24]
    r = 4.5 * olcek
    w = np.r_[-r, -r * np.sqrt(1 - a**2), r * np.sqrt(1 - a[::-1] ** 2), r]
    s, c = np.sin(aci), np.cos(aci)
    return x + y * s + w * c, z + y * c - w * s


def alev(x, z, aci, n):
    s, c = np.sin(aci), np.cos(aci)
    L = 14 + 8 * n
    y = np.array([-24, -24, -24 - L])
    w = np.array([-2.2 * n, 2.2 * n, 0])
    return x + y * s + w * c, z + y * c - w * s


def donus_paneli(fig):
    """Sol panel: olcumle uyumlu donus (M2, C). Olcek iki yonde ayni."""
    ax = eksen(fig, (170, 120, 790, 740), (-520, 380), (-40, 860), [-300, -200, -100, 0], [0, 200, 400, 600, 800], "", "yükseklik (m)")
    ax.set_aspect("equal")
    ax.plot([22, 22], [-40, 62], color=st.MUTED, lw=5, solid_capstyle="butt")
    ax.plot([-6, 22], [14, 14], color=st.MUTED, lw=2.5)
    yaz(ax, 40, 16, "kule", st.MUTED)
    ax.text(-70, -122, "yatay uzaklık (m)", color=st.MUTED, ha="center", fontsize=st.pt(18))
    return ax


def sutun(fig, baslik, alt, adimlar, notlar=()):
    c = st.Column(fig)
    c.title(baslik, alt)
    for i, (h, l, m) in enumerate(adimlar, 1):
        c.step(i, h, l, m)
    c.y += 8
    for n in notlar:
        c.note(n)


ANA = [
    ("Soru", ["En az yakıtlı iniş hangisidir, kollara ne kadar", "yük biner?"], []),
    ("Yakıt", ["Başlangıç koşulları aynıysa yakıt yalnız iniş", "süresine bağlıdır:"], [r"$c\,\ln(m_0/m_f)=v_0+g\,t_f$"]),
    ("Ters yatma", ["Yatay hızın sıfırlanması, havasız modelde", "gövdenin dikeyi aşmasını gerektirir."], []),
    ("Fren", ["İki motorla ölçülen kuvvet/ağırlık oranı", "1.28 [1.23–1.34]."], []),
    ("Yakalama", ["Motorlar kapalıyken en büyük kol kuvveti/ağırlık", "1.23 [1.17–1.33], yaklaşık 0.3 s pencerede."], []),
]
ANA_NOT = ["Yörünge: ölçümle uyumlu model çözümü; üst bölümü ölçülmedi.", "Ölçüm: Flight 16 (Ship 43) görüntü kaydı, SpaceX, 23.12.2026."]


def ana_sekil():
    fig = st.canvas()
    ax = donus_paneli(fig)
    y = YOL["C"]
    ax.plot(y["x"], y["z"], color=st.MUTED, lw=1.4)
    f = lambda k, t: np.interp(t, y["t"], y[k])
    for t, dx in ((0, 45), (2, 45), (3.5, 45), (5, 40), (6.5, 45), (8, 50), (10, 40)):
        ax.fill(*gemi(f("x", t), f("z", t), f("aci", t)), color=st.INK, lw=0)
        yaz(ax, f("x", t) + dx, f("z", t) + 8, f"{t:g} s", st.MUTED)
    ax.fill(*gemi(0, f("z", 17.8), 0), color=st.INK, lw=0)
    yaz(ax, 40, 62, "17.8 s", st.MUTED)
    sutun(fig, "Kule kollarıyla yakalama", "Starship üst kademesi: iniş dinamiği ve kol yükü", ANA, ANA_NOT)
    st.save_png(fig, OUT / "tower-catch.png")


def donus_gif():
    fig = st.canvas()
    ax = donus_paneli(fig)
    y = YOL["C"]
    f = lambda k, t: np.interp(t, y["t"], y[k])
    iz, = ax.plot([], [], color=st.MUTED, lw=1.4)
    g = ax.fill([0, 0, 0], [0, 0, 0], color=st.INK, lw=0, zorder=3)[0]
    a = ax.fill([0, 0, 0], [0, 0, 0], color=IZ, lw=0, zorder=2)[0]
    d = yaz(ax, 170, 800, "", size=20, va="top")
    sutun(fig, "Kule kollarıyla yakalama", "Starship üst kademesi: iniş dinamiği ve kol yükü", ANA, ANA_NOT)

    def kare(i):
        t = min(i / 20 * 1.5, 17.8)
        n = 3 if t < 11 else 2
        x, z, q = f("x", t), f("z", t), f("aci", t)
        s = np.linspace(0, t, 120)
        iz.set_data(f("x", s), f("z", s))
        g.set_xy(np.c_[gemi(x, z, q)])
        a.set_xy(np.c_[alev(x, z, q, n)])
        a.set_visible(t < 17.8)
        d.set_text(f"{t:4.1f} s\n{n if t < 17.8 else 1} motor\n{z:.0f} m\n{abs(np.degrees(q)):.0f}° eğim".replace("-", "−"))
    st.save_gif(fig, kare, int(17.8 / 1.5 * 20) + 41, OUT / "tower-catch.gif", fps=20, dpi=80)


def fren_sekli():
    """M1: olculen inis, model ve en kisa inis. Donus: olcumle fark (m)."""
    t = OLC["t"]
    H = OLC["H"]
    h0, v0, a0, m0 = 77.0, 20.5, 2.76, 140e3
    r = M1.inis(a0, h0, v0, m0, a_ilk=a0, iz=True)
    tm = np.array([k[0] for k in r["iz"]])
    hm = np.array([k[1][0] for k in r["iz"]])
    d = np.interp(t[1:16] - 14.4, tm, hm) - H[1:16]
    ts = M1.en_kisa(h0, v0, m0, 2 * M1.TM)
    # serbest dusus + tam itki yolu
    dt, h, v, m, yol = 1e-3, h0, v0, m0, [(0, h0)]
    for i in range(int(ts[0] / dt)):
        F = 2 * M1.TM * (i * dt >= ts[2])
        ac = M1.G - F / m
        h -= v * dt + ac * dt * dt / 2
        v += ac * dt
        m -= F / M1.C * dt
        yol.append(((i + 1) * dt, h))
    yol = np.array(yol)
    fig = st.canvas()
    ax = eksen(fig, (170, 140, 790, 700), (-0.2, 8.2), (-4, 88), range(0, 9, 2), range(0, 81, 20), "üçüncü motor kapandıktan sonra süre (s)", "yakalama düzeyine göre yükseklik (m)")
    ax.plot(tm[hm > 0], hm[hm > 0], color=st.INK, lw=2.6)
    ax.plot(*yol.T, color=st.MUTED, lw=2, ls="--")
    k = t >= 14.4
    ax.errorbar(t[k][:16] - 14.4, H[k][:16], yerr=2 * OLC["sH"][k][:16], fmt="o", color=IZ, ms=6, lw=1.4, zorder=4)
    yaz(ax, 3.9, 38, "ölçüm (±2σ)", IZ)
    yaz(ax, 3.9, 32, "model, ölçülen yavaşlama")
    yaz(ax, 0.15, 14, "en kısa iniş\n(Teorem 4)", st.MUTED)
    sutun(fig, "Son 77 metre", "Fren ivmesi ve motor arızası", [
        ("En kısa iniş", ["Serbest düşüş, sonra tam itki: 3.2 s, 2.2 t yakıt."], []),
        ("Bedeli", ["Ateşleme 0.1 s gecikirse 60 m/s'den inen gemi", "kollara 15 m/s ile varır."], [r"$v_c=\sqrt{A\,\delta\,(2v_i+g\,\delta)}$"]),
        ("Ölçülen iniş", ["7.7 s, modelde 4.0 t yakıt. Ortalama", "yavaşlama 2.76 m/s²."], []),
        ("Motor arızası", ["En düşük itki %25 ise ölçülen frende arızalı", "inişlerin %2'si, 8 m/s² frende %50'si kollara", "3 m/s'den hızlı varır."], []),
    ], ["Model 140 t alır; başlangıç ve yavaşlama ölçümdendir.", "En düşük itki %35 dolayındaysa yavaş fren seçim değil,", "motorun alt sınırıdır. Veri ikisini ayıramaz."])
    st.save_png(fig, OUT / "landing-burn.png")
    return d, r


def egim_sekli():
    fig = st.canvas()
    ax = eksen(fig, (170, 140, 790, 700), (0, 18.6), (-36, 92), range(0, 19, 3), (-30, 0, 30, 60, 90), "ateşlemeden sonra süre (s)", "gövdenin dikeyle açısı (°)")
    for k, ls, c, lw in (("A", ":", st.MUTED, 2), ("B", "--", st.MUTED, 2), ("C", "-", st.INK, 2.8)):
        ax.plot(YOL[k]["t"], np.degrees(YOL[k]["aci"]), ls=ls, color=c, lw=lw)
    ax.plot(OLC["t"] - ATES, -OLC["egim"], "o", color=IZ, ms=6, zorder=4)
    yaz(ax, 8.6, 62, "ölçüm: eğimin büyüklüğü, −|φ|", IZ)
    yaz(ax, 8.6, 54, "C: ölçümle uyumlu")
    yaz(ax, 8.6, 46, "B: ters yatması en az (kesik)", st.MUTED)
    yaz(ax, 8.6, 38, "A: eğim koşulu yok (noktalı)", st.MUTED)
    sutun(fig, "Dikeyin aşılması", "Dönüşte yatay hızın sıfırlanması", [
        ("Yatay hız", ["İtki, dönüşün başında gemiyi burnunun", "yönüne iter."], [r"$\dot v_x=\frac{T}{m}\sin(\varphi+\delta)$"]),
        ("Teorem", ["Hava yoksa, dönüş yeterince yavaşsa ve yatay hız", "sonda sıfırsa bir an φ < 0 olur."], []),
        ("Büyüklük", ["Zorunluluk büyüklüğü belirlemez: aynı sürelerde", "5° de olur (B), 22° de (C)."], []),
        ("Bedeli", ["Dönüş, dik inişe göre yaklaşık 1.8 t yakıt ve", "315 m yükseklik ister."], []),
    ], ["Ölçümle eğimin yönü değil, yalnız büyüklüğü karşılaştırıldı.", "A uçuşu anlatmaz: 11. saniyede 29° eğik olurdu, ölçülen 7.5°."])
    st.save_png(fig, OUT / "flip.png")


def temas_sekli():
    from scipy.signal import savgol_filter
    T, Y = np.array(TEMAS["t"]), np.array(TEMAS["y"])
    fs = 60000 / 1001
    F = 1 - savgol_filter(Y, 21, 2, 2) * fs * fs / 9.81
    y0 = np.interp(22.2, T, Y)
    k = (T > 21.0) & (T < 24.2)
    z = M3["t"]
    j = z < 23.6
    fig = st.canvas()
    a = eksen(fig, (170, 120, 790, 365), (21, 24.2), (-0.9, 1.9), [], (0, 1), "", "yükseklik (m)")
    b = eksen(fig, (170, 450, 790, 740), (21, 24.2), (-0.05, 1.75), (21, 22, 23, 24), (0, 0.5, 1, 1.5), "kayıt zamanı (s)", "yukarı kuvvet / ağırlık")
    for x in (a, b):
        x.axvspan(22.2, 22.5, color=st.FAINT, alpha=0.35, lw=0)
    a.plot(T[k][::3], y0 - Y[k][::3], "o", color=IZ, ms=3.5)
    a.plot(z[j], y0 - M3["zener_y"][1][j], color=st.INK, lw=2)
    yaz(a, 22.35, 1.55, "son motor\nsöner", st.MUTED, ha="center")
    yaz(a, 22.75, 1.0, "ölçüm", IZ)
    yaz(a, 22.75, 0.55, "model")
    b.plot(T[k], F[k], color=IZ, lw=2)
    b.fill_between(z, M3["zener_N"][0], M3["zener_N"][2], color=st.INK, alpha=0.18, lw=0)
    b.plot(z, M3["zener_N"][1], color=st.INK, lw=2.4)
    yaz(b, 22.95, 1.55, "toplam kuvvet, ölçüm", IZ)
    yaz(b, 23.05, 0.62, "kol kuvveti, model\n(%95 aralık)")
    sutun(fig, "Kollara oturma", "Yükün motordan kollara geçişi", [
        ("Ölçüm", ["Gövdede 500 nokta, saniyede 60 kare."], []),
        ("Durma", ["Gemi 22.2 s'de neredeyse durur, son motor", "sönerken yeniden iner: yaklaşık 0.6 m."], []),
        ("En büyük yük", ["Motorlar kapalıyken kol kuvveti/ağırlık 1.23", "[1.17–1.33], yaklaşık 0.3 s pencerede."], []),
        ("Sönüm", ["Motor birden kapansa ve sönüm olmasaydı"], [r"$N_{\max}/mg=1+\sqrt{1+v^2/(g\,x_s)}\;\geq\;2$"]),
    ], ["Model: iki yay ve bir sönümleyici; özellikleri ters problemden", "kestirildi, sertlik iyi belirlenmiyor. Temasın 21.9 s'de", "başlaması, itkinin 21.85 s'den sonra azalmasına bağlı."])
    st.save_png(fig, OUT / "catch.png")
    i = T > 22.55
    return F[i].max(), np.interp(23.6, T, Y) - y0


if __name__ == "__main__":
    runpy.run_path(str(HERE / "sim" / "kontrol.py"), run_name="__main__")
    d, r = fren_sekli()
    print(f"M1: sure {r['t'][0]:.2f} s, varis {r['v'][0]:.2f} m/s, yakit {r['yakit'][0]:.0f} kg; olcumle fark rms {np.sqrt((d**2).mean()):.2f} m, en buyuk {abs(d).max():.2f} m")
    assert abs(d).max() < 1.5
    ana_sekil()
    egim_sekli()
    F, inis = temas_sekli()
    print(f"M3 olcumu: son motor sondukten sonra en buyuk kuvvet/agirlik {F:.2f} (0.35 s pencere), 22.2-23.6 s inis {inis:.2f} m")
    if "--no-gif" not in sys.argv:
        donus_gif()
