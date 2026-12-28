"""Motor arızası ve yörünge izleme: denetimler.

matlab/ klasöründeki sonuçları kapalı formüllerle ve model.py içindeki ayrı
çözücüyle karşılaştırır. Bir denetim tutmazsa betik hata ile biter.

Çalıştırma: python solve.py [--tam] [--inis 24000]
  --tam   rastgele inişlerin ilk 200'ü yerine 2000'inin tamamı, kazanç taraması
  --inis  yeni rastgele girdilerle oranlar
"""

import csv
import sys
from math import sqrt, tan
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp

from model import ACI_ENB, E0, Plan, g, girdi_uret, h0, inis, olcutler, yatay_plan

KOK = Path(__file__).resolve().parent / "matlab"
TAM = "--tam" in sys.argv
n = 2000 if TAM else 200
sayac = 0


def oku(yol):
    with open(KOK / yol, encoding="utf-8-sig", newline="") as f:
        return [{a: sayi(b) for a, b in r.items()} for r in csv.DictReader(f)]


def sayi(s):
    try:
        return float(s)
    except ValueError:
        return s


def denetle(ad, bulunan, beklenen, sinir):
    global sayac
    sayac += 1
    fark = np.max(np.abs(np.asarray(bulunan, float) - np.asarray(beklenen, float)))
    assert fark <= sinir, f"{ad}: {bulunan} / {beklenen} (fark {fark:.2g}, sınır {sinir:.2g})"
    return fark


def dizi(satirlar, sutun):
    return np.array([r[sutun] for r in satirlar])


print("1. Yörünge izleme (düşey)")
for r in oku("asama1/kararlilik_1b.csv"):       # Routh koşulu ve kökler
    w, tau, k = r["w"], r["tau_s"], r["k"]
    Kp, Kd = w**2, sqrt(2) * w
    denetle("1b Ki sınırı", r["Ki_sinir"], k * Kp * (Kd - tau * Kp), 1e-9)
    denetle("1b PI kökü", r["PI_en_sag_kok"], np.roots([tau, 1, k * Kd, k * Kp, k * 0.2]).real.max(), 1e-9)
    denetle("1b P kökü", r["P_en_sag_kok"], np.roots([tau, 1, k * Kd, k * Kp]).real.max(), 1e-9)
    assert (r["PI_kararli"] == 1) == (0.2 < r["Ki_sinir"])
kosul = {"i": (0.1, 0.1, 1.0), "ii": (0.25, 0.2, 0.96), "iii": (0.25, 0.2, 1.04)}
S1 = [r for r in oku("asama1/sonuc.csv") if r["plan_surer"] == 1]
for yasa in ("G", "P", "PI"):
    q = [r for r in S1 if r["yasa"] == yasa]
    d, tau, k = np.array([kosul[r["kosul"]] for r in q]).T
    w = np.array([1.0 if yasa == "G" else r["w"] for r in q])
    R = inis(len(q), yasa, alfa=dizi(q, "alfa"), w=w, gecikme=d, tau=tau, k=k, dt=5e-4)
    # w = 0.5'te PI kararsızdır, komut sınırda titreşir; orada iki çözücü daha yavaş yakınsar
    kaba = (w == 0.5) & (yasa == "PI")
    denetle(f"1d {yasa} varış hızı", R[0][~kaba], dizi(q, "v_ms")[~kaba], 5e-3 if yasa == "G" else 5e-4)
    denetle(f"1d {yasa} süre", R[4], dizi(q, "t_s"), 5e-3)
    if kaba.any():
        denetle("1d PI, w = 0.5", R[0][kaba], dizi(q, "v_ms")[kaba], 5e-3)
for r in oku("asama1/kalici_sapma_1d.csv"):     # k(u - Kp e) = u
    denetle("1d kalıcı sapma", r["sapma_formul_m"], (Plan().a_d + g) / r["w"]**2 * (1 - 1 / r["k"]), 1e-9)

print("2. Motor arızası (düşey, kusursuz motor)")


def dus(y, v, asamalar):
    """Tepki süresi 0, G yasası. asamalar: (süre, sınır) çiftleri. Dönen: eşdeğer varış hızı."""
    for sure, A in asamalar:
        def f(t, s):
            return [-s[1], g - min(s[1]**2 / (2 * max(s[0], 1e-12)) + g, A)]
        yer, dur = (lambda t, s: s[0] - 1e-10), (lambda t, s: s[1])
        yer.terminal = dur.terminal = True
        r = solve_ivp(f, (0, sure), [y, v], method="DOP853", rtol=1e-11, atol=1e-12, max_step=0.02, events=(yer, dur))
        y, v = r.y[:, -1]
        if r.status == 1:
            break
    return v if y < 1e-6 else sqrt(2 * g * y)


for r in oku("asama2/sonuc.csv"):
    a, hf = r["alfa"], r["h_f_m"]
    vf, Ak = sqrt(2 * (a - 1) * g * hf), 2 * g * 2 / 3
    denetle("2a formül", r["v_formul_ms"], sqrt(2 * (a * g - Ak) * hf), 1e-9)
    denetle("2a benzetim", r["v_benzetim_ms"], dus(hf, vf, [(60, Ak)]), 1e-5)
a_enk = E0 / (2 * g * h0)
for r in oku("asama2/gereken_A_2b.csv"):
    denetle("2b", r["A_enaz_g"], (a_enk if r["alfa"] < 1.49 else 1.5) * r["N"] / (r["N"] - 1), 1e-9)
for r in oku("asama2/zararsiz_yukseklik_2c.csv"):
    denetle("2c", r["h_f_enb_m"], 4 / (2 * g * (r["alfa"] - 2 * (r["N"] - 1) / r["N"])), 1e-9)
for r in oku("asama2/yedek_2d.csv"):
    a, hf, A, b = r["alfa"], r["h_f_m"], 2 * g, 2 * g * 2 / 3 - g
    vf = sqrt(2 * (a - 1) * g * hf)
    d = (vf - sqrt(vf**2 - 2 * b * 3 * (A - a * g) * hf / A)) / b
    denetle("2d formül", r["d_y_formul_s"], d, 1e-9)
    denetle("2d, sınırdan 1 ms önce durur", dus(hf, vf, [(d - 1e-3, A * 2 / 3), (60, A)]), 0, 5e-3)
    assert dus(hf, vf, [(d + 1e-3, A * 2 / 3), (60, A)]) > 0.1
    sayac += 1
S2 = oku("asama2/tepki_2e.csv")                 # tepki süresi 0.2 s
_, iz = inis(1, "G", tau=0.2, dt=5e-4, kayit=1)
t_f = np.interp(-dizi(S2, "h_f_m"), -iz[:, 2, 0], iz[:, 0, 0])
denetle("2e varış hızı", inis(6, "G", tau=0.2, t_a=t_f, dt=1e-3)[0], dizi(S2, "v_tau_ms"), 2e-3)
for isaret in (-1, 1):
    v = inis(6, "G", tau=0.2, t_a=t_f, d_y=dizi(S2, "d_y_tau_2ms_s") + isaret * 5e-3, dt=1e-3)[0]
    assert np.all((v <= 2) == (isaret < 0))
    sayac += 1

print("3. Yatay sapma ve arıza")
p = Plan()
x_enb = sqrt(3) / 10 * p.t_p**2 * (p.a_d + g) * tan(ACI_ENB)
A_gerek = 3 / 2 * (p.a_d + g) / g * sqrt(1 + (10 * 50 / (sqrt(3) * p.t_p**2 * (p.a_d + g)))**2)
print(f"   En büyük yatay sapma {x_enb:.2f} m, 50 m için gereken A {A_gerek:.4f}g")
s = np.linspace(0, 1, 200001)
denetle("3a en büyük yatay ivme", np.abs(yatay_plan(s, p.t_p, 50, 0)[2]).max(), 10 / sqrt(3) * 50 / p.t_p**2, 1e-8)
q = [r for r in oku("asama3/yatay_sinir_3a.csv") if r["kural"] == 2]
R = inis(len(q), x0=dizi(q, "x0_m"), dt=1e-3)
for i, ad in enumerate(("v_ms", "x_m", "vx_ms", "th_derece", "t_s")):
    denetle(f"3a {ad}", R[i], dizi(q, ad), 5e-3)
q = [r for r in oku("asama3/sonuc.csv") if r["kural"] == 2]
R = inis(len(q), A=dizi(q, "A_g"), x0=50, t_a=dizi(q, "t_a_s"), dt=1e-3)
for i, ad in enumerate(("v_ms", "x_m", "vx_ms", "th_derece", "t_s")):
    denetle(f"3b {ad}", R[i], dizi(q, ad), 2e-3)
q = oku("asama3/gereken_A_3b.csv")
v = inis(14 * len(q), A=np.repeat(dizi(q, "A_g"), 14), x0=50, t_a=np.tile([*range(13), p.t_p], len(q)), dt=2e-3)[0]
v = v.reshape(-1, 14).max(1)
denetle("3b gereken A", v, dizi(q, "v_enb_ms"), 5e-3)
assert np.array_equal(v <= 2, dizi(q, "A_g") >= 2.299)       # tam saniyelerdeki arızalarda 2.25g yetmez, 2.30g yeter
# A_gerek, anında tepki veren motorların planı aynen izlemesi içindir (tau = 0). Tepki süresi varken en kötü an
# fren başı değildir (tau = 0.1 s'de 0.12 s), bu yüzden arıza anı sık taranır
# (README'deki eşikler ilk saniyede 0.01 s, sonra 0.1 s aralıklı taramadandır; burada daha seyrek). 2 m/s'yi aşmayan en küçük A:
anlar = np.r_[np.arange(0, 0.4, 0.02), np.arange(0.4, 12.4, 0.25), 10.5, p.t_p]
for x_0, tau, esik in ((50, 0.1, 2.303), (0, 0.1, 2.292), (50, 0.2, 2.348), (0, 0.2, 2.336)):
    v = inis(2 * len(anlar), A=np.repeat([esik - 1e-3, esik], len(anlar)), x0=x_0, tau=tau, t_a=np.tile(anlar, 2))[0]
    az, tam = v.reshape(2, -1).max(1)
    assert az > 2 >= tam, (x_0, tau, az, tam)
    print(f"   x0 = {x_0:2d} m, tau = {tau} s: bütün arıza anları için eşik {esik:.3f}g")
    sayac += 1
for r in oku("asama3/bozucu_3c.csv"):
    if r["kural"] == 2:
        R = inis(1, r["yasa"], A=2.5, gecikme=0.25, tau=0.2, k=0.96, a_r=0.3, x0=50, t_a=r["t_a_s"], dt=1e-3)[:, 0]
        denetle("3c", R, [r[a] for a in ("v_ms", "x_m", "vx_ms", "th_derece", "t_s")], 2e-3)

print(f"4. Rastgele inişler: MATLAB'ın girdileriyle ilk {n} iniş, iniş iniş")
ad = dict(gecikme="gecikme", tau="tau", tau_th="tau_th", k="k", a_r="ar", x0="x0", vx0="vx0", b_x="bx", b_y="by", t_a="t_a")


def girdi_oku(yol):
    q = oku(yol)[:n]
    return {a: dizi(q, b) for a, b in ad.items()}


def kos(G, A, ariza, yasa="PI", yedek=False, **ek):
    G = dict(G, **ek)
    if not ariza:
        G["t_a"] = np.inf
    return inis(len(G["x0"]), yasa, A=A, d_y=1.0 if yedek else np.inf, **G)


def grupla(yol, **sec):
    grup = {}
    for r in oku(yol):
        if all(r[a] == b for a, b in sec.items()) and r["inis_no"] <= n:
            grup.setdefault((r["A_g"], int(r["ariza"]), r["yasa"], int(r["yedek"])), []).append(r)
    return grup


G1 = girdi_oku("asama4/girdiler.csv")
esk, yen = grupla("asama4/inisler.csv", kural=2), grupla("asama5/inisler.csv")
print("   durum                      plan 50 m'ye göre    plan ölçülen duruma göre")


def durum_adi(d):
    return f"{'arızalı' if d[1] else 'arızasız'}, {d[2]}{', yedekli' if d[3] else ''}"


def topla(durumlar, plan50):
    """Bütün durumlar tek çağrıda: P yasası, Ki = 0 alınmış PI'dır."""
    m = len(durumlar)
    G = {a: np.tile(v, m) for a, v in G1.items()}
    A, ariza, yasa, yedek = (np.repeat([d[i] for d in durumlar], n) for i in range(4))
    G["t_a"] = np.where(ariza == 1, G["t_a"], np.inf)
    ek = dict(x_b=50, v_b=0) if plan50 else {}
    R = inis(m * n, "PI", A=A, Ki=np.where(yasa == "PI", 0.2, 0), d_y=np.where(yedek == 1, 1, np.inf), **G, **ek)
    return dict(zip(durumlar, np.split(R, m, axis=1)))


enb = np.zeros(4)
durumlar = list(esk)
sonuc = topla(durumlar, True), topla(durumlar, False)
for d in durumlar:
    yaz = ""
    for grup, cozum in zip((esk, yen), sonuc):
        q, R = grup[d], cozum[d]
        fark = [np.max(np.abs(R[i] - dizi(q, a))) for i, a in enumerate(("v_ms", "x_m", "vx_ms", "th_derece"))]
        enb = np.maximum(enb, fark)
        for f, sinir in zip(fark, (0.02, 0.02, 0.02, 0.1)):
            denetle(f"4 {d}", f, 0, sinir)
        b = olcutler(R).all(0)
        denetle(f"4 {d}, farklı karar", np.sum(b != (dizi(q, "basarili") == 1)), 0, 0)
        yaz += f"{100 * b.mean() + 1e-6:18.1f}  "
    print(f"   {d[0]:.1f}g, {durum_adi(d):28s}{yaz}")
print(f"   {len(esk) * 2 * n} iniş, farklı karar 0; en büyük fark {enb[0]:.4f} m/s, {enb[1]:.4f} m, {enb[3]:.3f} derece")

# En düşük itki sınırı modelde yok; motor başına itki en büyük değerin ne kadarına iniyor?
_, iz = inis(n, A=2.5, dt=5e-3, kayit=4, **dict(G1, t_a=np.inf))
oran = np.where(iz[:, 0] > G1["gecikme"] + 5 * G1["tau"], iz[:, 5] / G1["k"] / (2.5 * g), np.nan)
oran = np.nanmin(oran, axis=0)
print(f"   Motor başına en düşük itki (2.5g, arızasız): ortanca %{100 * np.median(oran):.0f}, en az %{100 * oran.min():.1f}; "
      f"inişlerin %{100 * np.mean(oran < 0.4):.1f}'inde %40'ın altı")
denetle("4 en düşük itki, ortanca", np.median(oran), 0.352, 0.01)

print("5. Kalan kaybın nedeni (A = 2.5g, arızasız, PI)")
kapat = {"a_r": dict(a_r=0), "gecikme": dict(gecikme=0), "k": dict(k=1), "b": dict(b_x=0, b_y=0),
         "tau": dict(tau=0.05, tau_th=0.3)}
satir = {("a_r = 0" if "a_r" in r["etken"] else r["etken"]): r for r in oku("asama5/etkenler_5d.csv")}
eslesen = {"a_r": "a_r = 0", "gecikme": "gecikme = 0", "k": "k = 1", "b": "b_x = b_y = 0", "tau": "tau = 0.05, tau_th = 0.3"}
if TAM:
    for a, e in kapat.items():
        denetle(f"5d {a}", olcutler(kos(G1, 2.5, 0, **e)).all(0).mean(), satir[eslesen[a]]["oran_hepsi"], 1e-9)
hepsi = {a: b for e in kapat.values() for a, b in e.items()}
denetle("5d hepsi kapalı", olcutler(kos(G1, 2.5, 0, **hepsi)).all(0).mean(), 1, 0)

if TAM:
    print("6. Kazanç ve ikinci girdi kümesi")
    G2 = girdi_oku("asama5/girdiler_tohum2.csv")
    for r in oku("asama5/tohum2_5e.csv"):
        R = kos(G2, 2.5, r["ariza"], w=r["w"], Ki=0.2 * (r["w"] / 1.5)**3, erken=r["Delta_s"])
        denetle("5e tohum 2", olcutler(R).all(0).mean(), r["oran_hepsi"], 1e-9)
    for r in oku("asama5/tarama_5e.csv"):
        R = kos(G1, 2.5, r["ariza"], w=r["w"], Ki=0.2 * (r["w"] / 1.5)**3, erken=r["Delta_s"])
        denetle("5e tarama", olcutler(R).all(0).mean(), r["oran_hepsi"], 1.01 / n)

if "--inis" in sys.argv:
    M = int(sys.argv[sys.argv.index("--inis") + 1])
    print(f"7. Yeni rastgele girdiler, {M} iniş (%, yarı genişlik %95)")
    for A, ariza, yedek in ((2.0, 0, 0), (2.0, 1, 0), (2.0, 1, 1), (2.5, 0, 0), (2.5, 1, 0)):
        yaz = ""
        for ek in (dict(x_b=50, v_b=0), {}):
            o = np.concatenate([olcutler(kos(girdi_uret(min(4000, M - i), 100 + i), A, ariza, "PI", yedek, **ek)).all(0)
                                for i in range(0, M, 4000)]).mean()
            ref = (esk if ek else yen)[(A, ariza, "PI", yedek)]
            m = dizi(ref, "basarili").mean()
            denetle("7 yeni girdiler", o, m, 4 * sqrt(max(m * (1 - m), 1e-3) * (1 / M + 1 / n)))
            yaz += f"   {100 * o + 1e-6:5.1f} ± {196 * sqrt(o * (1 - o) / M):.1f}"
        print(f"   {A:.1f}g {'arızalı ' if ariza else 'arızasız'}{' yedekli' if yedek else '        '}{yaz}")

print(f"\n{sayac} denetimin tamamı geçti.")
