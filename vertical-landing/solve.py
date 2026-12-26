"""Düşey iniş: kapalı çözüm, bağımsız sayısal çözüm ve Simulink sonucunun karşılaştırması.

Çalıştırma: python solve.py
Bir denetim tutmazsa betik hata ile biter.
"""

from math import exp, sqrt

from scipy.integrate import solve_ivp

g, h, v0 = 9.81, 400.0, 60.0      # m/s^2, m, m/s
A = 2 * g                         # en büyük itki ivmesi
alfa = 1.7                        # Durum C'de frenin planlandığı itki, g cinsinden
c, m0 = 3210.0, 126.0             # egzoz hızı (m/s), örnek başlangıç kütlesi (t)
E0 = v0**2 + 2 * g * h

# simulink/sonuc.md: bitiş anı (s), bitiş hızı (m/s)
SIMULINK = {"A": (9.30828, 0.0), "B": (7.74621, 17.28593), "C": (10.64131, 0.0)}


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
    return t + (v - vc) / g, vc


def geri_besleme(d):
    """Durum C: bitiş anı ve sabit kalan itki (g cinsinden)."""
    t, y, v = gecikmeli(alfa * g, d)
    a = v**2 / (2 * y)
    return t + v / a, a / g + 1


def yakit(t):
    """c ln(m0/mf) = v0 + g t bağıntısından yakıt (t)."""
    return m0 * (1 - exp(-(v0 + g * t) / c))


def sayisal(u_plan, d, yasa):
    """Fren evresini DOP853 ile çözer; v ya da y sıfırlanınca durur."""
    t, y, v = gecikmeli(u_plan, d)
    v_bitti = lambda t, s: s[1] - 1e-4
    y_bitti = lambda t, s: s[0] - 1e-9
    v_bitti.terminal = y_bitti.terminal = True
    s = solve_ivp(lambda t, s: [-s[1], g - yasa(*s)], (t, 60), [y, v], method="DOP853",
                  rtol=1e-11, atol=1e-12, events=(v_bitti, y_bitti))
    return s.t[-1], s.y[1, -1]


def denetle(ad, bulunan, beklenen, sinir):
    assert abs(bulunan - beklenen) < sinir, f"{ad}: {bulunan} / {beklenen}"
    print(f"  {ad:34s} {bulunan:10.5f}  {beklenen:10.5f}")


tam = {"A": tam_itki(0.0), "B": tam_itki(0.1), "C": (geri_besleme(0.1)[0], 0.0)}
say = {
    "A": sayisal(A, 0.0, lambda y, v: A),
    "B": sayisal(A, 0.1, lambda y, v: A),
    "C": sayisal(alfa * g, 0.1, lambda y, v: min(v**2 / (2 * y) + g, A)),
}
print("Büyüklük                              bulunan    kapalı çözüm")
for k in "ABC":
    denetle(f"{k} bitiş anı, sayısal (s)", say[k][0], tam[k][0], 1e-4)
    denetle(f"{k} bitiş hızı, sayısal (m/s)", say[k][1], tam[k][1], 2e-4)
    denetle(f"{k} bitiş anı, Simulink (s)", SIMULINK[k][0], tam[k][0], 1e-5)
    denetle(f"{k} bitiş hızı, Simulink (m/s)", SIMULINK[k][1], tam[k][1], 1e-5)

d_enb = (atesleme(A)[1] - atesleme(alfa * g)[1]) / g
tA = tam["A"][0]
assert abs(geri_besleme(d_enb)[1] - 2) < 1e-9 and abs(geri_besleme(d_enb)[0] - tA) < 1e-9

print(f"\nGiderilebilen en büyük gecikme: {d_enb:.4f} s")
print("gecikme (s)  itki (g)  süre (s)  A'ya göre süre (s)  A'ya göre yakıt (t)")
for d in (0, 0.1, 0.3, 0.5, 0.7, d_enb):
    t, u = geri_besleme(d)
    print(f"{d:11.3f}  {u:8.3f}  {t:8.3f}  {abs(t - tA):18.3f}  {abs(yakit(t) - yakit(tA)):19.3f}")
print("\nBütün denetimler geçti.")
