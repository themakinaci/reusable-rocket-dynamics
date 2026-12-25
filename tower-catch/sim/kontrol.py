"""Kule yakalama: elle cozumun sayisal denetimi. Yalniz numpy gerekir.
Isaret: y yakalama duzeyinden yukseklik, v asagi yonlu hiz."""
import numpy as np
from math import sqrt, log, exp, sin, pi
g = 9.81

def rk4(f, s, dt):
    a = f(s); b = f(s + dt/2*a); c = f(s + dt/2*b); d = f(s + dt*c)
    return s + dt/6*(a + 2*b + 2*c + d)

def en_kisa(m0, Tm, c, v0, h):
    """Degisken kutle: serbest dusus + tam itki. t_s ikiye bolme ile; kapali bicim."""
    def yanma(vi):                      # hiz sifirlanana kadar sure ve yol
        r = Tm/c
        F = lambda t: vi + g*t + c*np.log(1 - r*t/m0)
        a, b = 0.0, (1 - 1e-12)*m0/r        # logaritma tanim araligi
        for _ in range(200):
            o = (a + b)/2
            a, b = (o, b) if F(o) > 0 else (a, o)
        t = (a + b)/2; x = 1 - r*t/m0
        yol = vi*t + g*t*t/2 + c*(-(m0/r))*((x*log(x) - x) + 1)
        return t, yol
    a, b = 0.0, 200.0
    if yanma(v0)[1] > h: return None
    assert v0*b + g*b*b/2 > h
    for _ in range(200):
        ts = (a + b)/2
        top = v0*ts + g*ts*ts/2 + yanma(v0 + g*ts)[1]
        a, b = (ts, b) if top < h else (a, ts)
    tb = yanma(v0 + g*ts)[0]
    return ts, tb, ts + tb, m0*exp(-(v0 + g*(ts + tb))/c)

def profil(m0, c, v0, u, dt):
    """Verilen ozgul itki u(t) dizisi icin (sabit adim): yol, W, m_son."""
    s = np.array([0.0, v0, m0, 0.0])
    for ui in u:
        f = lambda s: np.array([s[1], g - ui, -s[2]*ui/c, s[2]*ui*s[1]])
        s = rk4(f, s, dt)
    return s

def temas(m, k, v, th=0.0, tr=0.0, dt=5e-4, sure=None):
    """Kol = sonumsuz yay. th: temastan sonra kalan itki orani; tr: itkiyi mg'den sifira indirme suresi."""
    w = sqrt(k/m); sure = sure or tr + 2*2*pi/w
    s = np.array([0.0, v]); en = 0; t = 0.0
    while t < sure:
        def f(s, tt): 
            q = th if tr == 0 else max(0.0, 1 - tt/tr)
            return np.array([s[1], g*(1 - q) - k/m*s[0]])
        a=f(s,t); b=f(s+dt/2*a,t+dt/2); cc=f(s+dt/2*b,t+dt/2); d=f(s+dt*cc,t+dt)
        s = s + dt/6*(a+2*b+2*cc+d); t += dt; en = max(en, s[0])
    return k*en

if __name__ == "__main__":
    print("1) Is ve yakit: rastgele itki profilleri (m0 = 126 t, c = 3210 m/s, v0 = 60 m/s)")
    rng = np.random.default_rng(0); m0, c, v0, n, dt = 126e3, 3210.0, 60.0, 4000, 0
    enk = 9; ust = 0; dv = 0; fark = 9e9; say = 0
    A = 2*g*1.0; Tm = A*m0
    while say < 300:
        tf = rng.uniform(6.2, 25); t = np.linspace(0, tf, 401); 
        # rastgele u(t), 8 parca; hiz sonda sifir olacak bicimde olcekle
        p = rng.uniform(0.2, 1, 8); u = np.repeat(p, 50); u *= (v0 + g*tf)/(u.mean()*tf)
        dt = tf/400; v = v0 + np.concatenate([[0], np.cumsum((g - u)*dt)])
        m = m0*np.exp(-np.concatenate([[0], np.cumsum(u*dt)])/c)
        if (u > Tm/m[:-1]).any() or v.min() < -1e-9: continue
        h = np.sum((v[1:] + v[:-1])/2)*dt; E = m0*(v0**2/2 + g*h)
        s = profil(m0, c, v0, u, dt); W = s[3]; ms = s[2]
        enk = min(enk, W/E); ust = max(ust, W/E)
        assert (ms/m0)*E - 1 <= W <= E + 1
        dv = max(dv, abs(c*log(m0/ms) - (v0 + g*tf)))
        opt = en_kisa(m0, Tm, c, v0, h); fark = min(fark, tf - opt[2]); say += 1
    print("   300 profil: |W|/E0 araligi %.4f-%.4f; Dv esitligi en buyuk hata %.1e m/s; t_f - t_min en kucuk %.4f s" % (enk, ust, dv, fark))
    assert fark > 0

    print("2) En kisa inis, kart degerleri (A = 2g, v0 = 60.3)")
    v0 = 60.3; hb = v0**2/(2*g); print("   sabit kutle: h_b = %.1f m, sure %.2f s, |W| = %.0f MJ (m = 100 t)" % (hb, v0/g, 1e5*(v0**2/2 + g*hb)/1e6))
    print("3) Gecikme ve itki eksigi, yakalama duzeyine varis hizi (A = 2g)")
    A = 2*g
    for d in (0.01, 0.05, 0.1, 0.5):
        vk = sqrt(A*d*(2*v0 + g*d))
        vi = v0 + g*d; hh = hb - v0*d - g*d*d/2; vs = sqrt(vi**2 - 2*(A - g)*hh)
        assert abs(vk - vs) < 1e-9; print("   gecikme %.2f s -> %.2f m/s" % (d, vk))
    for e in (0.001, 0.01, 0.05): print("   itki eksigi %%%.1f -> %.2f m/s" % (100*e, sqrt(2*e*A*hb)))

    ds = 60.3/g*(sqrt(A/(A - g)) - 1); print("   gecikme siniri %.2f s, atesleme olmazsa %.1f m/s" % (ds, 60.3*sqrt(A/(A - g))))
    h, u0, ha = 400.0, 60.0, 320.0; hbb = (u0**2 + 2*g*h)/(2*A); va = sqrt(u0**2 + 2*g*(h - ha))
    dm = (-va + sqrt(va*va + 2*g*(ha - hbb)))/g
    vd = va + g*dm; assert abs(vd**2 - 2*(A - g)*(ha - va*dm - g*dm*dm/2)) < 1e-6
    print("   pay: h_b = %.1f m, h_a = 320 m, v_a = %.1f m/s, en buyuk gecikme %.2f s" % (hbb, va, dm))
    print("4) Ayni baslangictan (h = 400 m, v0 = 60 m/s, m0 = 126 t, T_max = 2 m0 g, c = 3210 m/s) yavas inisin bedeli")
    m0, v0, h = 126e3, 60.0, 400.0; ts, tb, tm, ms = en_kisa(m0, 2*m0*g, c, v0, h)
    print("   en kisa: serbest dusus %.2f s + yakma %.2f s = %.2f s, yakit %.2f t" % (ts, tb, tm, (m0 - ms)/1e3))
    for tf in (12, 15, 18, 24): print("   t_f = %d s: yakit %.2f t (fazla %.2f t)" % (tf, m0*(1 - exp(-(v0 + g*tf)/c))/1e3, (ms - m0*exp(-(v0 + g*tf)/c))/1e3))

    print("5) Yakalama yuku N_max/(mg): formul ve ODE (m = 126 t)")
    m = 126e3
    for ds in (0.05, 0.1, 0.3):
        k = m*g/ds
        for v in (0.0, 0.5, 1.0):
            F = 1 + sqrt(1 + v*v/(g*ds)); N = temas(m, k, v)/(m*g); assert abs(F - N) < 1e-3
            print("   durgun cokme %.2f m, v = %.1f m/s: %.3f  (ODE %.3f)" % (ds, v, F, N))
    k = m*g/0.1; Tn = 2*pi*sqrt(m/k); print("   dogal periyot %.3f s" % Tn)
    for q in (0.0, 0.5):
        F = (1-q) + sqrt((1-q)**2 + 1/(g*0.1)); N = temas(m, k, 1.0, th=q)/(m*g); assert abs(F-N) < 1e-3
        print("   v = 1 m/s, kalan itki orani %.1f: %.3f (ODE %.3f)" % (q, F, N))
    for r in (0.25, 0.5, 1.0, 1.5, 3.3):
        F = 1 + abs(sin(pi*r))/(pi*r); N = temas(m, k, 0.0, tr=r*Tn)/(m*g); assert abs(F-N) < 2e-3
        print("   v = 0, itki %.2f periyotta kisilirsa: %.3f (ODE %.3f)" % (r, F, N))
    print("6) Itki/agirlik, m = 126 t, Raptor 3 deniz duzeyi 250 tf, en dusuk %40 (varsayim)")
    for j in (3, 2, 1): print("   %d motor: tam %.2f, en dusuk %.2f" % (j, j*250/126, 0.4*j*250/126))
    print("7) Zaman adimi (v = 1, cokme 0.1 m): N/(mg)", ["%.6f" % (temas(m, k, 1.0, dt=q)/(m*g)) for q in (1e-3, 5e-4, 2.5e-4)])
    print("8) Yukselme iceren inis: (6) bozulabilir (m0 = 126 t, c = 3210 m/s, T_max = 2 m0 g)")
    for hh, w0, sure in ((100.0, 0.0, 3.5), (400.0, 60.0, 6.5), (10.0, 0.0, 10.0)):
        m0, c = 126e3, 3210.0; Tm = 2*m0*g
        def itki(s, sure, T, n=4000):
            f = lambda s: np.array([-s[1], g - T/s[2], -T/c, T*s[1]])
            for _ in range(n): s = rk4(f, s, sure/n)
            return s
        s = itki(np.array([hh, w0, m0, 0.0]), sure, Tm); yp = s[0] + s[1]**2/(2*g)
        ts, tb, _, _ = en_kisa(s[2], Tm, c, 0.0, yp); s = itki(s, -s[1]/g + ts, 0.0); s = itki(s, tb, Tm)
        e0 = w0**2/2 + g*hh; assert abs(s[0]) < 1e-3 and abs(s[1]) < 1e-3
        print("   h = %.0f, v0 = %.0f, %.1f s tam itki: -W = %.2f MJ, m_f e0 = %.2f, m0 e0 = %.2f" % (hh, w0, sure, s[3]/1e6, s[2]*e0/1e6, m0*e0/1e6))
    m0, c, v0 = 126e3, 3210.0, 60.0; Tm = 2*m0*g; mu = lambda s: m0*exp(-(v0 + g*s)/c)
    yamuk = lambda y, x: float(((y[1:] + y[:-1])*np.diff(x)).sum()/2)
    H = lambda s: yamuk(np.minimum(v0 + g*(t := np.linspace(0, s, 20001)), c*np.log(1 + Tm*(s - t)/(c*mu(s))) - g*(s - t)), t)
    hs = [H(s) for s in np.linspace(0.05, 40, 400)]; assert min(np.diff(hs)) > 0
    tm = en_kisa(m0, Tm, c, v0, 400.0)[2]; print("9) Teorem 4: H kesin artan; H(t*) = %.3f m (beklenen 400)" % H(tm)); assert abs(H(tm) - 400) < 1e-2
    print("BUTUN DENETIMLER GECTI")
