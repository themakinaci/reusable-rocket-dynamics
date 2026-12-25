"""M1: Starship'in son 7 saniyesi, dusey hareket. Yalniz numpy.
h: yakalama duzeyinden yukseklik (m), v: asagi hiz (m/s), m: kutle (kg), T1, T2: iki motorun itkisi (N)."""
import numpy as np
G, RHO, CDA, C = 9.81, 1.2, 63.6, 3210.0       # CDA: 9 m capli daire, C_d = 1 (varsayim)
TM = 250e3*G                                    # bir motorun tam itkisi

def inis(a_ref, h0, v0, m0, *, theta=.25, vc=1.65, hb=1., K=2., tau=.2, tau_k=.1, em=0., eT=0., eh=0., ev=0., sh=0.,
         om=1., L=.2, kay=2., a_ilk=2.76, ariza=None, gec=.3, yeniden=True, pay=.8, dt=.005, tmax=25., tohum=0, iz=False):
    """a_ref: secilen yavaslama. Hedef egri: v_h(h)^2 = vc^2 + 2 a_ref s(h); s, h - hb - kay*L'nin L m genislikte yumusatilmis pozitif kismi.
    L ve kose butun a_ref'lerde aynidir. a_ilk: iki motorun baslangic itkisini veren yavaslama (3 -> 2 ani, butun a_ref'lerde ayni).
    Kestirici: hiz olcumu (sabit hata ev) ile gurultulu yukseklik olcumu (sabit eh, beyaz sh, 50 Hz) om bant genisligiyle birlestirilir.
    em, eT: kutle ve itki hatasi. tau: itki, tau_k: sonme zaman sabiti. ariza: bir motorun durdugu an (s), gec: fark edilme suresi.
    yeniden: ariza anlasilinca a_ref, tek motorun saglayabilecegi yavaslamanin 'pay' katina (gerekiyorsa daha fazlasina) cekilir."""
    v_ = [np.array(x, float) for x in np.broadcast_arrays(*np.atleast_1d(a_ref, h0, v0, m0, theta, tau, em, eT, eh, ev, np.inf if ariza is None else ariza))]
    a, h, v, m, theta, tau, em, eT, eh, ev, ta = v_; m1 = m.copy(); g_ = np.random.default_rng(tohum); hv = h + eh; b = 0*h; hm = h + eh
    T1 = np.clip(m*(G + a_ilk)/2, theta*TM, TM); T2 = T1.copy(); bitti = np.zeros(h.shape, bool); tek = bitti.copy(); plan = bitti.copy()
    o = {k: np.full(h.shape, np.nan) for k in ("t", "v", "yakit", "tek")}; kayit = []; n50 = max(1, round(.02/dt))
    for i in range(int(tmax/dt)):
        t = i*dt
        if i % n50 == 0: hm = h + eh + (sh*g_.normal(size=h.shape) if sh else 0)
        vk = v + ev - b; e = hm - hv; hv = hv + dt*(-vk + 1.4*om*e); b = b + dt*om**2*e
        durdu = t >= ta; bilir = t >= ta + gec
        if yeniden:
            yp = bilir & ~plan & ~bitti; tav = pay*(TM/m - G); ger = (vk**2 - vc**2)/(2*np.maximum(hv - hb - kay*L, .1)); a = np.where(yp & (a > tav), np.maximum(tav, np.minimum(ger, a)), a); plan |= yp
        q = (hv - hb)/L - kay; s = L*np.logaddexp(0, q); vh = np.sqrt(vc**2 + 2*a*s)
        kom = m*(1 + em)*(G + a/(1 + np.exp(-np.clip(q, -40, 40)))*vk/vh + K*(vk - vh))
        kap = ~tek & ~durdu & ~bitti & ((vk < 1.1*vc) | (hv < hb)); o["tek"][kap] = t; tek |= kap   # planli 2 -> 1
        n1 = tek | bilir
        k1 = np.clip(np.where(n1, kom, kom/2), theta*TM, TM); k2 = np.where(tek | durdu, 0., k1)
        y1 = T1 + (k1 - T1)*(1 - np.exp(-dt/tau)); y2 = T2 + (k2 - T2)*(1 - np.exp(-dt/np.where(tek | durdu, tau_k, tau)))
        F = (T1 + T2 + y1 + y2)/2*(1 + eT); mo = m - F*dt/C/2; vo = v + (G - F/mo)*dt/2; ac = G - (F + .5*RHO*CDA*vo*np.abs(vo))/mo
        hy = h - v*dt - .5*ac*dt*dt; vy = v + ac*dt; my = m - F*dt/C
        deg = (hy <= 0) & ~bitti
        if deg.any():
            D = np.sqrt(np.maximum(v**2 + 2*ac*h, 0)); s_ = np.clip(2*h/np.where(v + D > 0, v + D, 1), 0, dt)
            o["t"][deg] = (t + s_)[deg]; o["v"][deg] = (v + ac*s_)[deg]; o["yakit"][deg] = (m1 - m + F*s_/C)[deg]
        bitti |= deg; h, v, m = np.where(bitti, 0, hy), np.where(bitti, 0, vy), np.where(bitti, m, my); T1, T2 = y1, y2
        if iz: kayit.append((t + dt, h.copy(), v.copy(), T1 + T2))
        if bitti.all(): break
    o["iz"] = kayit; return o

def en_kisa(h0, v0, m0, T):
    """Hava direncsiz: serbest dusus + tam itki, degisken kutle. Donus: sure, yakit, dusus suresi."""
    k = T/C
    def fren(ts):
        v1 = v0 + G*ts; h1 = h0 - v0*ts - .5*G*ts*ts; lo, hi = 0., .6*m0/k
        for _ in range(80): tb = (lo + hi)/2; lo, hi = (tb, hi) if v1 + G*tb + C*np.log1p(-k*tb/m0) > 0 else (lo, tb)
        x = 1 - k*tb/m0; return h1 - (v1*tb + .5*G*tb*tb - (m0/k)*C*(x*np.log(x) - x + 1)), tb
    lo, hi = 0., np.sqrt(2*h0/G)
    for _ in range(80): ts = (lo + hi)/2; lo, hi = (ts, hi) if fren(ts)[0] > 0 else (lo, ts)
    tb = fren(ts)[1]; return ts + tb, k*tb, ts

def ackapa(h, v, m, T, dt):
    """en_kisa'nin adim adim denetimi: ayni kural, sayisal integral. Donus: sure, son yukseklik, yakit."""
    ts, m1, t = en_kisa(h, v, m, T)[2], m, 0.
    while True:
        F = T*np.clip((t + dt - ts)/dt, 0, 1); ac = G - F/(m - F*dt/C/2); d = dt if v + ac*dt > 0 else -v/ac
        h -= v*d + .5*ac*d*d; v += ac*d; m -= F*d/C; t += d
        if d < dt: return t, h, m1 - m
