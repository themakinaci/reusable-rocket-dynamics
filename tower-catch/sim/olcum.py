"""Flight 16 (Ship 43): son 8 saniyenin uc boyutlu yolu. numpy, scipy. Girdi: olcum_veri.json. Sure: yaklasik 5 dakika.
Kamera sabit durup doner: donme ve yakinlastirma kuledeki noktalardan, odak f ve bakis egimi geminin bilinen boyu ve capindan bulunur.
Kare basina 7 okuma (burun ucu 2, kuyruk elipsi 5), 5 bilinmeyen (kuyruk merkezi 3, eksen egimi 2). Dunya: x sag, y asagi, z yatay ileri."""
import json, os
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.optimize import least_squares, minimize_scalar
from scipy.sparse import lil_matrix
from scipy.spatial.transform import Rotation
g, BOY, R = 9.81, 52.1, 4.5
V = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "olcum_veri.json")))
t, burun, elips = (np.array(V[k]) for k in ("t", "burun", "elips")); FS = np.array(sorted(int(k) for k in V["kamera"])); N = len(t)
psi = np.linspace(0, 2*np.pi, 48, endpoint=False); GEVSEK = [6, 7]      # 17.0 ve 17.5 s: kuyrugun arkasi karisik, elips daha belirsiz

def yatay(th, ro):
    c, s = np.cos(ro), np.sin(ro); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])@np.array([[1, 0, 0], [0, np.cos(th), np.sin(th)], [0, -np.sin(th), np.cos(th)]])

def izdusum(Q, W, Rc, f, k1, boy=BOY):
    """Butun karelerin 7 beklenen okumasi (N x 7): burun ucu, kuyruk elipsinin merkezi ve ikinci momentleri."""
    ax = np.c_[np.sin(Q[:, 3]), -np.cos(Q[:, 3])*np.cos(Q[:, 4]), np.cos(Q[:, 3])*np.sin(Q[:, 4])]; u = np.cross(ax, [0, 0, 1.]); u /= np.linalg.norm(u, axis=1)[:, None]; w = np.cross(ax, u)
    X = np.concatenate([(Q[:, :3] + boy*ax)[:, None], Q[:, None, :3] + R*(np.cos(psi)[:, None]*u[:, None] + np.sin(psi)[:, None]*w[:, None])], 1)@W.T@Rc.transpose(0, 2, 1)
    xy = X[..., :2]/X[..., 2:]*f[:, None, None]; p = xy
    for _ in range(4): p = xy/(1 + k1*(p**2).sum(2)/960**2)[..., None]
    m = p[:, 1:].mean(1); e = p[:, 1:] - m[:, None]; return np.c_[p[:, 0], m, 2*(e[..., 0]**2).mean(1), 2*(e[..., 0]*e[..., 1]).mean(1), 2*(e[..., 1]**2).mean(1)]

def okuma(b, e):
    c, s, A, B = np.cos(e[:, 4]), np.sin(e[:, 4]), e[:, 2]/2, e[:, 3]/2
    return np.c_[b/2 - [960, 540], e[:, :2]/2 - [960, 540], (A*c)**2 + (B*s)**2, (A*A - B*B)*c*s, (A*s)**2 + (B*c)**2]

def tek_odak(f0, b, e, boy=BOY, dik=1., x0=None):
    K = V["kamera"][str(f0)]; kr = np.array(K["kare"]); Rc = Rotation.from_rotvec(kr[:, :3]).as_matrix(); f = f0*kr[:, 3]; o = okuma(b, e); A, B = e[:, 2]/2, e[:, 3]/2
    # s: secilen okuma hatasi olcegi (1920 px genislikte piksel); bagimsiz bir kalibrasyondan gelmez
    s = np.c_[np.full((N, 2), 1.2), np.full((N, 2), .8), 1.2*A, .02*(A*A - B*B), 1.2*B]; s[GEVSEK] *= 2.5; son = t >= 21
    if x0 is None:
        x0 = np.zeros(2 + 5*N); x0[0] = np.radians(27)
        for i in range(N): p = np.r_[o[i, 2:4]/f[i], 1.]; x0[2 + 5*i:5 + 5*i] = yatay(x0[0], 0).T@Rc[i].T@(p/np.linalg.norm(p))*f0*2*R/e[i, 2]
    def fun(x):
        W = yatay(*x[:2]); Q = x[2:].reshape(N, 5); r = izdusum(Q, W, Rc, f, K["k1"], boy)
        return np.r_[((r - o)/s).ravel(), Q[son, 3:].ravel()/np.radians(dik)]             # yakalamada gemi dik (1 derece)
    J = lil_matrix((7*N + 2*son.sum(), len(x0)), dtype=int); J[:7*N, :2] = 1
    for i in range(N): J[7*i:7*i + 7, 2 + 5*i:7 + 5*i] = 1
    for j, i in enumerate(np.where(son)[0]): J[7*N + 2*j, 5 + 5*i] = 1; J[7*N + 2*j + 1, 6 + 5*i] = 1
    return least_squares(fun, x0, jac_sparsity=J, x_scale="jac", max_nfev=200)

def coz(b=burun, e=elips, boy=BOY, dik=1., x0=None):
    """Donus: odak, ki-kare, yol (N x 5), bakis egimi, ham cozumler, odak basina ki-kare, kenarda mi, diklik onsavinin ki-kare payi.
    Ki-kare ve cozumler log f'ye gore kubik egriyle ara degerlenir; en kucuk deger izgaranin icinde aranir, disina uzatilmaz."""
    s = [tek_odak(f, b, e, boy, dik, None if x0 is None else x0[i]) for i, f in enumerate(FS)]; X = np.array([k.x for k in s]); c = np.array([2*k.cost for k in s])
    L = np.log(FS); C = CubicSpline(L, c); a = np.linspace(L[0], L[-1], 400); k = int(np.argmin(C(a))); kenar = k in (0, 399)
    l = a[k] if kenar else minimize_scalar(C, bounds=(a[k - 1], a[k + 1]), method="bounded").x; x = CubicSpline(L, X)(l); Q = x[2:].reshape(N, 5)
    return np.exp(l), float(C(l)), Q, x[0], X, c, kenar, float((Q[t >= 21, 3:]**2).sum()/np.radians(dik)**2)

yuk = lambda Q: Q[-1, 1] - Q[:, 1]
def uydur(H, a=14.5, b=20.5):
    s = (t >= a) & (t <= b); p = np.polyfit(t[s] - 14.5, H[s], 2); return 2*p[0], -p[1], p[2]
if __name__ == "__main__":
    f, k2, Q, th, X, c, kenar, onsav = coz(); H = yuk(Q); print("odak basina ki-kare", dict(zip(FS.tolist(), c.round(1))))
    print("f %.0f px, bakis %.1f derece, kuyruk %.0f m yukarida, %.0f m uzakta" % (f, np.degrees(th), -Q[-1, 1], Q[-1, 2]))
    print("ki-kare: okumalar %.1f (serbestlik %d), son uc karedeki diklik onsavi %.2f (6 kosul)" % (k2 - onsav, 7*N - 5*N - 3, onsav))
    print("t, yukseklik, yanal, derinlik (m), egim yana ve ileri (derece)")
    for i in range(N): print("%.1f %6.1f %5.1f %5.1f %5.1f %5.1f" % (t[i], H[i], Q[i, 0] - Q[-1, 0], Q[i, 2] - Q[-1, 2], *np.degrees(Q[i, 3:])))
    for w in ((14.5, 20.5), (15, 20.5), (14.5, 21), (16, 20.5)): print("pencere", w, "a %.2f, v(14.5) %.1f, H(14.5) %.1f" % uydur(H, *w))
    G = np.random.default_rng(3); S = []; HS = []; NMC = 500; kn = 0
    for _ in range(NMC):                                    # rastgele ve butun karelerde ortak okuma hatalari, geminin boyu
        k = np.ones(N); k[GEVSEK] = 2.5; e = elips + np.c_[G.normal(0, 1.6, (N, 2)), G.normal(0, 1.2, (N, 2)) + G.normal(0, .8, 2), G.normal(0, .02, N)]*k[:, None]
        r = coz(burun + G.normal(0, 2.4, (N, 2)) + [0, G.normal(0, 1.5)], e, BOY + G.normal(0, .3), x0=X); S.append((*uydur(yuk(r[2])), r[0], -r[2][-1, 1], r[2][-1, 2])); HS.append(yuk(r[2])); kn += r[6]
    S = np.array(S); print("%d yineleme, izgara kenarinda kalan %d" % (NMC, kn))
    for ad, q in zip(("yavaslama", "v(14.5)", "H(14.5)", "odak", "kuyruk yuksekligi", "uzaklik"), S.T): print("%s %.2f [%.2f, %.2f]" % (ad, np.median(q), *np.percentile(q, [2.5, 97.5])))
    q = 1 + S[:, 0]/g; print("kuvvet/agirlik %.3f [%.3f, %.3f]" % (np.median(q), *np.percentile(q, [2.5, 97.5])))
    for y in (S[:NMC//2, 0], S[NMC//2:, 0]): print("  yarim orneklem, yavaslama [%.2f, %.2f]" % tuple(np.percentile(y, [2.5, 97.5])))
    np.savez(os.path.join(os.path.dirname(os.path.abspath(__file__)), "sonuc", "olcum_sonuc.npz"), t=t, H=H, sH=np.std(HS, 0), S=S, egim=np.degrees(np.arccos(np.cos(Q[:, 3])*np.cos(Q[:, 4]))))
