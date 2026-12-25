"""Saglamlik denetimi: M2'nin C cozumu 40 baslangictan, M3 orneklemesi on kat uzun zincirle. numpy, scipy. Iki cekirdekte yaklasik 15 dakika.
Kullanim: python saglamlik.py [onbellek klasoru]. Cikti: sonuc/saglamlik.txt. Onbellekte duran hesaplar yinelenmez."""
import os, sys
for k in ("OMP_NUM_THREADS", "OPENBLAS_NUM_THREADS", "MKL_NUM_THREADS"): os.environ[k] = "1"
import multiprocessing as mp
import numpy as np
from scipy.stats import norm, rankdata
YER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, YER)
import calistir_m2 as M2, calistir_m3 as M3
ONB = sys.argv[1] if len(sys.argv) > 1 else os.path.join(YER, "onbellek")

def coz(i):
    np.seterr(all="ignore"); r = M2.M.coz({}, ara=M2.OLC, rng=i)
    return i, r["tamam"], r["J"], r["asim"], r["Z0"], r["X0"], r["yakit"], r["hata"]

def zincir(y):
    """240 yuruyucu, 40000 adim; ilk yarisi atilir, her 10 adimda bir saklanir."""
    r = M3.ornekle(("ana", y, M3.Y0[M3.SEC], .02, np.ones(len(M3.TS), bool), .12, True, "ham", 40000, 21)); np.save(os.path.join(ONB, "m3uzun_%s_21.npy" % y), r[2].astype("f4"))

def otokor(x):
    """x: adim x yuruyucu. Tumlesik otokorelasyon suresi (Sokal penceresi, c = 5); zincir pencereden kisaysa ikinci deger False."""
    n = len(x); f = np.fft.rfft(x - x.mean(), 2*n, axis=0); r = np.fft.irfft((f*f.conj()).real, axis=0)[:n].mean(1)/np.arange(n, 0, -1); t = 2*np.cumsum(r/r[0]) - 1; k = np.arange(n) >= 5*t
    return (max(t[np.argmax(k)], 1.), True) if k.any() else (t[-1], False)

def rhat(P):
    """Sira donusumlu R-hat; P: esit uzunlukta parcalar."""
    n = len(P[0]); z = norm.ppf((rankdata(np.concatenate(P)) - .375)/(n*len(P) + .25)).reshape(len(P), n); W = z.var(1, ddof=1).mean(); return np.sqrt((W*(n - 1)/n + z.mean(1).var(ddof=1))/W)

def turetilen(y, Z):
    X = Z.reshape(12, -1); o = []; t = np.arange(M3.TS[0], 23.65, .005); i = (t >= 21.9 - 1e-9) & (t <= 22.2 + 1e-9)
    for p in np.array_split(np.arange(X.shape[1]), X.shape[1]//3000):
        Y, th, q = M3.model(y, X[:, p], t, 1); N = Y[2]; k = np.argmax(N > 1e-3, 0); T = np.array([th(u)*np.ones(len(p)) for u in t]); o.append(np.array([M3.G/np.exp(q["lk1"]), t[k], Y[1][k, np.arange(len(p))], N.max(0), N[i].sum(0)/(N + T)[i].sum(0)]))
    return np.concatenate(o, 1).reshape(5, -1, 240)

if __name__ == "__main__":
    os.makedirs(ONB, exist_ok=True); d2 = os.path.join(ONB, "m2_c40.npy")
    with mp.Pool(2) as H:
        H.map(zincir, [y for y in ("kv", "zener") if not os.path.exists(os.path.join(ONB, "m3uzun_%s_21.npy" % y))], chunksize=1)
        if not os.path.exists(d2): np.save(d2, np.array(H.map(coz, range(40), chunksize=1), float))
    with open(os.path.join(YER, "sonuc", "saglamlik.txt"), "w", encoding="utf-8") as F:
        def yaz(x): print(x, flush=True); F.write(x + "\n")
        L = np.load(d2); u = L[:, 1] > 0; b = L[u, 2].min(); s = u & (L[:, 2] < 1.02*b + 1e-3)
        yaz("M2, C cozumu: 40 baslangic, kosullari saglayan %d, en iyi amac degeri %.4f, ona %%2 icinde varan %d; bunlarda ters yatma %.1f-%.1f derece" % (u.sum(), b, s.sum(), L[s, 3].min(), L[s, 3].max()))
        yaz("  kosullari saglayan butun cozumlerde: ters yatma %.1f-%.1f derece, atesleme yuksekligi %.0f-%.0f m, yakit %.1f-%.1f t" % (*np.percentile(L[u, 3], [0, 100]), *np.percentile(L[u, 4], [0, 100]), *np.percentile(L[u, 6]/1e3, [0, 100])))
        g = lambda v: "%.3f [%.3f, %.3f]" % (np.median(v), *np.percentile(v, [2.5, 97.5]))
        for y in ("kv", "zener"):
            Z = np.load(os.path.join(ONB, "m3uzun_%s_21.npy" % y)).astype(float).reshape(12, -1, 240); n = Z.shape[1]; yaz("M3, %s: 240 yuruyucu, saklanan bolum %d adim" % (y, 10*n))
            for j, a in enumerate(M3.AD[:11]): t, ok = otokor(Z[j]); yaz("  %-4s otokorelasyon suresi %s %5.0f adim, etkin ornek ~%.0f, dort parcada R-hat %.4f" % (a, "" if ok else ">=", 10*t, Z[j].size/t, rhat([Z[j][i*n//4:(i + 1)*n//4].ravel() for i in range(4)])))
            for a, v in zip(("agirlik altinda cokme (m)", "temas ani (kayit s)", "temas hizi (m/s)", "en buyuk kol yuku/agirlik", "kollarin payi 21.9-22.2 s"), turetilen(y, Z[:, ::5])): yaz("  %-26s %s | ilk yari %s | ikinci yari %s" % (a, g(v), g(v[:len(v)//2]), g(v[len(v)//2:])))
