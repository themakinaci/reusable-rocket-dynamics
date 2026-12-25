"""M1 calistirma: sinamalar, yavaslama taramasi, ariza ve duyarliliklar. numpy, scipy. Sure: yaklasik 40 s. python calistir_m1.py > sonuc/m1_cikti.txt"""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import model_m1 as M
import olcum as O
H = O.yuk(O.coz()[2]); t = O.t; a_, v_, h_ = O.uydur(H); h0, v0, m0 = h_ + .1*v_ + .005*a_, v_ + .1*a_, 140e3      # 3 -> 2: video 14.4 s
vc, hb, L, kay = 1.65, 1., .2, 2                        # son hiz; sabit hizli bolum hb + kay*L = 1.4 m
a0 = (v0**2 - vc**2)/(2*(h0 - hb - kay*L)); print("h0 %.1f m, v0 %.1f m/s, yavaslama %.2f m/s2" % (h0, v0, a0))
print("en kisa inis (formul): %.4f s, %.1f kg" % M.en_kisa(h0, v0, m0, 2*M.TM)[:2])
for dt in (.02, .01, .005): print("  adim adim dt %.3f: %.4f s, son yukseklik %.4f m, %.1f kg" % (dt, *M.ackapa(h0, v0, m0, 2*M.TM, dt)))
M.inis.__kwdefaults__["a_ilk"] = a0                    # 3 -> 2 anindaki itki butun taramalarda ayni
print("hedef hiz (m/s), yakalama duzeyinde ve hb'de:", ", ".join("a %.4g: %.2f, %.2f" % (a, *(np.sqrt(vc**2 + 2*a*L*np.logaddexp(0, (h - hb)/L - kay)) for h in (0, hb))) for a in (a0, 5, 8, 12)))
for a in (a0, 12):
    for dt in (.02, .01, .005, .0025):
        r, e = M.inis(a, h0, v0, m0, dt=dt), M.inis(a, h0, v0, m0, dt=dt, ariza=2.)
        print("a %.2f dt %.4f: sure %.3f s, varis %.3f m/s, yakit %.0f kg, ikinci motor %.2f s | 2 s'de ariza: varis %.3f m/s" % (a, dt, r["t"][0], r["v"][0], r["yakit"][0], r["tek"][0], e["v"][0]))
r = M.inis(a0, h0, v0, m0, iz=True); d = np.interp(t[1:16] - 14.4, [k[0] for k in r["iz"]], [k[1][0] for k in r["iz"]]) - H[1:16]; print("olcumle fark: rms %.2f m, en buyuk %.2f m" % ((d**2).mean()**.5, abs(d).max()))
g = np.random.default_rng(1); N = 2000; m = g.uniform(126e3, 150e3, N)
B = dict(em=g.normal(0, .03, N), eT=g.normal(0, .02, N), eh=g.normal(0, .5, N), ev=g.normal(0, .2, N), tau=g.uniform(.1, .3, N), sh=.2, dt=.01, theta=.25); u = g.uniform(0, 1, N)
def dene(a, th=.25, **k):
    """Arizasiz ve arizali inisler. Ariza ani, ayni inisin iki motorlu suresi icinde duzgun dagilir."""
    b = {**B, "theta": th, **{q: k.pop(q) for q in ("ev", "om", "L", "kay", "hb") if q in k}}; r = M.inis(a, h0, v0, m, tohum=5, **b); ta = u*np.where(np.isfinite(r["tek"]), r["tek"], r["t"])
    return r["v"], M.inis(a, h0, v0, m, ariza=ta, tohum=6, **b, **k)["v"]
P = lambda v, x: 100*np.mean((v > x) | np.isnan(v))          # varmayan deneme basarisiz sayilir
print("alt itki, yavaslama | sure, yakit, varis | arizasiz %50 %99, varmayan | ariza: v > 2.5, 3, 5 m/s (%), varmayan")
for th in (.25, .35):
    for a in (a0, 4, 5, 6, 7, 8, 10, 12):
        n, (r, e) = M.inis(a, h0, v0, m0, theta=th), dene(a, th); print("%.2f %5.2f | %.2f %5.0f %.2f | %.2f %.2f %d | %.1f %.1f %.1f %d" % (th, a, n["t"][0], n["yakit"][0], n["v"][0], *np.nanpercentile(r, [50, 99]), np.isnan(r).sum(), P(e, 2.5), P(e, 3), P(e, 5), np.isnan(e).sum()))
print("duyarlilik: arizada v > 3 m/s (%), alt itki %25, yavaslama", round(a0, 2), 4, 5, 6, 8)
for ad, k in (("temel", {}), ("fark etme 0.1 s", dict(gec=.1)), ("fark etme 0.6 s", dict(gec=.6)), ("yeniden planlama yok", dict(yeniden=False)), ("tek motor payi 1.0", dict(pay=1.)), ("kestirici 0.3 rad/s", dict(om=.3)), ("hiz hatasi 2 kat", dict(ev=2*B["ev"]))):
    print("  %-22s" % ad, *("%.1f" % P(dene(a, **k)[1], 3) for a in (a0, 4, 5, 6, 8)))
print("kose secimi: hatasiz sure, yakit, varis | arizada v > 3 m/s (%); yavaslama", round(a0, 2), 5, 8, 12)
for k in (dict(L=.2, kay=2, hb=1.), dict(L=.1, kay=2, hb=1.), dict(L=.3, kay=2, hb=1.), dict(L=.2, kay=2, hb=1.4), dict(L=.2, kay=2, hb=.6)):
    print(" ", k, *("%.2f %.0f %.2f | %.1f;" % (*(M.inis(a, h0, v0, m0, **k)[q][0] for q in ("t", "yakit", "v")), P(dene(a, **dict(k))[1], 3)) for a in (a0, 5, 8, 12)))
