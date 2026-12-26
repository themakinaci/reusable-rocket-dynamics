"""Düşey iniş: kapalı çözüm, bağımsız sayısal çözüm ve Simulink sonucunun karşılaştırması.

Çalıştırma: python solve.py
Bir denetim tutmazsa betik hata ile biter.
"""

from math import exp, sqrt
from pathlib import Path

from scipy.integrate import solve_ivp

g, h, v0 = 9.81, 400.0, 60.0      # m/s^2, m, m/s
A = 2 * g                         # en büyük itki ivmesi
alfa = 1.7                        # Durum C'de frenin planlandığı itki, g cinsinden
c, m0 = 3210.0, 126.0             # egzoz hızı (m/s), örnek başlangıç kütlesi (t)
E0 = v0**2 + 2 * g * h

Y_SON = 1e-9                      # sayısal çözümün durduğu yükseklik (m); y = 0'da v^2/(2y) tanımsızdır


def simulink_oku():
    """simulink/sonuc.md tablosundan bitiş anı (s) ve bitiş hızı (m/s)."""
    metin = (Path(__file__).parent / "simulink" / "sonuc.md").read_text(encoding="utf-8")
    bolum = metin.split("## Beklenen ve bulunan")[1].split("\n## ")[0]
    satir = {}
    for s in bolum.splitlines():
        x = [k.strip() for k in s.strip("|").split("|")]
        if len(x) == 5 and x[0] in {"A", "B", "C"}:
            assert x[4] == "tuttu", s
            satir[x[0], x[1]] = float(x[3])
    assert abs(satir["C", "Ateşlemede itki (g)"] - geri_besleme(0.1)[1]) < 1e-5
    return {"A": (satir["A", "Duruş anı (s)"], satir["A", "Son hız (m/s)"]),
            "B": (satir["B", "Varış anı (s)"], satir["B", "Varış hızı (m/s)"]),
            "C": (satir["C", "Duruş anı (s)"], satir["C", "Son hız (m/s)"])}


def atesleme(u):
    """u sabit itkisiyle durmak için ateşleme yüksekliği ve hızı."""
    y = E0 / (2 * u)
    return y, sqrt(2 * (u - g) * y)


def gecikmeli(u, d):
    """Planlanan ateşlemeden d saniye sonraki an, yükseklik ve hız."""
    y, v = atesleme(u)
    return (v - v0) / g + d, y - v * d - g * d**2 / 2, v + g * d


def tam_itki(d):
    """Durum A (d = 0) ve B: bitiş anı ve hızı."""
    t, _, v = gecikmeli(A, d)
    _, vi = atesleme(A)
    vc = sqrt(A * d * (2 * vi + g * d))
    return t + (v - vc) / (A - g), vc


def geri_besleme(d):
    """Durum C: bitiş anı ve sabit kalan itki (g cinsinden)."""
    t, y, v = gecikmeli(alfa * g, d)
    a = v**2 / (2 * y)
    return t + v / a, a / g + 1


def yakit(t):
    """c ln(m0/mf) = v0 + g t bağıntısından yakıt (t)."""
    return m0 * (1 - exp(-(v0 + g * t) / c))


def sayisal(h_ates, d, yasa):
    """Hareketi t = 0'dan başlayarak DOP853 ile çözer: düşüş, gecikme, fren.

    Kapalı çözümden yalnız ateşleme yüksekliğini alır. y = Y_SON olunca ya da
    v sıfırlanınca durur; hangisinin önce yakalandığını yuvarlama belirler.
    """
    def olay(f):
        f.terminal, f.direction = True, -1
        return f

    def coz(itki, t, s, sure, *olaylar):
        r = solve_ivp(lambda t, s: [-s[1], g - itki(*s)], (t, t + sure), s,
                      method="DOP853", rtol=1e-11, atol=1e-12, events=olaylar)
        assert r.status == (1 if olaylar else 0), "çözüm beklenen yerde durmadı"
        return r.t[-1], r.y[:, -1]

    kapali = lambda y, v: 0.0
    t, s = coz(kapali, 0.0, [h, v0], 60, olay(lambda t, s: s[0] - h_ates))
    if d > 0:
        t, s = coz(kapali, t, s, d)
        assert s[0] > 0, "gemi motor açılmadan düzeye vardı"
    t, s = coz(yasa, t, s, 60, olay(lambda t, s: s[1]), olay(lambda t, s: s[0] - Y_SON))
    return t, s[1]


def denetle(ad, bulunan, beklenen, sinir):
    assert abs(bulunan - beklenen) < sinir, f"{ad}: {bulunan} / {beklenen}"
    print(f"  {ad:34s} {bulunan:11.6f}  {beklenen:11.6f}")


tam = {"A": tam_itki(0.0), "B": tam_itki(0.1), "C": (geri_besleme(0.1)[0], 0.0)}
say = {
    "A": sayisal(atesleme(A)[0], 0.0, lambda y, v: A),
    "B": sayisal(atesleme(A)[0], 0.1, lambda y, v: A),
    "C": sayisal(atesleme(alfa * g)[0], 0.1, lambda y, v: min(v**2 / (2 * max(y, Y_SON)) + g, A)),
}
simulink = simulink_oku()
print("Büyüklük                              bulunan    kapalı çözüm")
for k in "ABC":
    # y = Y_SON'da kalan hız en çok sqrt(2 g Y_SON) = 1.4e-4 m/s'dir
    denetle(f"{k} bitiş anı, sayısal (s)", say[k][0], tam[k][0], 1e-4)
    denetle(f"{k} bitiş hızı, sayısal (m/s)", say[k][1], tam[k][1], 2e-4)
    denetle(f"{k} bitiş anı, Simulink (s)", simulink[k][0], tam[k][0], 2e-5)
    denetle(f"{k} bitiş hızı, Simulink (m/s)", simulink[k][1], tam[k][1], 1e-4)

d_enb = (atesleme(A)[1] - atesleme(alfa * g)[1]) / g
tA = tam["A"][0]
assert abs(geri_besleme(d_enb)[1] - 2) < 1e-9 and abs(geri_besleme(d_enb)[0] - tA) < 1e-9

print(f"\nGiderilebilen en büyük gecikme: {d_enb:.4f} s")
print("gecikme (s)  itki (g)  süre (s)  A'ya göre süre (s)  A'ya göre yakıt (t)")
for d in (0, 0.1, 0.3, 0.5, 0.7, d_enb):
    t, u = geri_besleme(d)
    print(f"{d:11.3f}  {u:8.3f}  {t:8.3f}  {abs(t - tA):18.3f}  {abs(yakit(t) - yakit(tA)):19.3f}")

print("\nPlanlanan itki seçimi (gecikme yokken, A'ya göre)")
print("alfa  en büyük gecikme (s)  süre (s)  yakıt (t)")
for a in (E0 / (2 * g * h), 1.5, 1.6, 1.7, 1.8, 1.9, 2.0):
    vi = atesleme(a * g)[1]
    t = (vi - v0) / g + vi / ((a - 1) * g)
    print(f"{a:5.3f}  {(atesleme(A)[1] - vi) / g:19.3f}  {t - tA:8.3f}  {yakit(t) - yakit(tA):9.3f}")
print("\nBütün denetimler geçti.")
