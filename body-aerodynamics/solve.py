"""Silindir ve gövde etrafında akış: Fluent sonuçlarının denetimi.

Fluent zaman serilerinden katsayıları yeniden hesaplar, ağ yakınsamasını bulur,
sonuçları ayrı yöntemle yazılmış çözücüyle (solver/cylinder.c) ve yayımlanmış
değerlerle karşılaştırır. Bir denetim tutmazsa betik hata ile biter.

Çalıştırma: python solve.py          # kayıtlı seriler, birkaç saniye
            python solve.py --coz    # çözücünün 12 koşusunu yineler (gcc, yaklaşık 20 dakika)
"""

import csv
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from math import asin, copysign, log, pi, sqrt
from pathlib import Path

import numpy as np

KOK = Path(__file__).resolve().parent
FLUENT, COZUCU = KOK / "fluent" / "veri", KOK / "solver" / "veri"
sayac = 0


def denetle(ad, bulunan, beklenen, sinir):
    global sayac
    sayac += 1
    assert abs(bulunan - beklenen) <= sinir, f"{ad}: {bulunan} / {beklenen}"


def oku(yol):
    return np.genfromtxt(yol, delimiter=",", names=True)


def donemler(t, cd, cl, n=10, U=1.0, D=1.0):
    """Son n tam dönemin ortalamaları; dönem, C_l'nin yükselen sıfır geçişleri arasıdır."""
    y = cl - cl[t > t[0] + 0.7 * (t[-1] - t[0])].mean()
    i = np.where((y[:-1] < 0) & (y[1:] >= 0))[0]
    z = t[i] - y[i] * (t[i + 1] - t[i]) / (y[i + 1] - y[i])
    a, b = z[-n - 1], z[-1]
    s = np.r_[a, t[(t > a) & (t < b)], b]          # kayıt anları ve iki uç
    c, l = np.interp(s, t, cd), np.interp(s, t, cl)
    ort = lambda q: np.sum((q[1:] + q[:-1]) / 2 * np.diff(s)) / (b - a)
    return dict(Cd=ort(c), Cl_gen=(l.max() - l.min()) / 2,
                Cl_rms=sqrt(ort((l - ort(l)) ** 2)), St=n * D / U / (b - a))


def gci(f1, f2, f3, n1, n2, n3):
    """Üç ağdan görünen mertebe ve GCI (%); f1 en ince ağ, güvenlik katsayısı 1.25."""
    r21, r32 = sqrt(n1 / n2), sqrt(n2 / n3)
    e21, e32 = f2 - f1, f3 - f2
    s, p = copysign(1, e32 / e21), 2.0
    for _ in range(200):
        p = abs(log(abs(e32 / e21)) + log((r21**p - s) / (r32**p - s))) / log(r21)
    return p, 125 * abs(e21 / f1) / (r21**p - 1)


# ---------------------------------------------------------------- Fluent
def fluent_re40():
    with open(FLUENT / "re40.csv", newline="") as f:
        d = [{k: (v if k == "ag" else float(v)) for k, v in r.items()} for r in csv.DictReader(f)]
    for r in d:
        denetle("Re 40 payların toplamı", r["Cd_basinc"] + r["Cd_surtunme"], r["Cd"], 2e-6)
    print("\nRe = 40, Fluent\n  hücre      C_d     basınç   sürtünme    L/D")
    for r in d:
        print(f"{r['hucre']:8.0f}  {r['Cd']:.4f}   {r['Cd_basinc']:.4f}   {r['Cd_surtunme']:.4f}   {r['L_D']:.3f}")
    # README tablosu: C_d, basınç, sürtünme, L/D
    for r, deg in zip(d, ((1.5053, .9754, .5299, 2.211), (1.5041, .9774, .5267, 2.230),
                          (1.5037, .9793, .5244, 2.239), (1.5037, .9809, .5228, 2.243))):
        for k, b in zip(("Cd", "Cd_basinc", "Cd_surtunme", "L_D"), deg):
            denetle("README değeri, Re 40", r[k], b, 0.00051 if k == "L_D" else 0.000051)
    g = {}
    for k in ("Cd_basinc", "Cd_surtunme", "L_D"):
        p, g[k] = gci(*(d[-j][k] for j in (1, 2, 3)), *(d[-j]["hucre"] for j in (1, 2, 3)))
        print(f"  GCI {k:12s} %{g[k]:.2f}  (görünen mertebe {p:.2f})")
    for k, b in (("Cd_basinc", 0.8), ("Cd_surtunme", 0.9)):
        denetle("README değeri, Re 40 GCI", g[k], b, 0.051)
    return d[-1]


def fluent_re100():
    kosular = [("re100_s1", 15360), ("re100_s2", 31008), ("re100_s3", 61440),
               ("re100_s2_dt025", 31008), ("re100_s1_siki", 15360)]
    print("\nRe = 100, Fluent\n  koşu               C_d     C_l gen.  C_l rms   St")
    z = {}
    for ad, _ in kosular:
        a = oku(FLUENT / f"{ad}.csv")
        z[ad] = d = donemler(a["sure_s"], a["Cd"], a["Cl"])
        print(f"  {ad:16s} {d['Cd']:.4f}   {d['Cl_gen']:.4f}   {d['Cl_rms']:.4f}   {d['St']:.4f}")
    for k in ("Cd", "Cl_gen", "St"):
        p, g = gci(*(z[f"re100_s{j}"][k] for j in (3, 2, 1)), 61440, 31008, 15360)
        print(f"  GCI {k:6s} %{g:.2f}  (görünen mertebe {p:.2f})")
        denetle("README değeri, Re 100 GCI", g, {"Cd": 0.3, "Cl_gen": 0.4, "St": 0.2}[k], 0.051)
    for k in ("Cd", "Cl_gen", "Cl_rms", "St"):      # adım içi yakınsama ölçütü sıkılaştırılınca
        f = 100 * (z["re100_s1_siki"][k] / z["re100_s1"][k] - 1)
        print(f"  sıkı adım içi ölçüt, {k}: %{f:+.3f}")
        denetle("sıkı ölçüt", f, 0, 0.1)
    return z


# ------------------------------------------------------- bağımsız çözücü
def yakinsa(q, n=(174, 261, 392)):
    """Yarıçap yönünde h -> 0 sınırı, R = 50 D.

    Şemanın mertebesi (2) alınarak en ince iki ağdan bulunur; üçüncü ağ mertebeyi sınar.
    """
    e32, e21 = q[0] - q[1], q[1] - q[2]
    denetle("çözücü ağla tek yönde yakınsıyor", copysign(1, e32 / e21), 1, 0)
    r32, r21, p = n[1] / n[0], n[2] / n[1], 2.0
    for _ in range(200):
        p = (log(e32 / e21) + log((r21**p - 1) / (r32**p - 1))) / log(r21)
    denetle("çözücünün görünen mertebesi", p, 2, 0.5)
    return q[2] + (q[2] - q[1]) / ((n[2] / n[1]) ** 2 - 1), p


def cozucu(klasor):
    z = {}
    with open(KOK / "solver" / "kosular.csv", newline="") as f:
        adlar = [r["ad"] for r in csv.DictReader(f)]
    for ad in adlar:
        a = oku(klasor / f"{ad}.csv")
        cd = a["Cd_basinc"] + a["Cd_surtunme"]
        if ad.startswith("re40"):
            p = oku(klasor / f"{ad}_eksen.csv")
            r, u = p["r"], p["u_eksen"]
            i = next(j for j in range(2, len(u) - 1) if u[j] < 0 <= u[j + 1])
            L = np.polyval(np.polyfit(u[i - 1:i + 3], r[i - 1:i + 3], 3), 0) - 0.5
            z[ad] = dict(Cd=cd[-1], Cdb=a["Cd_basinc"][-1], Cds=a["Cd_surtunme"][-1], L=L)
        else:
            z[ad] = donemler(a["t"], cd, a["Cl"])
    print("\nBağımsız çözücü (vortisite ve akım fonksiyonu)")
    for ad, d in z.items():
        print(f"  {ad:16s}", "  ".join(f"{k} {v:.4f}" for k, v in d.items()))
    # Yarıçap yönündeki ağ hatası R = 50 D'de bulunur ve aynı aralıklı (h) R = 100 D, 200 D
    # koşularına eklenir. Açı yönündeki çözünürlüğün etkisi ayrıca sınanır.
    s = {}
    for k in ("Cd", "Cdb", "Cds", "L"):
        sinir, p = yakinsa([z[f"re40_R50_h{j}"][k] for j in (1, 2, 3)])
        ag = sinir - z["re40_R50_h1"][k]
        print(f"  Re 40  {k:6s} görünen mertebe {p:.2f}")
        s["40", k, 100] = z["re40_R100_h1"][k] + ag
        s["40", k, 200] = z["re40_R200_h1"][k] + ag
    for k in ("Cd", "Cl_gen", "Cl_rms", "St"):
        sinir, p = yakinsa([z[f"re100_R50_h{j}"][k] for j in (1, 2, 3)])
        ag = sinir - z["re100_R50_h2"][k]
        print(f"  Re 100 {k:6s} görünen mertebe {p:.2f}")
        s["100", k, 100] = z["re100_R100_h2"][k] + ag
    print("  ağ düzeltmesinden sonra:")
    for (Re, k, R), v in s.items():
        print(f"    Re {Re:3s}  {k:6s}  dış sınır {R} D: {v:.4f}")
    # zaman adımı: aynı ağda dt yarıya inince
    f = z["re100_R50_dt2"]["St"] / z["re100_R50_h2"]["St"] - 1
    print(f"  zaman adımı yarıya inince St değişimi: %{100 * f:.4f}")
    denetle("çözücüde dt etkisi", f, 0, 2e-5)
    for a, b, k in (("re40_R100_N512", "re40_R100_h1", "Cd"), ("re100_R50_N512", "re100_R50_dt2", "Cd"),
                    ("re100_R50_N512", "re100_R50_dt2", "St")):
        f = 100 * (z[a][k] / z[b][k] - 1)
        print(f"  açı yönünde 256 yerine 512 nokta, {b.split('_')[0]} {k}: %{f:+.3f}")
        denetle("açı çözünürlüğü", f, 0, 0.07)
    return s


def yeniden_coz():
    k = Path(tempfile.mkdtemp())
    subprocess.run(["gcc", "-O3", "-march=native", "-ffast-math", "-fno-finite-math-only", "-o",
                    str(k / "cylinder"), str(KOK / "solver" / "cylinder.c"), "-lm"], check=True)
    with open(KOK / "solver" / "kosular.csv", newline="") as f:
        r = list(csv.reader(f))[1:]

    def kos(a):
        subprocess.run([str(k / "cylinder"), *a[1:], str(k / f"{a[0]}.csv"), str(k / f"{a[0]}_eksen.csv")],
                       check=True)
        print("  bitti:", a[0], flush=True)

    with ThreadPoolExecutor(2) as e:
        list(e.map(kos, r))
    return k


# ----------------------------------------------------------- gemi ölçeği
def gemi():
    U, D, rho, A = 94.0, 9.0, 1.15, 52.1 * 9.0
    print("\nD = 9 m, 94 m/s, iki boyutlu")
    z = {}
    for ad, n in (("d1", 10), ("d2", 10), ("d1_dt2", 5), ("d1_sinirli", 10), ("d1_sinirli_ayni_olcut", 10)):
        a = oku(FLUENT / f"gemi_capi_{ad}.csv")
        z[ad] = d = donemler(a["sure_s"], a["Cd"], a["Cl"], n, U, D)
        print(f"  {ad:21s} C_d {d['Cd']:.3f}   C_l gen. {d['Cl_gen']:.3f}   St {d['St']:.3f}   ({n} dönem)")
    print(f"  türbülans viskozitesi sınırının C_d'ye etkisi: %{100 * (z['d1_sinirli']['Cd'] / z['d1']['Cd'] - 1):+.0f}")
    r = sqrt(63580 / 31680)
    for k in ("Cd", "Cl_gen", "St"):
        g = 300 * abs(z["d1"][k] / z["d2"][k] - 1) / (r**2 - 1)
        print(f"  GCI {k:6s} %{g:.0f}  (iki ağ, mertebe 2 varsayıldı, güvenlik katsayısı 3)")
        denetle("README değeri, iki ağdan GCI", g, {"Cd": 8, "Cl_gen": 28, "St": 9}[k], 0.51)
    # ince ağda genlik hâlâ yerleşiyor mu: son 10 dönemin ilki ve sonuncusu
    a = oku(FLUENT / "gemi_capi_d2.csv")
    cl = a["Cl"] - a["Cl"][a["sure_s"] > a["sure_s"][0] + 0.7 * (a["sure_s"][-1] - a["sure_s"][0])].mean()
    i = np.where((cl[:-1] < 0) & (cl[1:] >= 0))[0][-11:]
    gen = [(cl[j:k + 1].max() - cl[j:k + 1].min()) / 2 for j, k in zip(i, i[1:])]
    f = 100 * (gen[-1] / gen[0] - 1)
    print(f"  ince ağda C_l genliği son 10 dönemde: {gen[0]:.3f} -> {gen[-1]:.3f} (%{f:+.0f})")
    denetle("README değeri, genlik değişimi", f, 6, 0.51)
    # yüzey basıncının integrali, zaman serisindeki C_d'nin basınç payıyla aynı büyüklükte olmalı
    y = oku(FLUENT / "gemi_capi_d2_yuzey.csv")
    th = np.radians(y["aci_derece"])
    dth = 2 * np.pi / len(th)
    cdp = np.sum(y["Cp_ort"] * np.cos(th)) * dth / 2
    cds = np.sum(np.abs(np.sin(th)) * y["Cf_ort"]) * dth / 2
    print(f"  yüzeyden: basınç {cdp:.3f} + sürtünme {cds:.3f} = {cdp + cds:.3f}")
    denetle("yüzey integrali", cdp + cds, z["d2"]["Cd"], 0.0005)
    hiz = U * sqrt(1 - y["Cp_ort"].min())
    print(f"  en küçük C_p {y['Cp_ort'].min():.2f}, orada hız {hiz:.0f} m/s (Mach {hiz / 340.3:.2f}); "
          f"y+ ortalama {y['yplus_ort'].mean():.1f}, en büyük {y['yplus_maks'].max():.1f}")
    for bul, bek, sin in ((y["Cp_ort"].min(), -2.48, 0.0051), (hiz, 175, 0.51), (hiz / 340.3, 0.52, 0.0051),
                          (y["yplus_ort"].mean(), 1.5, 0.051), (y["yplus_maks"].max(), 2.8, 0.051)):
        denetle("README değeri, yüzey", bul, bek, sin)
    i = np.where((y["aci_derece"][:-1] > 20) & (y["Cf_ort"][:-1] > 0) & (y["Cf_ort"][1:] <= 0))[0][0]
    c0, c1, a0, a1 = *y["Cf_ort"][i:i + 2], *y["aci_derece"][i:i + 2]
    ayrilma = a0 + c0 * (a1 - a0) / (c0 - c1)
    print(f"  sınır tabakanın ayrıldığı açı {ayrilma:.1f} derece")
    denetle("ayrılma açısı", ayrilma, 120.5, 0.1)

    a = oku(FLUENT / "govde_90.csv")
    m = a["sure_s"] >= 4.4
    cd = a["Cd"][m].mean()
    cy = a["Cy"][m] - a["Cy"][m].mean()
    ts = a["sure_s"][m]
    i = np.where((cy[:-1] < 0) & (cy[1:] >= 0))[0]
    g = ts[i] - cy[i] * (ts[i + 1] - ts[i]) / (cy[i + 1] - cy[i])
    print(f"Üç boyutlu gövde, yanal kuvvet: {len(g) - 1} dönem, St {(len(g) - 1) / (g[-1] - g[0]) * D / U:.2f}")
    yan = a["Cy"][m]
    print(f"  yanal kuvvet katsayısı ortalama {yan.mean():.3f}, C_d'nin %{100 * abs(yan.mean()) / cd:.0f}'i")
    denetle("README değeri, yanal kuvvet", yan.mean(), -0.136, 0.00051)
    denetle("README değeri, yanal kuvvet / C_d", 100 * abs(yan.mean()) / cd, 43, 0.51)
    denetle("yanal kuvvetin işareti değişmiyor", float(yan.max() < 0), 1, 0)
    denetle("üç boyutlu dönem sayısı", len(g) - 1, 8, 0)
    alt = 126e3 * 9.81 / (0.5 * rho * 98**2)
    ust = 140e3 * 9.81 / (0.5 * rho * 90**2)
    print(f"Üç boyutlu gövde: C_d {cd:.3f}, C_d A = {cd * A:.0f} m²")
    print(f"Süzülme hızından: C_d A = {alt:.0f}-{ust:.0f} m², C_d = {alt / A:.2f}-{ust / A:.2f}")
    # gerçek izdüşüm alanı: 13 m teğet ojiv burun, silindir, 1 m yarıçaplı kuyruk köşesi
    R, L, Lb, rk = D / 2, 52.1, 13.0, 1.0
    ro = (R**2 + Lb**2) / (2 * R)
    burun = Lb * sqrt(ro**2 - Lb**2) + ro**2 * asin(Lb / ro) - 2 * (ro - R) * Lb
    iz = burun + D * (L - Lb) - 2 * (1 - pi / 4) * rk**2
    print(f"  gerçek izdüşüm alanı {iz:.0f} m²; onunla C_d {cd * A / iz:.3f}, süzülmeden {alt / iz:.2f}-{ust / iz:.2f}")
    for bul, bek, sin in ((iz, 431, 0.51), (1 - iz / A, 0.08, 0.0051), (cd * A / iz, 0.341, 0.00051),
                          (alt / iz, 0.52, 0.0051), (ust / iz, 0.68, 0.0051), (cd * A, 147, 0.51), (alt, 224, 0.51), (ust, 295, 0.51), (alt / A, 0.48, 0.0051),
                          (ust / A, 0.63, 0.0051)):
        denetle("README değeri, üç boyutlu gövde", bul, bek, sin)
    return z, cd


def main():
    f40 = fluent_re40()
    f100 = fluent_re100()
    s = cozucu(yeniden_coz() if "--coz" in sys.argv else COZUCU)
    g, cd3 = gemi()

    print("\nKarşılaştırma (Fluent, dış sınır 100 D)")
    satir = [
        ("Re 40  C_d", f40["Cd"], [("çözücü", s["40", "Cd", 100], 0.1), ("Fornberg 1980", 1.4980, 0.5),
                                    ("Li ve ark. 2022", 1.5016, 0.5)]),
        ("Re 40  basınç", f40["Cd_basinc"], [("çözücü", s["40", "Cdb", 100], 0.5), ("Li ve ark. 2022", 0.9809, 0.5)]),
        ("Re 40  sürtünme", f40["Cd_surtunme"], [("çözücü", s["40", "Cds", 100], 1.0), ("Li ve ark. 2022", 0.5207, 0.5)]),
        ("Re 40  L/D", f40["L_D"], [("çözücü", s["40", "L", 100], 0.1), ("Fornberg 1980", 2.24, 0.5), ("Li ve ark. 2022", 2.1910, 2.5)]),
        ("Re 100 C_d", f100["re100_s3"]["Cd"], [("çözücü", s["100", "Cd", 100], 0.1), ("Qu ve ark. 2013", 1.319, 0.5),
                                                 ("Park ve ark. 1998", 1.33, 1.0)]),
        ("Re 100 C_l rms", f100["re100_s3"]["Cl_rms"], [("çözücü", s["100", "Cl_rms", 100], 1.0),
                                                         ("Qu ve ark. 2013", 0.225, 1.0), ("Park ve ark. 1998", 0.23, 2.0)]),
        ("Re 100 St", f100["re100_s3"]["St"], [("çözücü", s["100", "St", 100], 0.3), ("Qu ve ark. 2013", 0.1648, 1.0),
                                                ("Park ve ark. 1998", 0.165, 1.0)]),
        ("Re 100 St, dt/2", f100["re100_s2_dt025"]["St"], [("çözücü", s["100", "St", 100], 1.0),
                                                            ("Qu ve ark. 2013", 0.1648, 1.6)]),
    ]
    for ad, v, kars in satir:
        for k, w, sinir in kars:
            fark = 100 * (v / w - 1)
            print(f"  {ad:16s} {v:.4f}   {k:18s} {w:.4f}   fark %{fark:+.2f}")
            denetle(f"{ad} / {k}", fark, 0, sinir)
    denetle("çözücü, 200 D / Fornberg", s["40", "Cd", 200], 1.4980, 0.003)
    # README'de yazan değerler hesapla aynı mı
    yazan = [(s["40", "Cd", 100], 1.502), (s["40", "Cd", 200], 1.500), (s["40", "Cdb", 100], 0.984),
             (s["40", "Cds", 100], 0.518), (s["40", "L", 100], 2.242), (s["100", "Cd", 100], 1.321),
             (s["100", "Cl_rms", 100], 0.226), (s["100", "St", 100], 0.164), (cd3, 0.314)]
    for ad, deg in (("d1", (0.303, 0.189, 0.355)), ("d2", (0.311, 0.208, 0.366)), ("d1_dt2", (0.300, 0.177, 0.356)),
                    ("d1_sinirli", (0.452, 0.747, 0.316)),
                    ("d1_sinirli_ayni_olcut", (0.458, 0.794, 0.317))):
        yazan += list(zip((g[ad][k] for k in ("Cd", "Cl_gen", "St")), deg))
    for a, b in yazan:
        denetle("README değeri", a, b, 0.00051)
    for ad, deg in (("s1", (1.3174, .3250, .2297, .1625)), ("s2", (1.3193, .3221, .2276, .1634)),
                    ("s3", (1.3207, .3208, .2267, .1637)), ("s2_dt025", (1.3189, .3218, .2275, .1624))):
        for k, b in zip(("Cd", "Cl_gen", "Cl_rms", "St"), deg):
            denetle("README değeri", f100[f"re100_{ad}"][k], b, 0.000051)
    print(f"\n{sayac} denetimin hepsi tuttu.")


if __name__ == "__main__":
    main()
