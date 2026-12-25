"""M3 calistirma: sinamalar, videodaki hareketten geriye kol ozellikleri, ileri hesap, iki pim. numpy, scipy. Iki cekirdekte yaklasik 20 dakika.
Girdi: olcum_temas.json. Ciktilar: sonuc/m3_cikti.txt, sonuc/m3_sonuc.npz."""
import json, os, sys
for k in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS"): os.environ[k] = "1"
import multiprocessing as mp
import numpy as np
from scipy.integrate import solve_ivp
from scipy.optimize import least_squares
from scipy.signal import savgol_filter
YER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, YER)
from model_m3 import G, benzet, iki_pim
O = json.load(open(os.path.join(YER, "olcum_temas.json"))); T = np.array(O["t"]); Y0 = np.array(O["y"]); SOK = np.array(O["sok"]); fs = 60000/1001
SEC = np.arange(108, 250, 3); TS = T[SEC]                  # uydurma penceresi 21.3-23.6 s
AD = ["lk1", "lk2", "lc", "yt", "y0", "v0", "ol", "ta", "tb", "n", "olc", "dus"]      # lk1..lc: dogal log; ol: itki olcegi, ta, tb: son motorun sonmesi, n: itki ~ aralik^n (video 1.26, kuram 2.1; 1.0-2.4 esit agirlikli), olc: uzunluk olcegi, dus: yalniz "serbest" sekilde, 21.85 s sonrasinda 0.3 s'deki ln(itki) degisimi
LO = np.array([.5, 1., -1, -1.2, -3, .5, .6, 21.9, 22.3, 1.0, .85, -.6]); HI = np.array([5., 7., 6, .5, 1, 3., 1.5, 22.4, 22.7, 2.4, 1.15, .3])

def kalibre():
    """Iki motorlu evrede kuvvet/agirlik (videodaki yavaslama) ile sok araligi: olcek ve us. Tek motorlu evrede aralik egrisi."""
    a = 1 - savgol_filter(Y0, 25, 2, 2)*fs*fs/G; s = SOK[SOK[:, 0] < 20.95]; q = np.interp(s[:, 0], T, a); n, b = np.polyfit(np.log(s[:, 1]), np.log(q), 1); tek = SOK[SOK[:, 0] > 21.15]
    return s, q, n, np.corrcoef(np.log(s[:, 1]), np.log(q))[0, 1], np.exp(np.mean(np.log(s[:, 1]))), np.exp(np.mean(np.log(q))), (lambda z: np.interp(z, tek[:, 0], tek[:, 1])), tek
KAL = kalibre(); L0, W0, EGRI, TEK = KAL[4:]

def kol_yuku(yaz=None):
    """Kol ucunun dusey yeri yuk olcer gibi okunur. Son motor sondukten sonra (22.6 s-) kollarin kuvveti toplam kuvvettir; uc = a + s N + b (ucun yatay yeri) + yavas terimler orada ayarlanir ve geriye tasinir.
    Doner: zamanlar, N/agirlik (secenekler x zaman). Ucun yatay hareketi, kolun kapanirken donmesinin goruntudeki dusey payini alir."""
    u, x = (np.array(O["kol_ucu"])[:, i]/O["kol_olcek"] for i in (1, 0)); z = np.arange(20.6, 24.01, .05); H, ek = [], []
    for w in (17, 21, 27):
        N = np.interp(T - .04, T, 1 - savgol_filter(Y0, w, 2, 2)*fs*fs/G); us, xs = savgol_filter(u, w, 2), savgol_filter(x, w, 2)
        for son in (23.6, 24.2):
            for te in ([], [T - 23.4], [xs**2]):
                m = (T > 22.6) & (T < son); A = np.array([N, 0*T + 1, xs] + te).T; c = np.linalg.lstsq(A[m], us[m], rcond=None)[0]; H.append(np.interp(z + .04, T, (us - A[:, 1:]@c[1:])/c[0])); ek.append((c[0], (A[m]@c - us[m]).std(), np.corrcoef(us[m] - A[m][:, 1:]@c[1:], N[m])[0, 1]))
    H, ek = np.array(H), np.array(ek)
    if yaz: yaz("kol ucu yuk olcer: 22.6 s sonrasi baginti %.2f-%.2f, artik %.1f-%.1f mm, agirlik basina egilme %.2f-%.2f m (18 secenek)" % (ek[:, 2].min(), ek[:, 2].max(), 1e3*ek[:, 1].min(), 1e3*ek[:, 1].max(), ek[:, 0].min(), ek[:, 0].max())); yaz("  N/agirlik, ortanca [en kucuk, en buyuk]: " + ", ".join("%.1f s %.2f [%.2f, %.2f]" % (a, np.median(b), b.min(), b.max()) for a, b in zip(z[::2], H.T[::2]) if a < 23.01)); b = H[:, (z > 20.59) & (z < 21.31)]; yaz("  yuksuz donemde (20.6-21.3 s, gercekte 0): ortalama %.2f, karekok ortalama %.2f" % (b.mean(), np.sqrt((b**2).mean())))
    if yaz:
        f = lambda w: 1 - savgol_filter(Y0, w, 2, 2)*fs*fs/G; tk = lambda a, b: (T > a) & (T < b); us, xs = savgol_filter(u, 21, 2), savgol_filter(x, 21, 2)
        for lag in (-.04, 0, .04, .08, .12): N = np.interp(T - lag, T, f(21)); A = np.array([N, 0*T + 1, xs]).T; m = tk(22.6, 24.2); c = np.linalg.lstsq(A[m], us[m], rcond=None)[0]; yaz("  gecikme %.2f s: artik %.1f mm, 22.0 s'de N/agirlik %.2f" % (lag, 1e3*(A[m]@c - us[m]).std(), np.interp(22. + lag, T, (us - A[:, 1:]@c[1:])/c[0])))
        for a, b in (((22.6, 23.4), (23.4, 24.2)), ((23.4, 24.2), (22.6, 23.4))):
            N = np.interp(T - .04, T, f(21)); A = np.array([N, 0*T + 1, xs]).T; m, o = tk(*a), tk(*b); c = np.linalg.lstsq(A[m], us[m], rcond=None)[0]; g = (us - A[:, 1:]@c[1:])/c[0]; yaz("  ornek disi: %s s'de ayar, %s s'de tahmin: hata karekok ortalamasi %.2f, baginti %.2f, agirlik basina egilme %.2f m" % (a, b, np.sqrt(np.mean((g[o] - N[o])**2)), np.corrcoef(g[o], N[o])[0, 1], c[0]))
        m = tk(22.6, 24.2); c = np.linalg.lstsq(A[m], us[m], rcond=None)[0]; yaz("  terimlerin 22.0 ve 22.9 s arasindaki degisimi (m): uc %.3f, yuk terimi %.3f, yatay terim %.3f; 21.2 ile 22.9 s: uc %.3f, yatay terim %.3f" % (*(np.interp(22.9, T, q) - np.interp(22., T, q) for q in (us, c[0]*g, c[2]*xs)), *(np.interp(22.9, T, q) - np.interp(21.2, T, q) for q in (us, c[2]*xs))))
        tp = np.interp(z, T, f(21)); [yaz("  kollarin payi, kol ucundan, %.1f-22.2 s: ortanca %.2f [%.2f, %.2f]; sok araligindan 1 - itki/toplam (n 1.26-2.1): %.2f-%.2f" % (a, np.median(r), r.min(), r.max(), *sorted(1 - sum(W0/2*(EGRI(q)/L0)**n for q in z[i])/tp[i].sum() for n in (1.26, 2.1)))) for a in (21.8, 21.9) for i in [(z > a - .01) & (z < 22.21)] for r in [H[:, i].sum(1)/tp[i].sum()]]
    return z, H
KZ, KH = kol_yuku(); GZ = np.array([21.6, 21.8, 22.0, 22.2, 22.4]); GN = np.interp(GZ, KZ, np.median(KH, 0)); GC = np.linalg.inv(.15**2*np.eye(5) + .2**2*np.ones((5, 5)))      # yuk olcerin hatasi: ortak 0.2, bagimsiz 0.15

def itki(q, sekil="ham"):
    """Son motorun itkisi/agirlik. sekil: "ham" ve "sinirli": sok araliginin butun okumalari; "duz": 21.85 s'den sonra sabit; "sabit": bastan sona ortalama aralik; "serbest": 21.85 s'den sonra egimi bilinmeyen."""
    e = lambda z: np.mean(TEK[:, 1]) if sekil == "sabit" else EGRI(min(max(z, TEK[0, 0]), 21.852 if sekil in ("duz", "serbest") else TEK[-1, 0]))
    return lambda z: q["ol"]*W0/2*(e(z)/L0)**q["n"]*(np.exp(q["dus"]*(z - 21.852)/.3) if sekil == "serbest" and z > 21.852 else 1.)*np.clip((q["tb"] - z)/(q["tb"] - q["ta"]), 0, 1)

def model(yasa, X, t=TS, alt=2, sekil="ham"):
    q = dict(zip(AD, X)); th = itki(q, sekil); return benzet(yasa, np.exp(q["lk1"]), np.exp(q["lk2"]), np.exp(q["lc"]), q["yt"], q["y0"], q["v0"], th, t, alt), th, q

def beyazlat(sig, sec):
    """Konum hatasi: sig buyuklugunde, 0.2 s boyunca iliskili hata ve 0.5 cm bagimsiz hata."""
    t = TS[sec]; return np.linalg.inv(np.linalg.cholesky(sig**2*np.exp(-np.abs(t[:, None] - t)/.2) + .005**2*np.eye(len(t))))

def lnp(yasa, X, y, B, sec, sol, kol, sekil):
    ic = ((X.T >= LO) & (X.T <= HI)).all(1) & (X[8] > X[7] + .05); Xc = np.clip(X.T, LO, HI).T; Xc[8] = np.maximum(Xc[8], Xc[7] + .05); Y, th, q = model(yasa, Xc, sekil=sekil)
    r = B@(Y[0] - y[:, None]*q["olc"])[sec]; l = -.5*(r*r).sum(0) - .5*((q["ol"] - 1)/sol)**2 - .5*((q["ta"] - 22.2)/.12)**2 - .5*((q["tb"] - 22.5)/.05)**2 - .5*((q["olc"] - 1)/.05)**2
    if kol: N = savgol_filter(np.nan_to_num(np.clip(Y[2], 0, 50)), 7, 2, axis=0); i = np.searchsorted(TS, GZ); w = ((GZ - TS[i - 1])/(TS[i] - TS[i - 1]))[:, None]; e = N[i - 1]*(1 - w) + N[i]*w - GN[:, None]; l = l - .5*(e*(GC@e)).sum(0)      # kol ucundan okunan yuk, ayni 0.35 s suzgecle
    if sekil == "sinirli": l = l - .5*(np.maximum(th(21.85) - 1.21, 0)/.02)**2      # itki sok araligindan okunan ust degeri asamaz
    return np.where(ic & np.isfinite(l), l, -np.inf)

def ornekle(x):
    """Topluluk ornekleyicisi (esneme ve fark adimlari). Ilk yari atilir."""
    ad, yasa, y, sig, sec, sol, kol, sekil, adim, tohum = x; B = beyazlat(sig, sec); np.seterr(all="ignore"); r = np.random.default_rng(tohum); W = 240; m0 = np.array([2.5, 3.5, 1.8, -.3, y[0], 1.9, 1.0, 22.15, 22.45, 1.7, 1., -.15]); X = m0[:, None] + r.normal(0, 1, (12, W))*np.array([.5, .7, .6, .25, .02, .15, .08, .08, .04, .25, .03, .15])[:, None]; X = np.clip(X.T, LO + .01, HI - .01).T
    l = lnp(yasa, X, y, B, sec, sol, kol, sekil); Z, E = [], []
    for i in range(adim):
        for h in (0, 1):
            a = np.arange(W)%2 == h; o = X[:, ~a]; m = a.sum(); j, k = r.integers(0, m, (2, m))
            if r.random() < .5: z = (r.random(m) + 1)**2/2; yn = o[:, j] + z*(X[:, a] - o[:, j]); lj = 11*np.log(z)
            else: yn = X[:, a] + r.choice([.5, .5, .5, 1.])*(o[:, j] - o[:, k]) + r.normal(0, 1e-4, (12, m)); lj = 0
            ln = lnp(yasa, yn, y, B, sec, sol, kol, sekil); K = np.log(r.random(m)) < ln - l[a] + lj; A = np.where(a)[0][K]; X[:, A] = yn[:, K]; l[A] = ln[K]
        if i >= adim//2 and i%10 == 0: Z.append(X.copy()); E.append(l.max())
    return ad, yasa, np.concatenate(Z, 1), max(E), sekil

def ozet(yasa, Z, sekil="ham"):
    X = Z[:, np.random.default_rng(1).choice(Z.shape[1], min(3000, Z.shape[1]), False)]; t = np.arange(TS[0], 24.5, .005); Y, th, q = model(yasa, X, t, 1, sekil); ii = lambda z: int(np.argmin(abs(t - z))); N = Y[2]; k = np.argmax(N > 1e-3, 0); M = np.array([th(z)*np.ones(X.shape[1]) for z in t]); pay = lambda a: (lambda i: N[i].sum(0)/(N + M)[i].sum(0))((t >= a - 1e-9) & (t <= 22.2 + 1e-9))
    return dict(t=t, Y=Y, S={"k1 (1/s2)": np.exp(q["lk1"]), "k2 (1/s2)": np.exp(q["lk2"]), "c (1/s)": np.exp(q["lc"]), "durgun cokme g/k1 (m)": G/np.exp(q["lk1"]), "temas ani (video s)": t[k], "temas hizi (m/s)": Y[1][k, np.arange(X.shape[1])], "itki/agirlik 21.30 s": th(21.3)*np.ones(X.shape[1]), "itki/agirlik 21.85 s": th(21.85)*np.ones(X.shape[1]),
        "N/agirlik 22.0 s": N[ii(22.)], "N/agirlik 22.2 s": N[ii(22.2)], "N/agirlik en buyuk": N.max(0), "en buyuk yuk ani (s)": t[N.argmax(0)], "kollarda alinan yol (m)": np.array([np.interp(23.6, t, a) for a in Y[0].T]) - q["yt"], "kollarin payi 21.8-22.2 s": pay(21.8), "kollarin payi 21.9-22.2 s": pay(21.9), "temas, motor sonmeye baslamadan once": 1.*(t[k] < q["ta"]), "uzunluk olcegi": q["olc"], "n": q["n"]})
yuz = lambda v: "%.2f [%.2f, %.2f]" % (np.median(v), *np.percentile(v, [2.5, 97.5]))

def sinamalar(yaz):
    t = np.arange(0, 3, .001); sf = lambda z: 0.
    for xs, v in ((.05, .5), (.1, 1.), (.7, .8)): N = benzet("kv", G/xs, 0, 0, 0, 0, v, sf, t[t < np.pi*np.sqrt(xs/G)*1.9])[2].max(); yaz("(14): x_s %.2f m, v %.1f m/s: N_max/mg %.4f, formul %.4f" % (xs, v, N, 1 + np.sqrt(1 + v*v/G/xs)))
    for a in (.25, .5, 1.5):
        Tn = 2*np.pi*np.sqrt(.3/G); tr = a*Tn; N = benzet("kv", G/.3, 0, 0, 0, 0, 0, lambda z: max(1 - z/tr, 0), np.arange(0, tr + 1.2*Tn, .001))[2].max(); yaz("(16): t_r/T_n %.2f: N_max/mg %.4f, formul %.4f" % (a, N, 1 + abs(np.sin(np.pi*a))/(np.pi*a)))
    N = [benzet(y, 14., 80., 10., 0, 0, .8, sf, np.arange(0, 12, .01))[:, -1, 0] for y in ("kv", "zener")]; yaz("sonda durgun denge: cokme x k1/g ve N/mg: kv %.6f %.6f, zener %.6f %.6f" % (N[0][0]*14/G, N[0][2], N[1][0]*14/G, N[1][2]))
    f = lambda z, s: [s[1], G - max(14*s[0] + 80*(s[0] - s[2]), 0), 80/10*(s[0] - s[2])]; r = solve_ivp(f, (0, 1), [0, .8, 0], rtol=1e-11, atol=1e-12); yaz("zener, bagimsiz cozucuye (1 s) fark: %.1e m; adim 0.0501 s, alt 2 ile: %.1e m" % (benzet("zener", 14., 80., 10., 0, 0, .8, sf, np.arange(0, 1.0001, .001))[0, -1, 0] - r.y[0, -1], np.interp(1, np.arange(0, 1.1, .05), benzet("zener", 14., 80., 10., 0, 0, .8, sf, np.arange(0, 1.1, .05), 2)[0, :, 0]) - r.y[0, -1]))
    m, k, c, I, l, b = 1.35e5, 1.35e5*14, 1.35e5*10, 1.35e5*231, 15., 4.5; Y = iki_pim(m, k, c, I, l, b, 0, .8, 0, sf, np.arange(0, 2, .01)); Z = benzet("kv", 14., 0, 10., 0, 0, .8, sf, np.arange(0, 2, .01)); yaz("iki pim, simetrik: tek yayli modelden cokme farki %.1e m, pim farki %.1e N" % (np.abs(Y[0] - Z[0, :, 0]).max(), np.abs(Y[2] - Y[3]).max()))
    Y = iki_pim(m, k, c, I, l, b, 0, 0, 0, sf, np.arange(0, 40, .02), x_kac=.2); yaz("iki pim, kutle merkezi 0.2 m kacik: durgun aci %.3f derece, pim paylari %.3f %.3f, toplam %.5f mg" % (np.degrees(Y[1, -1]), *(Y[2:, -1]/m/G), Y[2:, -1].sum()/m/G))

def ileri(S, yaz):
    """Videodan bulunan kol ozellikleriyle baska temas hizlari ve motor kapanislari. Yuk: N_max/mg."""
    r = np.random.default_rng(2); X = {y: S[y][:, r.choice(S[y].shape[1], 400, False)] for y in S}; t = np.arange(0, 4, .005); R = {}
    for ad, th in (("motor temasta birden kapanir", lambda v: (lambda z: 0.)), ("motor agirligi tasir, 0.5 s sonra 0.3 s'de soner", lambda v: (lambda z: np.clip((.8 - z)/.3, 0, 1)))):
        for v in (0, .5, 1, 1.7, 2.5, 3.5):
            N = {y: benzet(y, *np.exp(X[y][:3]), 0, 0, v, th(v), t)[2].max(0) for y in X}; e = {y: benzet(y, *np.exp(X[y][:3]), 0, 0, v, th(v), t)[0].max(0) for y in X}; R[ad, v] = N; yaz("  %-48s v %.1f m/s: kv %s, zener %s | en buyuk cokme (m) kv %.2f, zener %.2f" % (ad, v, yuz(N["kv"]), yuz(N["zener"]), np.median(e["kv"]), np.median(e["zener"])))
    return R

def pimler(S, yaz):
    X = np.exp(np.median(S["kv"][:3], 1)); m, I, b = 1.35e5, 1.35e5*231, 4.5; t = np.arange(0, 8, .01); th = lambda z: m*G*np.clip((.8 - z)/.3, 0, 1)
    for ad, k in (("simetrik", {}), ("raylar 5 cm farkli", dict(d=.05)), ("raylar 10 cm farkli", dict(d=.1)), ("raylar 20 cm farkli", dict(d=.2)), ("donme 1 derece/s", dict(w=np.radians(1))), ("donme 2 derece/s", dict(w=np.radians(2))), ("kutle merkezi 0.2 m kacik", dict(x_kac=.2)), ("kutle merkezi 0.5 m kacik", dict(x_kac=.5))):
        for l in (15., 12., 18.):
            q = dict(d=0., w=0., x_kac=0.); q.update(k); Y = iki_pim(m, m*X[0], m*X[2], I, l, b, q["d"], .8, q["w"], th, t, 4, q["x_kac"])/1; F = Y[2:]/m/G
            if l == 15 or k: yaz("  %-28s l %.0f m: pim yukleri en buyuk %.3f ve %.3f mg, en buyuk egim %.2f derece, ikinci pimin yuklenmesi %.2f s sonra" % (ad, l, F[0].max(), F[1].max(), np.degrees(np.abs(Y[1]).max()), abs(t[np.argmax(F[0] > 0)] - t[np.argmax(F[1] > 0)])))

if __name__ == "__main__":
    dz = savgol_filter(np.array(O["derinlik"]), 121, 1); kay = Y0 - (dz - dz[150])*np.tan(np.radians(30.5)); tum = np.ones(len(TS), bool)
    isler = [("ana", y, Y0[SEC], .02, tum, .12, True, "ham", 4000, s) for y in ("kv", "zener") for s in (0, 5)] + [("kol ucu kullanilmadan", y, Y0[SEC], .02, tum, .12, False, "ham", 3000, 1) for y in ("kv", "zener")] + [("hata 3 cm", "zener", Y0[SEC], .03, tum, .12, True, "ham", 3000, 1), ("pencere 23.0 s'ye", "zener", Y0[SEC], .02, TS < 23, .12, True, "ham", 3000, 1), ("pencere 21.6 s'den", "zener", Y0[SEC], .02, TS > 21.6, .12, True, "ham", 3000, 1), ("yavas derinlik kaymasi", "zener", kay[SEC], .02, tum, .12, True, "ham", 3000, 1), ("itki olcegi serbest", "zener", Y0[SEC], .02, tum, .5, True, "ham", 3000, 1), ("itki olcegi serbest", "kv", Y0[SEC], .02, tum, .5, True, "ham", 3000, 1)] + [("sekil " + q + ("" if k else ", kol ucu yok"), y, Y0[SEC], .02, tum, .12, k, q, 3000, 1) for q, y, k in [("duz", "zener", True), ("duz", "zener", False), ("duz", "kv", False), ("sabit", "zener", False), ("sabit", "kv", False), ("serbest", "zener", True), ("serbest", "zener", False), ("serbest", "kv", False), ("sinirli", "zener", True), ("sinirli", "kv", True), ("sinirli", "zener", False)]]
    with mp.Pool(2) as H: R = H.map(ornekle, isler, chunksize=1)
    with open(os.path.join(YER, "sonuc", "m3_cikti.txt"), "w", encoding="utf-8") as F:
        def yaz(x): print(x, flush=True); F.write(x + "\n")
        sinamalar(yaz); s, q, n, r, *_ = KAL; yaz("iki motorlu evre, sok araligi (m) ve kuvvet/agirlik: " + ", ".join("%.2f s %.2f %.2f" % (a[0], a[1], b) for a, b in zip(s, q))); yaz("  us %.2f, baginti katsayisi %.3f (%d okuma); tek motor: " % (n, r, len(q)) + ", ".join("%.2f s %.2f" % tuple(a) for a in TEK))
        a = savgol_filter(Y0, 21, 2, 2)*fs*fs; v = savgol_filter(Y0, 15, 2, 1)*fs; yaz("olculen hiz (m/s) ve toplam yukari kuvvet/agirlik 1 - y''/g: " + ", ".join("%.1f s %.2f %.2f" % (z, np.interp(z, T, v), 1 - np.interp(z, T, a)/G) for z in np.arange(20.6, 23.9, .2))); i = T > 22.55; yaz("son motor sondukten sonra (yalniz kollar) en buyuk %.2f, %.2f s" % ((1 - a/G)[i].max(), T[i][np.argmax((1 - a/G)[i])]))
        kol_yuku(yaz); r = np.random.default_rng(3); L = np.linalg.cholesky(.02**2*np.exp(-np.abs(T[:, None] - T)/.2)/9 + 1e-10*np.eye(len(T))); q = [(1 - savgol_filter(y + L@r.normal(size=len(T)), w, 2, 2)*fs*fs/G)[(T > 22.6) & (T < 23.6)].max() for y in (Y0, kay) for w in (17, 21, 27) for _ in range(300)]; yaz("  bu en buyuk degerin araligi (pencere 0.28-0.45 s, uzaklik varsayimi, konum hatasi): " + yuz(np.array(q))); yaz("  pencereye gore: " + ", ".join("%.2f s %.2f / %.2f" % (w/fs, *((1 - savgol_filter(y, w, 2, 2)*fs*fs/G)[(T > 22.6) & (T < 23.6)].max() for y in (Y0, kay))) for w in (13, 17, 21, 27)))
        k = np.array(O["kol_ucu"])[:, 1]/O["kol_olcek"]; kk = np.array(O["kol_koku"])[:, 1]/O["kol_olcek"]; al = lambda z, a, b: np.median(z[(T > a) & (T < b)]); yaz("kol ucunun dusey yeri (m, asagi +): 21.0-21.3 s %.3f, 21.7-21.85 %.3f, 22.3-22.45 %.3f, 22.75-22.95 %.3f, 23.4-23.6 %.3f; kol kokunde ayni anlar: %.3f %.3f %.3f %.3f %.3f" % tuple(al(z, *p) for z in (k, kk) for p in ((21, 21.3), (21.7, 21.85), (22.3, 22.45), (22.75, 22.95), (23.4, 23.6)))); [yaz("geminin inisi (m), %s: 21.8-22.2 s %.2f, 22.2-22.9 %.2f, 22.2-23.6 %.2f, 22.2-24.4 %.2f" % (ad, np.interp(22.2, T, y) - np.interp(21.8, T, y), *(np.interp(z, T, y) - np.interp(22.2, T, y) for z in (22.9, 23.6, 24.4)))) for ad, y in (("uzaklik sabit", Y0), ("uzaklik yavasca degisiyor", kay))]
        S, C = {}, {}
        for y in ("kv", "zener"):
            q = [r for r in R if r[0] == "ana" and r[1] == y]; S[y] = np.concatenate([r[2] for r in q], 1); C[y] = ozet(y, S[y]); yaz("%s: en iyi log olabilirlik %.1f / %.1f; iki ayri orneklemde k1 %.1f / %.1f" % (y, q[0][3], q[1][3], *(np.median(np.exp(r[2][0])) for r in q))); [yaz("  %-26s %s" % (a, yuz(b))) for a, b in C[y]["S"].items()]; yaz("  temas motor sonmeye baslamadan once: %.3f" % C[y]["S"]["temas, motor sonmeye baslamadan once"].mean()); X = S[y][:, np.random.default_rng(4).choice(S[y].shape[1], 400)]; Y, _, p = model(y, X); yaz("  olcum - model: ortanca artigin karekok ortalamasi %.1f cm" % (100*np.sqrt(np.mean(np.median(Y[0]/p["olc"] - Y0[SEC][:, None], 1)**2))))
        yaz("dayaniklilik:")
        for ad, y, Z, e, sek in R:
            if ad != "ana": q = ozet(y, Z, sek)["S"]; yaz("  %-34s %-6s k1 %s | cokme %s | itki 21.85 %s | N_max %s | temas %s | N 22.0 %s | pay 21.9-22.2 %s | 21.8-22.2 %s | temas once %.2f | en iyi logL %.1f" % (ad, y, *(yuz(q[a]) for a in ("k1 (1/s2)", "durgun cokme g/k1 (m)", "itki/agirlik 21.85 s", "N/agirlik en buyuk", "temas ani (video s)", "N/agirlik 22.0 s", "kollarin payi 21.9-22.2 s", "kollarin payi 21.8-22.2 s")), q["temas, motor sonmeye baslamadan once"].mean(), e))
        yaz("ileri hesap, N_max/mg:"); I = ileri(S, yaz); yaz("iki pim (kv, ortanca degerler, 0.8 m/s, motor 0.5 s sonra soner):"); pimler(S, yaz)
        b = lambda Y: np.percentile(Y, [2.5, 50, 97.5], 1); np.savez(os.path.join(YER, "sonuc", "m3_sonuc.npz"), t=C["kv"]["t"], **{y + "_" + a: b(C[y]["Y"][i]/(C[y]["S"]["uzunluk olcegi"] if i < 2 else 1)) for y in C for i, a in enumerate(("y", "v", "N"))}, **{y + "_X": S[y][:, ::50] for y in S}, ileri=np.array([[k[1], k[0].startswith("motor a"), *np.percentile(v["kv"], [2.5, 50, 97.5]), *np.percentile(v["zener"], [2.5, 50, 97.5])] for k, v in I.items()], float))
