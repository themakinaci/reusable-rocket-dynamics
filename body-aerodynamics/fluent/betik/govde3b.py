"""Gemi bicimli govde icin yapisal 3 boyutlu ag (kutuplarda kama hucreli kabuk) -> Fluent .msh
Kullanim: python govde3b.py cikti.msh yarim|tam Nphi(180 derece icin) Ns Nr ilk_kalinlik [aci=90] [Rdis=400]
Eksen z: kuyruk z=0, burun ucu z=52.1. Hava yonu (sin a, 0, cos a): a eksen ile hiz arasindaki aci, hava kuyruk yanindan gelir. Yarim model y>=0, simetri duzlemi y=0.
Bolgeler: 2 akiskan, 3 ic, 4 govde, 5 giris, 6 simetri, 7 cikis (dis kure hava yonune gore ikiye ayrilir)"""
import sys, numpy as np
from oag import oran
R, L, Lb, rk = 4.5, 52.1, 13.0, 1.0     # yaricap, boy, burun boyu, kuyruk kose yaricapi

def profil(ns):
    """kuyruk kutbundan burun ucuna (z, r)"""
    rho = (R*R+Lb*Lb)/(2*R); th = np.arcsin(Lb/rho)
    n = 4000
    a = [np.c_[np.zeros(n), np.linspace(0, R-rk, n)]]
    b = np.linspace(0, np.pi/2, n); a.append(np.c_[rk-rk*np.cos(b), R-rk+rk*np.sin(b)])
    a.append(np.c_[np.linspace(rk, L-Lb, n), np.full(n, R)])
    c = np.linspace(0, th, n); a.append(np.c_[L-Lb+rho*np.sin(c), R-rho+rho*np.cos(c)])
    p = np.vstack(a); p = p[np.r_[True, np.hypot(*np.diff(p, axis=0).T) > 1e-9]]
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(p, axis=0).T))]
    # istenen aralik: kosede ve burun ucunda kucuk
    s_k = R-rk+rk*np.pi/4
    ist = lambda x: np.minimum.reduce([0.9+0*x, 0.16+0.16*np.abs(x-s_k), 0.12+0.12*(s[-1]-x)])
    w = np.r_[0, np.cumsum(0.5*(1/ist(s[1:])+1/ist(s[:-1]))*np.diff(s))]
    sg = np.interp(np.linspace(0, w[-1], ns+1), w, s)
    P = np.c_[np.interp(sg, s, p[:, 0]), np.interp(sg, s, p[:, 1])]
    P[0] = (0, 0); P[-1] = (L, 0)
    return P, sg

def meridyen(ns, nr, h, Rd):
    P, sg = profil(ns)
    t = np.gradient(P, sg, axis=0); n = np.c_[-t[:, 1], t[:, 0]]   # (z, r) disa
    n[0] = (-1, 0); n[-1] = (1, 0)
    n /= np.hypot(*n.T)[:, None]
    for _ in range(12):       # normal yumusatma (yalniz ucta ve kosede etkili)
        m = n.copy(); m[1:-1] = 0.25*n[:-2]+0.5*n[1:-1]+0.25*n[2:]; n = m/np.hypot(*m.T)[:, None]
    # dis kure uzerinde hedef acilari: kuyruk pi -> burun 0; govde merkezinden bakis ve yay boyu karisimi
    zc = L/2
    q = oran(Rd-L/2, h, nr); d = h*(q**np.arange(nr+1)-1)/(q-1)
    # adim adim ilerleme: yon, normalden kure yonune gecer; her adimda yumusatma
    N = np.zeros((nr+1, ns+1, 2)); N[0] = P
    sf = sg/sg[-1]
    aci = np.pi*(1-sf)
    ciz = np.linspace(0, 1, ns+1)
    # kure hedefi: yuzey araliginin yumusatilmis hali (uzakta duzgun aralik)
    aci = np.pi*(1-(0.35*sf+0.65*ciz))
    K = np.c_[zc+Rd*np.cos(aci), Rd*np.sin(aci)]
    for j in range(1, nr+1):
        e = d[j]/d[-1]
        yak = P + n*d[j]
        uzak = np.c_[zc, 0] + (K-np.c_[zc, 0])*0 + (P-np.c_[zc, 0])*(1-e) + (K-np.c_[zc, 0])*e
        w = np.clip(d[j]/25.0, 0, 1); w = w*w*(3-2*w)
        N[j] = (1-w)*yak + w*uzak
        for _ in range(int(min(40, 200*d[j]/25.0))):
            M = N[j].copy(); M[1:-1] = 0.25*N[j, :-2]+0.5*N[j, 1:-1]+0.25*N[j, 2:]
            M[:, 1][[0, -1]] = 0; N[j] = M if j < nr else N[j]
    N[nr] = K; N[:, 0, 1] = 0; N[:, -1, 1] = 0
    return N, q

def uret(dosya, tur, nphi, ns, nr, h, aci=90., Rd=400.):
    N, q = meridyen(ns, nr, h, Rd)
    # 2B hucre alanlari pozitif mi
    A, B_, C, D = N[:-1, :-1], N[:-1, 1:], N[1:, 1:], N[1:, :-1]
    x = lambda a, b: a[..., 0]*b[..., 1]-a[..., 1]*b[..., 0]
    al = 0.5*x(C-A, D-B_); print('meridyen alan isareti: min %.3e max %.3e' % (al.min(), al.max())); assert al.min()*al.max() > 0
    yarim = tur == 'yarim'; nk = nphi if yarim else 2*nphi; npl = nk+1 if yarim else nk
    # dugum numarasi: kutup eksenlerinde tek dugum
    ph = np.pi*np.arange(npl)/nphi
    id_ = np.zeros((nr+1, ns+1, nk+1), int)
    ic = np.arange((nr+1)*(ns-1)*npl).reshape(nr+1, ns-1, npl)
    id_[:, 1:-1, :npl] = ic
    if not yarim: id_[:, 1:-1, nk] = ic[:, :, 0]
    m = ic.size; id_[:, 0, :] = (m+np.arange(nr+1))[:, None]; id_[:, -1, :] = (m+nr+1+np.arange(nr+1))[:, None]
    rr = N[:, 1:-1, 1][..., None]; zz = N[:, 1:-1, 0][..., None]
    X = np.vstack([np.c_[(rr*np.cos(ph)).ravel(), (rr*np.sin(ph)).ravel(), np.broadcast_to(zz, ic.shape).ravel()],
        np.c_[np.zeros((nr+1, 2)), N[:, 0, 0]], np.c_[np.zeros((nr+1, 2)), N[:, -1, 0]]])
    if yarim: X[np.abs(X[:, 1]) < 1e-9, 1] = 0
    cid = np.arange(nr*ns*nk).reshape(nr, ns, nk)
    # hucre merkezleri (yonlendirme icin yeterli)
    cc = np.zeros((cid.size, 3))
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1): cc += X[id_[a:nr+a, b:ns+b, c:nk+c].ravel()]/8
    def yuz(a, b, c, d, c0, c1):
        """dugum dizileri; normal c1'den c0'a donuk olacak bicimde sirala (Fluent kurali)"""
        F = np.c_[a.ravel(), b.ravel(), c.ravel(), d.ravel()]; c0 = c0.ravel(); c1 = np.broadcast_to(c1, a.shape).ravel()
        nrm = np.cross(X[F[:, 2]]-X[F[:, 0]], X[F[:, 3]]-X[F[:, 1]])
        yon = X[F].mean(1)-cc[c0]
        ters = (nrm*yon).sum(1) > 0; F[ters] = F[ters][:, ::-1]
        return F, np.c_[c0+1, c1+1]
    I = id_; ic_, bol = [], {}
    j = lambda k: yuz(I[k, :-1, :-1], I[k, 1:, :-1], I[k, 1:, 1:], I[k, :-1, 1:], cid[max(k-1, 0)], cid[k] if 0 < k < nr else -1)
    for k in range(1, nr): ic_.append(j(k))
    bol[4] = [j(0)]
    F, c = j(nr); ar = np.radians(aci)
    ust = (X[F].mean(1)-[0, 0, L/2])@[np.sin(ar), 0, np.cos(ar)] < -1e-6
    bol[5] = [(F[ust], c[ust])]; bol[7] = [(F[~ust], c[~ust])]
    for s in range(1, ns): ic_.append(yuz(I[:-1, s, :-1], I[1:, s, :-1], I[1:, s, 1:], I[:-1, s, 1:], cid[:, s-1], cid[:, s]))
    f = lambda k, a, b: yuz(I[:-1, :-1, k], I[1:, :-1, k], I[1:, 1:, k], I[:-1, 1:, k], a, b)
    for k in range(1, nk): ic_.append(f(k, cid[:, :, k-1], cid[:, :, k]))
    if yarim: bol[6] = [f(0, cid[:, :, 0], -1), f(nk, cid[:, :, -1], -1)]
    else: ic_.append(f(0, cid[:, :, nk-1], cid[:, :, 0]))
    bol = {3: ic_, **bol}
    nc = cid.size; tip = np.full((nr, ns, nk), 4); tip[:, 0] = 6; tip[:, -1] = 6
    nf = sum(len(a[0]) for v in bol.values() for a in v)
    with open(dosya, 'w', newline='\n') as g:
        g.write(f'(0 "govde")\n(2 3)\n(10 (0 1 {len(X):x} 0 3))\n(12 (0 1 {nc:x} 0))\n(13 (0 1 {nf:x} 0))\n(10 (1 1 {len(X):x} 1 3)(\n')
        np.savetxt(g, X, fmt='%.10e'); g.write('))\n')
        g.write(f'(12 (2 1 {nc:x} 1 0)(\n'); g.write('\n'.join(map(str, tip.ravel()))); g.write('\n))\n')
        s = 1
        for z, v in bol.items():
            F = np.vstack([a[0] for a in v])+1; c = np.vstack([a[1] for a in v])
            bt = {3: 2, 4: 3, 5: 0xa, 6: 7, 7: 5}[z]
            g.write(f'(13 ({z:x} {s:x} {s+len(F)-1:x} {bt:x} 0)(\n'); s += len(F)
            # yinelenen dugum -> ucgen
            ucg = np.zeros(len(F), bool)
            for a, b in ((0, 1), (1, 2), (2, 3), (3, 0)): ucg |= F[:, a] == F[:, b]
            sat = []
            for q4, cc_, u in zip(F.tolist(), c.tolist(), ucg.tolist()):
                if u:
                    q4 = [q4[i] for i in range(4) if q4[i] != q4[i-1]]; sat.append('3 %x %x %x %x %x' % (*q4, *cc_))
                else: sat.append('4 %x %x %x %x %x %x' % (*q4, *cc_))
            g.write('\n'.join(sat)); g.write('\n))\n')
        for z, t, a in ((2, 'fluid', 'akiskan'), (3, 'interior', 'ic'), (4, 'wall', 'govde'), (5, 'velocity-inlet', 'giris'), (7, 'pressure-outlet', 'cikis'), (6, 'symmetry', 'simetri')):
            if z in bol or z == 2: g.write(f'(45 ({z} {t} {a})())\n')
    print(f'{dosya}: {nc} hucre, {len(X)} dugum, buyume {q:.4f}, {tur}, Nphi={nk}, Ns={ns}, Nr={nr}, ilk={h}')

if __name__ == '__main__':
    a = sys.argv
    uret(a[1], a[2], int(a[3]), int(a[4]), int(a[5]), float(a[6]), float(a[7]) if len(a) > 7 else 90., float(a[8]) if len(a) > 8 else 400.)
