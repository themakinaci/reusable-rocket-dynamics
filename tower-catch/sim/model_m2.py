"""M2: Starship'in donusu ve inisi, dusey duzlemde rijit cisim. numpy, scipy.
Durum: X, Z (kutle merkezi, yakalamadaki yerine gore, m), vx, vz (m/s, yukari arti), a (eksenin dikeyle acisi, rad), w (rad/s), m (kg), T (N).
a > 0: burun +x yonunde. d: motor yonlendirme acisi. Donmeyi motorun kuyruktaki yan kuvveti ve govde boyunca hava kuvveti verir."""
import numpy as np
from scipy.optimize import minimize
G, RHO, BOY, CDA = 9.81, 1.2, 52.1, 63.6; C, TM = 3210.0, 250e3*G
VARS = dict(m0=140e3, vt=94., lk=24., Im=231., dmax=15., dhiz=15., teta=.25, tau=.2, kay=0., ruz=0., vx0=0., a0=85., hava=1., C=C, TM=TM, jet=1.)
# vt: suzulme hizi (C_dA buradan), lk: kutle merkezinin kuyruga uzakligi, Im: I/m, kay: hava kuvveti merkezinin kutle merkezinden buruna dogru kaymasi, C: egzoz hizi, TM: bir motorun tam itkisi, jet: atilan kutlenin donmeyle tasidigi momentum (0: yok)
XG, WG = np.polynomial.legendre.leggauss(8); XG = XG*BOY/2; WG = WG*BOY/2

def turev(s, u, d, n, p):
    """n motor, kisiklik u. Hava: govdeye dik hiz bileseninin karesiyle, boy boyunca dilim dilim (donmenin sonumu dahil); eksen boyunca CDA."""
    X, Z, vx, vz, a, w, m, T = s; sa, ca = np.sin(a), np.cos(a); ux = vx - p["ruz"]
    cn = p["hava"]*2*p["m0"]*G/(RHO*p["vt"]**2)/BOY; vn = ux*ca - vz*sa; va = ux*sa + vz*ca; k = XG[:, None] + p["kay"]
    q = vn + w*k; f = -.5*RHO*cn*np.abs(q)*q*WG[:, None]; N = f.sum(0); Mh = (f*k).sum(0); A = -p["hava"]*.5*RHO*CDA*np.abs(va)*va
    md = p["jet"]*T/p["C"]; Y = N + md*p["lk"]*w           # egzoz lule ile birlikte yana savrulur: yanal tepki ve donmenin sonumu (I = Im*m)
    return np.array([vx, vz, (T*np.sin(a + d) + Y*ca + A*sa)/m, (T*np.cos(a + d) - Y*sa + A*ca)/m - G, w, (Mh - T*np.sin(d)*p["lk"] - md*(p["lk"]**2 - p["Im"])*w)/(p["Im"]*m), -T/p["C"], (u*n*p["TM"] - T)/p["tau"]])

def benzet(s0, ev, p, nadim=8):
    """ev: evreler [(sure, motor sayisi, U, D)]; U, D: dugumlerdeki kisiklik ve yonlendirme (dugum x yigin), arada dogrusal. nadim: dugum araligi basina RK4 adimi."""
    s = np.array(s0, float); s = s[:, None] if s.ndim == 1 else s; t = 0*s[0]; K = [(t, s, 0*t, 0*t, 0)]
    for sure, n, U, D in ev:
        dt = sure/(len(U) - 1)/nadim
        for j in range(len(U) - 1):
            dU, dD = U[j + 1] - U[j], D[j + 1] - D[j]
            for i in range(nadim):
                (u0, d0), (u1, d1), (u2, d2) = ((U[j] + dU*r, D[j] + dD*r) for r in (i/nadim, (i + .5)/nadim, (i + 1)/nadim))
                k1 = turev(s, u0, d0, n, p); k2 = turev(s + dt/2*k1, u1, d1, n, p); k3 = turev(s + dt/2*k2, u1, d1, n, p); k4 = turev(s + dt*k3, u2, d2, n, p)
                s = s + dt/6*(k1 + 2*k2 + 2*k3 + k4); t = t + dt; K.append((t, s, u2, d2, n))
    return s, K

def coz(p=None, sureler=(11., 6.8), ara=(77., -20.5), son=(1.4, -1.65), amac="yumusak", N=(12, 6), nadim=6, x0=None, tekrar=300, rng=0):
    """Yonlendirme ve kisikligi bulan dogrudan atis yontemi (SLSQP). sureler: 3 ve 2 motorlu evre; None: tek evre, uc motor, suresi serbest.
    ara: 3 -> 2 aninda (Z, vz[, X, vx, a]) ya da None. Son: X = vx = a = w = 0, (Z, vz) = son. Atesleme yeri (X0, Z0) serbest. Yonlendirme 3 -> 2 aninda sureklidir. a her an -70 ile 100 derece arasinda.
    amac: "yumusak" kumanda degisimi ve yonlendirme en kucuk; "yakit" yakit en az; "asim" dikeyin otesine yatma en kucuk."""
    p = {**VARS, **(p or {})}; n1, n2 = N[0] + 1, N[1] + 1; D = np.radians(p["dmax"]); serb = sureler is None; ara = None if serb else ara
    # bilinmeyenler: Z0/500, X0/300, sureler (11 ve 6.8 s ile olcekli), U, D/dmax, en buyuk ters yatma (rad)
    def ac(q):
        q = q if q.ndim == 2 else q[:, None]; s1, s2 = (11*q[2], 6.8*q[3]) if serb else (sureler[0] + 0*q[0], sureler[1] + 0*q[0])
        r = q[4:]; return 500*q[0], 300*q[1], s1, s2, r[:n1], r[n1:n1 + n2], r[n1 + n2:2*n1 + n2]*D, r[2*n1 + n2:2*(n1 + n2)]*D
    if serb: N = (N[0], 1); n2 = 2                         # yakiti en az inis: tek evre, uc motor
    def kos(q, nadim=nadim):
        Z0, X0, s1, s2, U1, U2, D1, D2 = ac(q); b = 1 + 0*Z0
        return benzet(np.array([X0, Z0, p["vx0"]*b, -p["vt"]*b, np.radians(p["a0"])*b, 0*b, p["m0"]*b, 0*b]), [(s1, 3, U1, D1)] + ([] if serb else [(s2, 2, U2, D2)]), p, nadim)
    def deger(q):
        s, K = kos(q); o = K[N[0]*nadim][1]; Z0, X0, s1, s2, U1, U2, D1, D2 = ac(q)
        e = [s[0]/10, (s[1] - son[0])/10, s[2]/3, (s[3] - son[1])/3, s[4]/.1, s[5]/.1]
        if ara: e += [(o[k] - v)/b for (k, b), v in zip(((1, 10), (3, 3), (0, 10), (2, 3), (4, .1)), ara)]
        if not serb: e.append((D2[0] - D1[-1])/D)
        A = np.array([k[1][4] for k in K[::max(1, nadim//2)]])
        def olcut(U, D_, sure, n):                         # zaman integrali: (kisiklik hizi)^2 + yonlendirme^2/6 + (yonlendirme hizi)^2/2; yonlendirme 15 dereceye oranli
            h = sure/n; y = D_/np.radians(15); return (np.diff(U, axis=0)**2).sum(0)/h + ((y**2).sum(0) - (y[0]**2 + y[-1]**2)/2)*h/6 + (np.diff(y, axis=0)**2).sum(0)/h/2
        yum = olcut(U1, D1, s1, N[0]) + (0 if serb else olcut(U2, D2, s2, N[1]))
        J = {"yumusak": yum, "yakit": (p["m0"] - s[6])/1000 + 2e-3*yum, "asim": 10*q[-1] + 1e-2*yum}[amac]
        h1, h2 = np.radians(p["dhiz"])*s1/N[0]/D, np.radians(p["dhiz"])*s2/N[1]/D; d1, d2 = np.diff(D1, axis=0)/D, np.diff(D2, axis=0)/D
        return J, np.array(e), np.r_[(h1 - d1, h1 + d1) + (() if serb else (h2 - d2, h2 + d2)) + (A + q[-1], 1.745 - A)]
    say = 5 + 2*(n1 + n2); bel = {}
    def hep(q):
        a = q.tobytes()
        if a not in bel:                                   # degerler ve merkezi farkla turevleri, tek yiginda
            bel.clear(); h = 1e-6; J, e, g = deger(np.c_[q, q[:, None] + h*np.eye(say), q[:, None] - h*np.eye(say)]); s_ = slice(1, say + 1); t_ = slice(say + 1, None)
            bel[a] = (J[0], (J[s_] - J[t_])/2/h, e[:, 0], (e[:, s_] - e[:, t_])/2/h, g[:, 0], (g[:, s_] - g[:, t_])/2/h)
        return bel[a]
    if x0 is None:
        r = np.random.default_rng(rng); x0 = np.r_[1.3, .5, 1, 1, np.full(n1, .5), np.full(n2, .42), np.zeros(n1 + n2), .6]; x0[4 + n1 + n2:][:3] = [.6, .6, -.2]
        if rng: x0[4:-1] += r.normal(0, .15, say - 5)
    sin = [(.0, 6), (-6, 6), (.05, 3), (.05, 3)] + [(p["teta"], 1)]*(n1 + n2) + [(-1, 1)]*(n1 + n2) + [(0, 1.222)]
    r = minimize(lambda q: hep(q)[0], np.clip(x0, [b[0] for b in sin], [b[1] for b in sin]), jac=lambda q: hep(q)[1], bounds=sin, method="SLSQP", options=dict(maxiter=tekrar, ftol=1e-7),
                 constraints=[dict(type="eq", fun=lambda q: hep(q)[2], jac=lambda q: hep(q)[3]), dict(type="ineq", fun=lambda q: hep(q)[4], jac=lambda q: hep(q)[5])])
    e = max(np.abs(hep(r.x)[2]).max(), -hep(r.x)[4].min()); s, K = kos(r.x, 10); iz = np.array([np.r_[k[0], k[1][:, 0], k[2], k[3], [k[4]]] for k in K])
    Z0, X0, s1, s2 = (float(v[0]) for v in ac(r.x)[:4])
    return dict(tamam=bool(e < 1e-3), hata=float(e), x=r.x, J=float(r.fun), Z0=Z0, X0=X0, sure=(s1, 0. if serb else s2), yakit=float(p["m0"] - s[6, 0]), asim=float(-np.degrees(iz[:, 5].min())), iz=iz, p=p, kos=kos)

def en_iyi(p=None, denemeler=3, ilk=(), **k):
    """Birkac baslangictan coz, kosullari saglayanlardan amaci en kucuk olani dondur. ilk: ek baslangic noktalari. tutan: ayni sonuca varan / denenen."""
    S = [coz(p, x0=np.array(x), **k) for x in ilk] + [coz(p, rng=i, **k) for i in range(denemeler)]; T = [r for r in S if r["tamam"]]
    r = min(T, key=lambda r: r["J"]) if T else min(S, key=lambda r: r["hata"]); r["tutan"] = "%d/%d" % (sum(abs(q["J"] - r["J"]) < .02*abs(r["J"]) + 1e-3 for q in T), len(S)); return r

def yatay_butce(r):
    """Birim kutle basina yatay itme (m/s): itkinin +x ve -x katkisi, havanin katkisi (kalan)."""
    z = r["iz"]; f = z[:, 8]*np.sin(z[:, 5] + z[:, 10])/z[:, 7]; dt = np.diff(z[:, 0]); top = lambda y: float(((y[1:] + y[:-1])/2*dt).sum()); a, b = top(np.maximum(f, 0)), top(np.minimum(f, 0))
    return a, b, float(z[-1, 3] - z[0, 3]) - a - b
