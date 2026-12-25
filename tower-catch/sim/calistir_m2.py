"""M2 calistirma: sinamalar, ters yatma, donusun bedeli, duyarlilik. numpy, scipy. Iki cekirdekte yaklasik yarim saat.
Ciktilar: sonuc/m2_cikti.txt (tablo), m2_sonuc.json (butun yollar, 1.5 MB, depoda yok), sonuc/yollar.json (solve.py icin uc yol). Bitmis satirlar yeniden hesaplanmaz; bastan baslamak icin m2_sonuc.json silinir."""
import os
for k in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS"): os.environ[k] = "1"
import json, sys
import multiprocessing as mp
import numpy as np
YER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, YER)
import model_m2 as M, model_m1 as M1
from scipy.integrate import solve_ivp
R = np.radians; OLC = (77., -20.5, -7.5, 4., R(-7.5))          # 3 -> 2 ani, Flight 16: Z, vz, X, vx, egim (video 14.4-14.5 s, olcum.py)

def incelt(x, N, N0):
    """Kaba dugumlu cozumu ince dugumlere dogrusal tasir (ince cozumun baslangici)."""
    x = np.array(x); i = 4; o = [x[:4]]
    for _ in range(2):
        for a, b in zip(N0, N): o.append(np.interp(np.linspace(0, 1, b + 1), np.linspace(0, 1, a + 1), x[i:i + a + 1])); i += a + 1
    return np.r_[tuple(o + [x[-1:]])].tolist()

def olcekle(x, dmax):
    """Yonlendirme dugumleri dmax'a oranli tutulur; baska dmax ile baslarken ayni aciya cevrilir."""
    x = np.array(x); n = (len(x) - 5)//2; x[4 + n:-1] *= M.VARS["dmax"]/dmax; return x.tolist()

def is_(x):
    ad, p, k = x; np.seterr(all="ignore"); k = dict(k); z = k.pop("zincir", None)
    if z:                                                  # parametreyi adim adim degistir, her cozumu bir oncekinden baslat
        for v in z[1]: r = M.en_iyi({**p, z[0]: v}, **{**k, "denemeler": 0}); k["ilk"] = [r["x"]]
        r2 = M.en_iyi(p, **{**k, "denemeler": 2}); r = r2
    else: r = M.en_iyi(p, **k)
    return dict(ad=ad, p=p, tamam=r["tamam"], hata=r["hata"], tutan=r["tutan"], J=r["J"], Z0=r["Z0"], X0=r["X0"], sure=r["sure"], yakit=r["yakit"], asim=r["asim"], butce=M.yatay_butce(r), x=r["x"].tolist(), iz=r["iz"][::2].round(5).tolist(),
                umin=float(r["iz"][1:, 9].min()), umax=float(r["iz"][:, 9].max()), dmax=float(np.degrees(np.abs(r["iz"][:, 10]).max())), wmax=float(np.degrees(np.abs(r["iz"][:, 6]).max())))

def satir(r):
    return "  %-24s %s %s | Z0 %4.0f m, X0 %5.0f m | %4.1f + %3.1f s | yakit %5.2f t | ters yatma %4.1f | kisiklik %.2f-%.2f | yonl. %4.1f, donme %4.1f/s | itki %4.0f %4.0f hava %4.0f" % (r["ad"], "tamam" if r["tamam"] else "YOK  ", r["tutan"], r["Z0"], r["X0"], *r["sure"], r["yakit"]/1e3, r["asim"], r["umin"], r["umax"], r["dmax"], r["wmax"], *r["butce"])

def sinamalar(yaz):
    p = dict(M.VARS); m0 = p["m0"]; b = lambda *a: np.array(a, float)[:, None]; U = lambda n, u=0.: np.full((n, 1), u); q = {**p, "hava": 0.}
    s, _ = M.benzet(b(0, 500, 0, -94, R(90), 0, m0, 0), [(10, 3, U(11), U(11))], p); yaz("suzulme: 10 s sonra hiz %.6f m/s (94), acisal hiz %.1e" % (s[3, 0], s[5, 0]))
    s, _ = M.benzet(b(0, 500, 3, -60, 0, 0, m0, 1.2*M.TM), [(6, 3, U(7, .4), U(7))], q); T = 1.2*M.TM; m = m0 - T*6/M.C
    v = -60 - M.G*6 + M.C*np.log(m0/m); y = 500 - 60*6 - M.G*18 + M.C*(6 - (m/(T/M.C))*np.log(m0/m)); yaz("dik, havasiz, sabit itki: hiz farki %.1e m/s, yukseklik farki %.1e m (roket denklemi)" % (s[3, 0] - v, s[1, 0] - y))
    s, _ = M.benzet(b(0, 500, 0, -60, R(40), 0, m0, 0), [(4, 3, U(5), U(5))], q); yaz("itkisiz, havasiz: birim enerji farki %.1e J/kg" % (.5*s[3, 0]**2 + M.G*s[1, 0] - 1800 - M.G*500))
    d = R(5); s, _ = M.benzet(b(0, 500, 0, -60, 0, 0, m0, T), [(2, 3, U(3, .4), U(3, d))], q); r = p["lk"]**2/p["Im"] - 1; w = -M.C*p["lk"]*np.sin(d)/p["Im"]*(1 - (1 - T*2/M.C/m0)**r)/r; yaz("sabit yonlendirme, havasiz, egzoz sonumuyle: acisal hizin formulden farki %.1e rad/s" % (s[5, 0] - w))
    s, _ = M.benzet(b(0, 0, 0, 0, 0, 0, m0, 0), [(.5, 3, U(3, .5), U(3))], p); yaz("basamak itki yaniti: 0.5 s'de itki farki %.1e (tam itkiye oranla)" % (s[7, 0]/(1.5*M.TM) - (1 - np.exp(-.5/p["tau"]))))
    cn = 2*m0*M.G/(M.RHO*p["vt"]**2)/M.BOY; tork = lambda *a, **k: M.turev(b(*a), 0., 0., 3, {**p, **k})[5, 0]*p["Im"]*m0
    x = tork(0, 0, 0, 0, .3, .4, m0, 0); y = -.5*M.RHO*cn*.4**2*2*(M.BOY/2)**4/4; yaz("yalniz donme (0.4 rad/s): sonum momenti / formul %.5f" % (x/y))
    x = tork(0, 0, 0, -94, R(90), 0, m0, 0, kay=2.); yaz("hava merkezi 2 m kayik, suzulme: burnu kaldiran moment / (agirlik x 2 m) %.6f" % (-x/(m0*M.G*2)))
    g = np.random.default_rng(0); e = 0                    # egik durumlar: hava kuvveti vektorle yeniden kurulur, isareti isten denetlenir
    for _ in range(200):
        vx, vz, a, w, kay = g.uniform(-60, 60), g.uniform(-94, 20), g.uniform(-1.2, 1.7), g.uniform(-.7, .7), g.uniform(-2, 2); D = M.turev(b(0, 0, vx, vz, a, w, m0, 0), 0., 0., 3, {**p, "kay": kay})[:, 0]
        ek = np.array([np.sin(a), np.cos(a)]); di = np.array([np.cos(a), -np.sin(a)]); V = np.array([vx, vz]); k = np.linspace(-M.BOY/2, M.BOY/2, 4001) + kay; q = di@V + w*k; f = -.5*M.RHO*cn*np.abs(q)*q; top = lambda y: ((y[1:] + y[:-1])/2*np.diff(k)).sum()
        F = di*top(f) - ek*.5*M.RHO*M.CDA*abs(ek@V)*(ek@V); e = max(e, np.abs(D[2:4]*m0 + [0, m0*M.G] - F).max()/(m0*M.G), abs(D[5]*p["Im"]*m0 - top(f*k))/(m0*M.G*M.BOY)); assert F@V + top(f*k)*w <= 0
    yaz("200 rastgele egik durum: hava kuvveti ve momenti vektor hesabindan en cok %.1e farkli; hava her durumda enerji aliyor" % e)
    r = M1.inis(2.76, 77., 20.5, m0, iz=True, dt=.002); tt = np.array([0] + [k[0] for k in r["iz"]]); TT = np.array([m0*(M.G + 2.76)] + [k[3][0] for k in r["iz"]]); hh = np.array([77.] + [k[1][0] for k in r["iz"]]); n = len(tt) - 2
    kom = (TT[1:] - TT[:-1]*np.exp(-.002/p["tau"]))/(1 - np.exp(-.002/p["tau"]))/(2*M.TM)      # M1'in itkisini veren kisiklik komutu; benzet'ten motor gecikmesiyle gecer
    x = b(0, 77, 0, -20.5, 0, 0, m0, TT[0]); e = 0
    for i in range(n): x, _ = M.benzet(x, [(.002, 2, U(2, kom[i]), U(2))], p, 1); e = max(e, abs(x[1, 0] - hh[i + 1]))
    yaz("aci sifir, M1'in kisiklik komutu benzet'ten gecirilince: M1'den en buyuk yukseklik farki %.1e m (%.1f s boyunca)" % (e, tt[n]))

def yakinsama(r0, yaz):
    q = np.array(r0["x"]); r = M.coz({}, ara=OLC, x0=q, tekrar=1); p = r["p"]; kos = r["kos"]; U, D = q[4:24], q[24:44]*R(p["dmax"])
    for n in (3, 6, 10, 20, 40): s, _ = kos(q, n); yaz("  ayni kumanda, dugum araliginda %2d adim: X %.4f, Z %.4f, vz %.4f, aci %.5f derece" % (n, s[0, 0], s[1, 0], s[3, 0], np.degrees(s[4, 0])))
    s = kos(q, 6)[1][0][1][:, 0]
    for (a, b_, n, i) in ((0, 11, 3, slice(0, 13)), (11, 17.8, 2, slice(13, 20))):
        k = np.linspace(a, b_, len(U[i]))
        for t0, t1 in zip(k, k[1:]): s = solve_ivp(lambda t, y: M.turev(y[:, None], np.interp(t, k, U[i]), np.interp(t, k, D[i]), n, p)[:, 0], (t0, t1), s, method="DOP853", rtol=1e-10, atol=1e-9).y[:, -1]
    yaz("  bagimsiz cozucu (DOP853): X %.4f, Z %.4f, vz %.4f, aci %.5f derece" % (s[0], s[1], s[3], np.degrees(s[4])))

def salinim(S, yaz):
    """(18): P noktasinin (kutle merkezinin Im/lk m ustunde) yatay hiz degisimi = sin a*((T/m) cos d - (Im/lk) w^2) integrali + egzozun donme payi + hava payi."""
    for ad in ("B hava 0.00", "B ters yatma en az", "C olcumle uyumlu"):
        p = {**M.VARS, **S[ad]["p"]}; x = np.array(S[ad]["x"]); kos = M.coz(p, x0=x, tekrar=1, **({"ara": OLC} if ad[0] == "C" else {"amac": "asim"}))["kos"]; s, K = kos(x, 40); z = np.array([np.r_[k[0], k[1][:, 0], k[2], k[3]] for k in K])
        a, w, m, T, d = z[:, 5], z[:, 6], z[:, 7], z[:, 8], z[:, 10]; L = p["Im"]/p["lk"]; top = lambda f: ((f[1:] + f[:-1])/2*np.diff(z[:, 0])).sum(); I = top(np.sin(a)*(T/m*np.cos(d) - L*w*w)); J = top(T/p["C"]/m*L*w*np.cos(a)); v = z[-1, 3] + L*w[-1]*np.cos(a[-1]) - z[0, 3]
        i = T > .02*p["TM"]; yaz("  %-22s hiz degisimi %.3f m/s; (18) %.3f, egzoz payi %.3f, hava payi %.2f; en buyuk donme/sinir orani %.2f" % (ad, v, I, J, v - I - J, (np.abs(w[i])/np.sqrt(T[i]/m[i]*np.cos(d[i])/L)).max()))

def liste():
    """A, B: 3 -> 2 aninda yalniz Z ve vz kosulu. C, D: X, vx ve egim de. F, G: sureler ve ara kosul yok, uc motor."""
    ol, asim, yak = dict(ara=OLC), dict(amac="asim"), dict(amac="yakit", sureler=None, ara=None); dik = {**yak, "ilk": [[.25, 0, .22, 1] + [1.]*13 + [.42]*2 + [0.]*15 + [0.]], "denemeler": 0}
    A = [("A yalniz Z, vz", {}, {}), ("B ters yatma en az", {}, {**asim, "denemeler": 6}), ("C olcumle uyumlu", {}, {**ol, "denemeler": 8}), ("D olcum, ters yatma az", {}, {**ol, **asim}), ("F yakit en az, yatay", {}, yak), ("G yakit en az, dik", dict(a0=0.), dik)]
    L = [("B hava %.2f" % h, dict(hava=h), asim) for h in (.5, .25, 0.)] + [("C jet yok", dict(jet=0.), ol), ("B jet yok", dict(jet=0.), asim)]
    L += [("%s yatay hiz %+d" % (h, v), dict(vx0=float(v)), k) for h, k in (("B", asim), ("C", ol), ("F", yak)) for v in (-30, -20, -10, 10, 20)] + [("C ruzgar %+d" % v, dict(ruz=float(v)), ol) for v in (-10, 10)]
    deg = [("kutle 126", dict(m0=126e3)), ("kutle 150", dict(m0=150e3)), ("suzulme 88", dict(vt=88.)), ("suzulme 100", dict(vt=100.)), ("k. merkezi 21", dict(lk=21.)), ("k. merkezi 27", dict(lk=27.)), ("I/m 180", dict(Im=180.)), ("I/m 260", dict(Im=260.)), ("yonl. siniri 10", dict(dmax=10.)),
           ("yonl. hizi 10", dict(dhiz=10.)), ("alt itki 0.30", dict(teta=.30)), ("alt itki 0.35", dict(teta=.35)), ("alt itki 0.40", dict(teta=.40)), ("itki 280 tf", dict(TM=280e3*M.G)), ("c 3430", dict(C=3430.)), ("gecikme 0.1", dict(tau=.1)), ("gecikme 0.4", dict(tau=.4)),
           ("hava merkezi -2", dict(kay=-2.)), ("hava merkezi -1", dict(kay=-1.)), ("hava merkezi +1", dict(kay=1.)), ("hava merkezi +2", dict(kay=2.)), ("baslangic acisi 75", dict(a0=75.)), ("baslangic acisi 90", dict(a0=90.))]
    for h, k in (("C", ol), ("B", asim), ("F", yak)): L += [(h + " " + a, q, {**k, **({"zincir": ("kay", np.linspace(0, q["kay"], 5)[1:-1].tolist())} if "kay" in q else {})}) for a, q in deg]
    L += [("G " + a, {**q, "a0": 0.}, dik) for a, q in deg if a.split()[0] in ("kutle", "suzulme", "alt", "itki", "c", "gecikme")]
    L += [("%s dugum %d+%d" % (h, *N), {}, {**k, "N": N, "nadim": n}) for h, k in (("C", ol), ("B", asim), ("F", yak)) for N, n in (((18, 9), 4), ((24, 12), 3))]
    L += [("%s sure %.1f+%.1f" % (h, *t), {}, {**k, "sureler": t}) for h, k in (("C", ol), ("B", asim)) for t in ((10., 7.), (10.7, 6.8), (11.3, 6.8), (11., 6.5), (11., 7.1))]
    ara = lambda *a: dict(ara=(*a[:4], R(a[4]))); L += [("C egim %d" % -e, {}, ara(77., -20.5, -7.5, 4., e)) for e in (-1, -4, -11)] + [("C X -11, vx 6", {}, ara(77., -20.5, -11., 6., -7.5)), ("C X -4, vx 2", {}, ara(77., -20.5, -4., 2., -7.5)), ("C Z 71.5, vz 18.6", {}, ara(71.5, -18.6, -7.5, 4., -7.5)), ("C Z 86.7, vz 23.6", {}, ara(86.7, -23.6, -7.5, 4., -7.5))]
    return A, L

if __name__ == "__main__":
    dos = os.path.join(YER, "m2_sonuc.json"); S = json.load(open(dos)) if os.path.exists(dos) else {}; A, L = liste()
    def topla(H, B):
        for r in H.imap_unordered(is_, [b for b in B if b[0] not in S]): S[r["ad"]] = r; print(satir(r), flush=True); json.dump(S, open(dos, "w"))
    with mp.Pool(min(4, mp.cpu_count())) as H:
        topla(H, A); ana = {"C": S["C olcumle uyumlu"]["x"], "B": S["B ters yatma en az"]["x"], "F": S["F yakit en az, yatay"]["x"], "G": S["G yakit en az, dik"]["x"]}
        topla(H, [(a, p, {**k, "ilk": [olcekle(ana[a[0]], p.get("dmax", 15.))], "denemeler": 2} if "N" not in k else {**k, "ilk": [incelt(ana[a[0]], *(((k["N"][0], 1), (12, 1)) if a[0] == "F" else (k["N"], (12, 6))))], "denemeler": 0}) for a, p, k in L])
    with open(os.path.join(YER, "sonuc", "m2_cikti.txt"), "w", encoding="utf-8") as F:
        def yaz(x): print(x, flush=True); F.write(x + "\n")
        sinamalar(yaz); [yaz(satir(S[a[0]])) for a in A + L]; yaz("(18) esitligi:"); salinim(S, yaz); yaz("yakinsama (C):"); yakinsama(S["C olcumle uyumlu"], yaz)
    yol = lambda ad: {k: np.array(S[ad]["iz"])[:, j].round(5).tolist() for k, j in (("t", 0), ("x", 1), ("z", 2), ("aci", 5), ("motor", 11))}      # kutle merkezinin yeri (m), eksenin dikeyle acisi (radyan)
    json.dump({k: yol(ad) for k, ad in (("A", "A yalniz Z, vz"), ("B", "B ters yatma en az"), ("C", "C olcumle uyumlu"))}, open(os.path.join(YER, "sonuc", "yollar.json"), "w"))
