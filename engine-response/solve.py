"""Motorun tepki süresi, azalan kütle, en düşük itki ve rastgele inişler.

MATLAB/Simulink sonuçlarını (matlab/ klasörü) kapalı çözümle, ayrı bir sayısal
çözümle ve kendi rastgele sayılarıyla koşulan inişlerle karşılaştırır.

Çalıştırma: python solve.py [--inis 24000] [--etki 24000]
Bir denetim tutmazsa betik hata ile biter.
"""

import csv
import sys
from math import exp, log, sqrt
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import brentq

KOK = Path(__file__).resolve().parent / "matlab"
g, h, v0 = 9.81, 400.0, 60.0      # m/s^2, m, m/s
A = 2 * g                         # en büyük itki ivmesi (başlangıç kütlesiyle)
c, m0 = 3210.0, 126.0             # egzoz hızı (m/s), örnek başlangıç kütlesi (t)
T_enb = A * m0
E0 = v0**2 + 2 * g * h
h_b = E0 / (2 * A)
sayac = 0


def oku(yol):
    with open(KOK / yol, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def denetle(ad, bulunan, beklenen, sinir):
    global sayac
    sayac += 1
    assert abs(bulunan - beklenen) <= sinir, f"{ad}: {bulunan} / {beklenen}"


def h_alfa(a):
    return E0 / (2 * a * g)


def coz(H, gecikme=0.0, tau=None, yasa=None, u_enaz=0.0, kutle=False):
    """Fren evresini sayısal çözer. yasa None ise tam itki.

    Dönen: bitiş anı, yükseklik, hız, yakıt. En büyük adım 0.02 s'dir: tam
    duruşta y eğrisi sıfıra teğettir, büyük adım yere değme anını atlayabilir.
    """
    vH = sqrt(E0 - 2 * g * H)
    t0 = (vH - v0) / g + gecikme
    y0, v = H - vH * gecikme - g * gecikme**2 / 2, vH + g * gecikme

    def komut(y, v):
        return A if yasa is None else min(max(v * v / (2 * max(y, 1e-9)) + g, u_enaz), A)

    def f(t, s):
        y, v, m, u = s
        if tau is not None:
            return [-v, g - u, 0.0, (komut(y, v) - u) / tau]
        if kutle:
            T = T_enb if yasa is None else min(m * komut(y, v), T_enb)
            return [-v, g - T / m, -T / c, 0.0]
        return [-v, g - komut(y, v), 0.0, 0.0]

    def son_y(t, s): return s[0] - 1e-9
    def son_v(t, s): return s[1]
    son_y.terminal = son_v.terminal = True
    son_y.direction = son_v.direction = -1
    for adim in (0.02, 0.002, 0.0005):
        r = solve_ivp(f, (t0, t0 + 60), [y0, v, m0, 0.0], method="DOP853", rtol=1e-10,
                      atol=1e-11, max_step=adim, events=(son_y, son_v))
        assert r.status == 1
        if r.y[0, -1] > -1e-7:      # yere değme anı atlanmadıysa
            break
    else:
        raise RuntimeError("yere değme anı bulunamadı")
    return r.t[-1], r.y[0, -1], r.y[1, -1], m0 - r.y[2, -1]


def telafi(tau):
    """Tepki süresi tau olan motorla, tam itkide, tam durduran ateşleme yüksekliği."""
    def yukseklik(s):
        e = 1 - exp(-s / tau)
        vH = A * (s - tau * e) - g * s
        return vH, vH * s + g * s**2 / 2 - A * (s**2 / 2 - tau * s + tau**2 * e)
    s = brentq(lambda s: yukseklik(s)[0]**2 + 2 * g * yukseklik(s)[1] - E0, 2, 30)
    vH, H = yukseklik(s)
    return H, (vH - v0) / g + s


def rastgele(alfa, N, tohum=None, girdi=None, dt=1e-3):
    """N iniş: gecikme, tepki süresi, itki ve ölçüm hatası rastgele. RK4, 20 Hz denetim.

    girdi verilirse hiçbir sayı rastgele çekilmez: gecikme, tau, itki çarpanı,
    sabit sapma ve her ölçüm anının (gürültü y, gürültü v) satırları.
    Dönen: eşdeğer varış hızı, süre.
    """
    r = np.random.default_rng(tohum)
    if girdi is None:
        gec, tau = r.uniform(0, 0.5, N), r.uniform(0.05, 0.3, N)
        k, sapma = r.normal(1, 0.02, N), r.normal(0, 0.2, N)
    else:
        gec, tau, k, sapma, gurultu_y, gurultu_v = girdi
    p = np.array([gec, tau, k, sapma, np.full(N, np.inf)])     # son satır: ateşleme anı
    s = np.array([np.full(N, h), np.full(N, v0), np.full(N, m0), np.zeros(N)])
    no, es, sure = np.arange(N), np.zeros(N), np.zeros(N)

    def adim(s, p, C, dt, acik):
        def f(s):
            _, v, m, T = s
            return np.array([-v, g - p[2] * T / m, -p[2] * T / c, acik * (C - T) / p[1]])
        k1 = f(s); k2 = f(s + dt / 2 * k1); k3 = f(s + dt / 2 * k2); k4 = f(s + dt * k3)
        return s + dt / 6 * (k1 + 2 * k2 + 2 * k3 + k4)

    ornek = round(0.05 / dt)                        # 20 Hz ölçüm: kaç adımda bir
    n = 0
    while len(no):
        t = n * dt
        if n % ornek == 0:
            if girdi is None:
                gy, gv = r.normal(0, 0.1, len(no)), r.normal(0, 0.1, len(no))
            else:
                gy, gv = gurultu_y[n // ornek, no], gurultu_v[n // ornek, no]
            yo, vo = s[0] + p[3] + gy, s[1] + gv
            C = np.clip(s[2] * (vo**2 / (2 * np.maximum(yo, 0.3)) + g), 0, T_enb)
            p[4] = np.where(np.isinf(p[4]) & (yo <= h_alfa(alfa)), t + p[0], p[4])
        dus = np.clip(p[4] - t, 0, dt)              # adımın motorsuz bölümü
        if dus.any():
            s = adim(s, p, C, dus, 0)
        kalan = dt - dus
        s2 = adim(s, p, C, kalan, 1)
        bitti = (s2[0] <= 0) | (s2[1] <= 0)
        if bitti.any():
            sb, pb, Cb, b = s[:, bitti], p[:, bitti], C[bitti], kalan[bitti]
            for i in (1, 0):                        # önce v = 0, daha erkense y = 0
                a, u = np.zeros_like(b), b.copy()
                for _ in range(40):
                    x = (a + u) / 2
                    ust = adim(sb, pb, Cb, x, 1)[i] > 0
                    a, u = np.where(ust, x, a), np.where(ust, u, x)
                b = np.where(adim(sb, pb, Cb, b, 1)[i] <= 0, u, b)
            son = adim(sb, pb, Cb, b, 1)
            yukarida = son[0] > 1e-9
            es[no[bitti]] = np.where(yukarida, np.sqrt(2 * g * np.maximum(son[0], 0)), np.maximum(son[1], 0))
            sure[no[bitti]] = t + dus[bitti] + b
            s2, p, C, no = s2[:, ~bitti], p[:, ~bitti], C[~bitti], no[~bitti]
        s = s2
        n += 1
    return es, sure


print("1. Tepki süresi")
for r in oku("asama1/sonuc.csv"):
    if r["bolum"] == "1a":
        tau, vb = float(r["tau_s"]), sqrt(2 * g * h_b)
        t, y, v, _ = coz(h_b, tau=tau)
        denetle(f"1a tau={tau}", float(r["v_son_ms"]), v, 1e-4)
        denetle(f"1a süre tau={tau}", float(r["t_son_s"]), t, 1e-5)
        if tau <= 0.3:
            denetle(f"1a kapalı tau={tau}", float(r["v_son_ms"]), sqrt(2 * A * vb * tau), 1e-5)
    if r["bolum"] == "1c":
        t, y, v, _ = coz(h_alfa(1.7), float(r["gecikme_s"]), float(r["tau_s"]), yasa=True)
        denetle(f"1c tau={r['tau_s']}", float(r["v_son_ms"]), v, 1e-3)
        denetle(f"1c süre tau={r['tau_s']}", float(r["t_son_s"]), t, 1e-3)
for r in oku("asama1/kuram_1b.csv"):
    H, t = telafi(float(r["tau_s"]))
    denetle("1b yükseklik", float(r["h_b_tau"]), H, 1e-6)
    denetle("1b süre", float(r["sure_simulink"]), t, 1e-5)
for r in oku("asama1/sinir_1d.csv"):
    a, d, tau = float(r["alfa"]), float(r["gecikme_s"]), float(r["tau_enb_s"])
    denetle(f"1d alfa={a}", coz(h_alfa(a), d, tau, yasa=True)[2], 1.0, 5e-3)
    denetle(f"1d alfa={a}, tau + 1 ms", coz(h_alfa(a), d, tau + 1e-3, yasa=True)[2], float(r["v_arti_1ms"]), 5e-3)
    denetle(f"1d alfa={a}, tau - 1 ms", coz(h_alfa(a), d, tau - 1e-3, yasa=True)[2], float(r["v_eksi_1ms"]), 5e-3)
    denetle("1d saf gecikme sınırı", float(r["saf_gecikme_siniri_s"]),
            (sqrt(2 * g * h_b) - sqrt(2 * (a - 1) * g * h_alfa(a))) / g, 1e-6)

# Aynı yükseklikten baştan tam itki komutuyla dayanılan tau, saf gecikme sınırından büyüktür
assert coz(h_alfa(1.7), 0, 0.750)[2] < 1 < coz(h_alfa(1.7), 0, 0.751)[2]
sayac += 1

print("2. Azalan kütle")
for r in oku("asama2/sonuc.csv"):
    t, y, v, yakit = coz(float(r["h_ates_m"]), float(r["gecikme_s"]), kutle=True,
                         yasa=True if r["durum"] == "2d" else None)
    denetle(r["durum"] + " süre", float(r["t_son_s"]), t, 1e-4)
    denetle(r["durum"] + " yükseklik", float(r["y_son_m"]), y, 1e-5)
    denetle(r["durum"] + " hız", float(r["v_son_ms"]), v, 2e-4)
    denetle(r["durum"] + " yakıt", float(r["yakit_kg"]), 1000 * yakit, 0.05)
    if r["durum"] == "2a":
        denetle("2a bağıntı", c * log(m0 / float(r["m_son_t"])), v0 + g * float(r["t_son_s"]), 1e-6)

print("3. En düşük itki")
for r in oku("asama3/sonuc.csv"):
    u, H = float(r["u_enaz_g"]) * g, float(r["h_ates_m"])
    y_dur = max(u / (u - g) * (H - E0 / (2 * u)), 0)
    t, y, v, _ = coz(H, yasa=True, u_enaz=u)
    denetle("3 kapalı", float(r["y_son_m"]), y_dur, 1e-6)
    denetle("3 sayısal", float(r["y_son_m"]), y, 1e-5)
    denetle("3 süre", float(r["t_son_s"]), t, 1e-4)

print("4. Rastgele inişler")
ozet, satirlar = oku("yorunge/asama4_ozet.csv"), oku("asama4/sonuc.csv")

# a) Aynı 50 iniş, gürültü dahil bütün girdiler MATLAB'dakiyle aynı: iniş iniş karşılaştırma
gurultu = np.array([[float(q["gurultu_y_m"]), float(q["gurultu_v_ms"])] for q in oku("asama4/gurultu_ilk50.csv")])
gurultu = gurultu.reshape(50, 300, 2)
enb_v = enb_t = 0
for r in satirlar:
    a = float(r["alfa"])
    sat = [q for q in ozet if abs(float(q["alfa"]) - a) < 1e-9][:50]
    girdi = [np.array([float(q[s]) for q in sat]) for s in ("gecikme_s", "tau_s", "itki_carpani", "sapma_m")]
    es, sure = rastgele(a, 50, girdi=girdi + [gurultu[:, :, 0].T, gurultu[:, :, 1].T])
    fark_v = np.max(np.abs(es - [float(q["v_esdeger_ms"]) for q in sat]))
    fark_t = np.max(np.abs(sure - [float(q["sure_s"]) for q in sat]))
    denetle(f"4 aynı inişler alfa={a}, en büyük hız farkı", fark_v, 0, 1e-6)
    denetle(f"4 aynı inişler alfa={a}, en büyük süre farkı", fark_t, 0, 1e-6)
    enb_v, enb_t = max(enb_v, fark_v), max(enb_t, fark_t)
print(f"   250 ortak iniş: en büyük fark {enb_v:.0e} m/s ve {enb_t:.0e} s")

# hepsini_kos.m bütün gürültüyü girdiler.mat dosyasına yazar (37 MB, depoda yoktur); varsa 10000 iniş
if (KOK / "asama4" / "girdiler.mat").exists():
    from scipy.io import loadmat
    G = loadmat(KOK / "asama4" / "girdiler.mat")["G"][0, 0]
    girdi = [G[s].ravel() for s in ("gecikme", "tau", "k", "sapma")] + [G["gy"], G["gv"]]
    enb = 0
    for r in satirlar:
        a = float(r["alfa"])
        ham = np.array([float(q["v_esdeger_ms"]) for q in ozet if abs(float(q["alfa"]) - a) < 1e-9])
        fark = np.max(np.abs(rastgele(a, len(ham), girdi=girdi)[0] - ham))
        denetle(f"4 bütün inişler alfa={a}", fark, 0, 1e-6)
        enb = max(enb, fark)
    print(f"   10000 ortak iniş: en büyük fark {enb:.0e} m/s")

# b) Yeni rastgele girdiler: oranların örneklem belirsizliği içinde yinelenmesi.
#    MATLAB'da beş alfa aynı 2000 girdiyi kullanır, oradaki oranlar birbirinden bağımsız değildir.
N = int(sys.argv[sys.argv.index("--inis") + 1]) if "--inis" in sys.argv else 4000
print(f"   Oranlar (%), MATLAB 2000 iniş / bu betik {N} iniş, yarı genişlik %95")
print("   alfa      2 m/s'yi aşmayan         5 m/s'yi aşmayan")
for i, r in enumerate(satirlar):
    a = float(r["alfa"])
    ham = np.array([float(q["v_esdeger_ms"]) for q in ozet if abs(float(q["alfa"]) - a) < 1e-9])
    v = rastgele(a, N, 100 + i)[0]
    yaz = ""
    for e in (1, 2, 3, 5):
        p, q = float(r[f"oran_{e}"]), np.mean(v <= e)
        denetle(f"4 MATLAB tabloları tutarlı, alfa={a}", p, np.mean(ham <= e), 1e-9)
        denetle(f"4 yeni girdi alfa={a}, {e} m/s", p, q, 4 * sqrt(p * (1 - p) * (1 / len(ham) + 1 / N)))
        if e in (2, 5):
            yaz += f"   {100 * p:6.2f} / {100 * q:5.1f} ± {196 * sqrt(q * (1 - q) / N):.1f}"
    print(f"   {a:.1f} {yaz}")

# c) alfa = 1.7'de etkiler tek tek kapatılır; girdiler ve gürültü aynı kaldığı için farklar eşlidir.
if "--etki" in sys.argv:
    N = int(sys.argv[sys.argv.index("--etki") + 1])
    adlar = {"Yükseklik sapması 0": (3, 0), "tau 2 ms": (1, 0.002), "İtki çarpanı 1": (2, 1), "Gecikme 0": (0, 0),
             "Gecikme 0.25 s (ortalama)": (0, 0.25), "tau 0.175 s (ortalama)": (1, 0.175)}
    farklar = {ad: [] for ad in adlar}
    for t in range(0, N, 2000):
        r = np.random.default_rng(1000 + t)
        n = min(2000, N - t)
        girdi = [r.uniform(0, 0.5, n), r.uniform(0.05, 0.3, n), r.normal(1, 0.02, n), r.normal(0, 0.2, n),
                 r.normal(0, 0.1, (500, n)), r.normal(0, 0.1, (500, n))]
        ilk = rastgele(1.7, n, girdi=girdi)[0]
        for ad, (i, x) in adlar.items():
            g2 = list(girdi)
            g2[i] = np.full(n, float(x))
            v = rastgele(1.7, n, girdi=g2)[0]
            farklar[ad].append([(v <= e).astype(float) - (ilk <= e) for e in (1, 2, 3, 5)])
    print(f"5. alfa = 1.7, {N} iniş: bir etki kapatılınca oranın değişimi (puan)")
    print("   " + " " * 27 + "".join(f"{e} m/s".rjust(13) for e in (1, 2, 3, 5)))
    for ad, d in farklar.items():
        d = 100 * np.concatenate(d, axis=1)
        print(f"   {ad:27s}" + "".join(f"{x:+.1f} ± {1.96 * y / sqrt(N):.1f}".rjust(13) for x, y in zip(d.mean(1), d.std(1))))

print(f"\n{sayac} denetimin tamamı geçti.")
