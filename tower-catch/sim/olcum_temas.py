"""Temas aninin olcumu, Flight 16 (Ship 43), SpaceX'in 27 s'lik goruntu kaydi (3840 x 2160, 59.94 kare/s), 19.5-24.5 s. numpy, scipy, opencv; ffmpeg.
python olcum_temas.py video.mp4      Cikti: olcum_temas.json. Iki cekirdekte yaklasik 5 dakika. Kamera sabitleri ve geminin 22.0 s'deki konumu olcum.py'den (M1).
1. Kule, kol ve govde noktalari 22.0 s'deki kareye gore izlenir (Lucas-Kanade, ileri-geri denetimli).
2. Her kare, kuledeki noktalarla yalniz donme ve yakinlastirma kullanilarak 22.0 s'deki kareye hizalanir.
3. Govde noktalari 9 m capli silindirin yuzeyine tasinir; geminin konumu ve egimi her karede cozulur.
4. Son motorun alevindeki sok dugumlerinin araligi metre olceginde okunur."""
import json, os, subprocess, sys
import cv2
import numpy as np
from scipy.interpolate import CubicSpline
from scipy.ndimage import gaussian_filter, gaussian_filter1d, map_coordinates
from scipy.optimize import least_squares
from scipy.signal import find_peaks
from scipy.spatial.transform import Rotation as Ro
YER = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, YER); import olcum as O
T0, REF, KS = 19.5, 150, 300; fs = 60000/1001; tt = T0 + np.arange(KS)/fs; kx = slice(400, 3000)
KUTU = dict(kule=[(1567, 1832, 404, 575, 120), (1567, 1763, 771, 992, 120), (1513, 1751, 1114, 2155, 260)], kol_ucu=[(2131, 2300, 410, 725, 160)], kol_koku=[(1775, 1890, 490, 960, 120)], govde=[(1945, 2115, 735, 1280, 500)])

def oku(dosya):
    p = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(T0), "-i", dosya, "-frames:v", str(KS), "-vf", "format=gray", "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(p, np.uint8).reshape(-1, 2160, 3840)

def nor(im):                                               # yerel parlaklik ve karsitlik esitlemesi
    a = im.astype(np.float32); m = cv2.GaussianBlur(a, (0, 0), 24); s = np.sqrt(np.maximum(cv2.GaussianBlur(a*a, (0, 0), 24) - m*m, 1)); return np.clip(128 + 45*(a - m)/(s + 3), 0, 255).astype(np.uint8)

def kamera():
    f0, _, Q, th, X, *_ = O.coz(); K = [O.V["kamera"][str(k)] for k in O.FS]; L = np.log(O.FS); i = len(O.t) - 1
    f = float(np.exp(CubicSpline(L, np.log([k*q["kare"][i][3] for k, q in zip(O.FS, K)]))(np.log(f0)))); return f, float(CubicSpline(L, [q["k1"] for q in K])(np.log(f0))), O.yatay(th, float(CubicSpline(L, X[:, 1])(np.log(f0)))), Q[-1]

def izle(F):
    G0 = nor(F[REF][:, kx]); P = []; et = []
    for ad, kt in KUTU.items():
        for a, b, c, d, n in kt:
            m = np.zeros_like(G0); m[c:d, a - 400:b - 400] = 255; q = cv2.goodFeaturesToTrack(G0, n, .01 if ad in ("kol_ucu", "govde") else .02, 8, mask=m)[:, 0]; P.append(q); et += [ad]*len(q)
    P = np.vstack(P).astype(np.float32); et = np.array(et); Y = np.full((KS, len(P), 2), np.nan); lk = dict(winSize=(31, 31), maxLevel=3, criteria=(3, 40, .005), flags=cv2.OPTFLOW_USE_INITIAL_FLOW)
    for sira in (range(REF, KS), range(REF, -1, -1)):
        tah = P.copy()
        for j in sira:
            g = nor(F[j][:, kx]); p, s1, _ = cv2.calcOpticalFlowPyrLK(G0, g, P[:, None], tah[:, None].copy(), **lk); q, s2, _ = cv2.calcOpticalFlowPyrLK(g, G0, p, P[:, None].copy(), **lk); p = p[:, 0]
            ok = (s1[:, 0] > 0) & (s2[:, 0] > 0) & (np.linalg.norm(q[:, 0] - P, axis=1) < .5); Y[j] = np.where(ok[:, None], p, np.nan)
            for ad in KUTU: m = et == ad; tah[m] = np.where(ok[m, None], p[m], P[m] + (np.median((p - P)[m & ok], 0) if (m & ok).any() else 0))
    return P + [400, 0], Y + [400, 0], et

def coz(P, Y, et, f, k1, W, Qr):
    duz = lambda p: (lambda q: q*(1 + k1*(q**2).sum(-1, keepdims=True)/960**2)/f)(np.asarray(p, float)/2 - [960, 540]); n0 = duz(P)
    uyg = lambda x, a: (lambda y: y[:, :2]/y[:, 2:])(np.c_[a*(1 + x[3]), np.ones(len(a))]@Ro.from_rotvec(x[:3]).as_matrix().T)
    eks = np.array([np.sin(Qr[3]), -np.cos(Qr[3])*np.cos(Qr[4]), np.cos(Qr[3])*np.sin(Qr[4])]); Tr = Qr[:3]; gi = np.where(et == "govde")[0]
    d = np.c_[n0[gi], np.ones(len(gi))]@W; d /= np.linalg.norm(d, axis=1)[:, None]; dp, op = d - (d@eks)[:, None]*eks, -Tr + (Tr@eks)*eks; a, b, c = (dp**2).sum(1), 2*dp@op, op@op - 4.5**2; D = b*b - 4*a*c
    gi, d, a, b, D = (q[D > 0] for q in (gi, d, a, b, D)); G = d*((-b - np.sqrt(D))/2/a)[:, None] - Tr
    izd = lambda p: (lambda c: c[:, :2]/c[:, 2:])((G@Ro.from_rotvec(p[3:]).as_matrix().T + Tr + p[:3])@W.T)
    X = np.zeros((KS, 4)); S = {k: np.zeros((KS, 6)) for k in ("derinlik sabit", "derinlik serbest")}; kol = np.zeros((KS, 2, 2)); ar = np.zeros((KS, 2))
    for sira in (range(REF, KS), range(REF - 1, -1, -1)):
        x = np.zeros(4); p = {k: np.zeros(6) for k in S}
        for j in sira:
            A = duz(np.nan_to_num(Y[j])); ok = np.isfinite(Y[j, :, 0]); k = ok & (et == "kule")
            r = least_squares(lambda x: ((uyg(x, A[k]) - n0[k])*f*2).ravel(), x, loss="soft_l1", f_scale=.4, x_scale=1e-3); x = X[j] = r.x; e = np.where(ok[:, None], (uyg(x, A) - n0)*f*2, np.nan); ar[j, 0] = np.nanmedian(np.linalg.norm(e[et == "kule"], axis=1))
            kol[j] = [np.nanmedian(e[et == q], 0) for q in ("kol_ucu", "kol_koku")]; ob = n0[gi] + e[gi]/f/2; o = np.isfinite(ob[:, 0])
            for q, sg in (("derinlik sabit", 1e-3), ("derinlik serbest", 50.)):
                r = least_squares(lambda p: np.r_[((izd(p) - ob)[o]*f*2).ravel(), p/[50, 50, sg, 1, 1, 1]], p[q], loss="soft_l1", x_scale=[.1, .1, .1, .01, .01, .01]); p[q] = S[q][j] = r.x
            ar[j, 1] = np.median(np.abs((izd(p["derinlik serbest"]) - ob)[o]))*f*2
    # kutle merkezi: kuyruktan 24 m; y asagi
    km = {q: np.array([(Ro.from_rotvec(p[3:]).as_matrix()@(24*eks) + p[:3] - 24*eks)[1] for p in v]) for q, v in S.items()}
    pim = Tr + 39*eks; pr = lambda P: (P@W.T)[:2]/(P@W.T)[2]*f*2; olc = (pr(pim + [0, .1, 0]) - pr(pim))[1]/.1
    return X, S, km, kol, olc, ar, Tr

def alev(F, X, S, W, Tr, f, k1):
    """Son motorun ilk iki sok dugumu arasindaki uzaklik (m). Alev bulutla ortulunce okunmaz."""
    su, ss = np.arange(-4, 4, .05), np.arange(0, 20, .05); U, V = np.meshgrid(su, ss); out = []
    def serit(j):
        c = Tr + S["derinlik sabit"][j, :3]; P = np.stack([c[0] + U, c[1] + V, 0*U + c[2]], -1)@W.T; r = np.concatenate([P[..., :2]/P[..., 2:], np.ones(U.shape + (1,))], -1)@Ro.from_rotvec(X[j, :3]).as_matrix(); p = r[..., :2]/r[..., 2:]/(1 + X[j, 3])*f; q = p.copy()
        for _ in range(4): q = p/(1 + k1*(q**2).sum(-1, keepdims=True)/960**2)
        q = (q + [960, 540])*2; return map_coordinates(F[j].astype(np.float32), [q[..., 1], q[..., 0]], order=1, mode="nearest")
    for a, b, x0 in [(0, 8, .95), (8, 16, .95), (16, 24, .95), (24, 32, .95), (32, 40, 1.), (40, 48, 1.), (48, 56, 1.), (56, 64, 1.2), (64, 72, 1.2), (72, 80, 1.2), (80, 88, 1.2), (88, 94, 1.3), (99, 104, 1.6), (104, 109, 1.7), (109, 114, 1.7), (112, 118, 1.65), (128, 134, 1.45), (132, 138, 1.4), (138, 144, 1.4), (144, 150, 1.35), (146, 152, 1.3), (157, 162, 1.2)]:
        st = np.mean([serit(j) for j in range(a, b)], 0); st -= np.median(st[:, :10], 1)[:, None]; g = gaussian_filter(st, (1.5, 3)); x = x0; Xs, I = [], []
        for i in range(52, 300):                            # alevin eksenini izle
            r = g[i]; pk = [k for k in np.where(np.abs(su - x) < .35)[0] if r[k] >= r[k - 1] and r[k] >= r[k + 1]]; xk = su[min(pk, key=lambda k: abs(su[k] - x))] if pk else x; x = .93*x + .07*xk; Xs.append(x); I.append(np.interp(x, su, r))
        I = np.array(I); L = np.r_[0, np.cumsum(np.hypot(np.diff(Xs), .05))]; d = gaussian_filter1d(I - gaussian_filter1d(I, 40), 3); p, _ = find_peaks(d, distance=40, prominence=1.2)
        y = [L[k] + .5*(d[k - 1] - d[k + 1])/(d[k - 1] - 2*d[k] + d[k + 1])*.05 for k in p[:2]]
        if len(y) == 2: out.append([round(float(tt[(a + b)//2]), 3), round(y[1] - y[0], 3)])
    return out

if __name__ == "__main__":
    F = oku(sys.argv[1]); f, k1, W, Qr = kamera(); P, Y, et = izle(F); X, S, km, kol, olc, ar, Tr = coz(P, Y, et, f, k1, W, Qr); L = alev(F, X, S, W, Tr, f, k1)
    print("noktalar", {k: int((et == k).sum()) for k in KUTU}, "| kule artigi %.1f px, govde artigi %.2f px (4K) | kolda dusey olcek %.1f px/m" % (ar[:, 0].mean(), ar[:, 1].mean(), olc)); print("sok araligi (s, m):", L)
    json.dump(dict(aciklama="y: kutle merkezinin 22.0 s'deki yerine gore dususu (m, asagi arti); kol: 4K piksel (x sag, y asagi)", t=tt.round(4).tolist(), y=km["derinlik sabit"].round(4).tolist(), y_serbest=km["derinlik serbest"].round(4).tolist(), derinlik=S["derinlik serbest"][:, 2].round(3).tolist(),
                   egim=np.degrees(S["derinlik sabit"][:, 3:5]).round(3).tolist(), kol_ucu=kol[:, 0].round(2).tolist(), kol_koku=kol[:, 1].round(2).tolist(), kol_olcek=round(float(olc), 2), sok=L), open(os.path.join(YER, "olcum_temas.json"), "w"))
