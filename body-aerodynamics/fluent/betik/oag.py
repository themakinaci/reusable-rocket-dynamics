"""2 boyutlu O-agi uretir ve Fluent .msh (ASCII) yazar.
Kullanim: python oag.py cikti.msh D Rdis Ntheta Nr ilk_kalinlik
Bolgeler: 2 akiskan, 3 ic yuz, 4 silindir (duvar), 5 giris (x<0 yarisi), 6 cikis (x>0 yarisi)
"""
import sys, numpy as np

def oran(L, h, n):
    """h(1+q+...+q^(n-1)) = L denklemini q icin ikiye bolmeyle cozer."""
    a, b = 1.0 + 1e-10, 3.0
    for _ in range(200):
        q = 0.5*(a+b)
        if h*(q**n-1)/(q-1) > L: b = q
        else: a = q
    return q

def yaz(dosya, D, Rd, nt, nr, h):
    assert nt % 4 == 0
    q = oran(Rd-D/2, h, nr)
    r = D/2 + h*(q**np.arange(nr+1)-1)/(q-1); r[-1] = Rd
    t = 2*np.pi*np.arange(nt)/nt
    X = np.outer(r, np.cos(t)); Y = np.outer(r, np.sin(t))
    nd = lambda j, i: j*nt + (i % nt) + 1
    hc = lambda j, i: j*nt + (i % nt) + 1
    I = np.arange(nt)
    # c0, n0->n1 yonunun sagindaki hucre
    cev = lambda j: np.c_[nd(j, I+1), nd(j, I)]
    ic = [np.c_[cev(j), hc(j, I), hc(j-1, I)] for j in range(1, nr)]
    for j in range(nr):
        ic.append(np.c_[nd(j, I), nd(j+1, I), hc(j, I), hc(j, I-1)])
    ic = np.vstack(ic)
    duvar = np.c_[cev(0), hc(0, I), 0*I]
    dis = np.c_[nd(nr, I), nd(nr, I+1), hc(nr-1, I), 0*I]
    giris = np.cos(2*np.pi*(I+0.5)/nt) < 0
    nn, nc = (nr+1)*nt, nr*nt
    nf = len(ic) + 2*nt
    with open(dosya, 'w', newline='\n') as f:
        f.write('(0 "O-agi")\n(2 2)\n')
        f.write(f'(10 (0 1 {nn:x} 0 2))\n(12 (0 1 {nc:x} 0))\n(13 (0 1 {nf:x} 0))\n')
        f.write(f'(10 (1 1 {nn:x} 1 2)(\n')
        np.savetxt(f, np.c_[X.ravel(), Y.ravel()], fmt='%.12e'); f.write('))\n')
        f.write(f'(12 (2 1 {nc:x} 1 3))\n')
        s = 1
        for z, tip, d in ((3, 2, ic), (4, 3, duvar), (5, 0xa, dis[giris]), (6, 5, dis[~giris])):
            f.write(f'(13 ({z:x} {s:x} {s+len(d)-1:x} {tip:x} 2)(\n')
            np.savetxt(f, d, fmt='%x'); f.write('))\n'); s += len(d)
        for z, tip, ad in ((2, 'fluid', 'akiskan'), (3, 'interior', 'ic'), (4, 'wall', 'silindir'),
                           (5, 'velocity-inlet', 'giris'), (6, 'pressure-outlet', 'cikis')):
            f.write(f'(45 ({z} {tip} {ad})())\n')
    print(f'{dosya}: {nc} hucre, Nt={nt}, Nr={nr}, ilk={h:g}, buyume={q:.4f}, dis={Rd/D:g}D')

if __name__ == '__main__':
    a = sys.argv
    yaz(a[1], float(a[2]), float(a[3]), int(a[4]), int(a[5]), float(a[6]))
