"""Düşey ve düzlemsel iniş: yörünge izleme, motor arızası ve yedek motor.

MATLAB betiklerinden ayrı yazılmış çözücü. Çok sayıda inişi birlikte, dördüncü
derece Runge–Kutta ile çözer. Ateşleme, arıza, yedeğin açılması ve planın evre
değişimi adım sınırlarına tam oturur; yere değme anı son adımın içinde doğrusal
aradeğerleme ile bulunur.

Eksenler: x yatay, y yukarı. Zaman, geminin h_a yüksekliğine vardığı anda başlar.
"""

import numpy as np

g, h0, v0 = 9.81, 400.0, 60.0            # m/s^2, m, m/s
E0 = v0**2 + 2 * g * h0                  # m^2/s^2
ACI_ENB = np.radians(15)                 # izin verilen en büyük eğim


class Plan:
    """alfa g sabit itkiye göre çizilen düşey plan: 0.5 m'de 0.5 m/s, sonra 0.5 m/s iniş."""

    def __init__(self, alfa=1.5):
        self.h_a = E0 / (2 * np.asarray(alfa, float) * g)
        self.v_a = np.sqrt(v0**2 + 2 * g * (h0 - self.h_a))
        self.a_d = (self.v_a**2 - 0.25) / (2 * (self.h_a - 0.5))
        self.t_p = (self.v_a - 0.5) / self.a_d


def yatay_plan(s, T, x_b, v_b):
    """Beşinci derece yatay plan: başta x_b, v_b, ivme 0; sonda (s = 1) hepsi 0."""
    x = x_b * (1 - 10 * s**3 + 15 * s**4 - 6 * s**5) + v_b * T * (s - 6 * s**3 + 8 * s**4 - 3 * s**5)
    v = x_b * (-30 * s**2 + 60 * s**3 - 30 * s**4) / T + v_b * (1 - 18 * s**2 + 32 * s**3 - 15 * s**4)
    a = x_b * (-60 * s + 180 * s**2 - 120 * s**3) / T**2 + v_b * (-36 * s + 96 * s**2 - 60 * s**3) / T
    return x, v, a


def inis(n=1, yasa="PI", A=2.0, N=3, alfa=1.5, w=1.5, Ki=0.2, gecikme=0.0, tau=0.1, tau_th=0.5, k=1.0,
         a_r=0.0, x0=0.0, vx0=0.0, b_x=0.0, b_y=0.0, t_a=np.inf, d_y=np.inf, x_b=None, v_b=None,
         erken=0.0, dt=2.5e-3, kayit=0):
    """n iniş. Her girdi tek sayı ya da n uzunluğunda dizi olabilir.

    yasa: G (yüksekliğe bağlı hız), P ya da PI (planı izler). A: bütün motorlarla en büyük
    itki ivmesi (g). t_a: arıza anı, d_y: arızadan yedeğin açılmasına kadar geçen süre (s).
    x_b, v_b: yatay planın başlangıcı; verilmezse ölçülen durum (x0 + b_x, vx0).
    erken: yatay planın düşey plandan ne kadar önce bittiği (s).
    kayit > 0 ise her kayit adımda bir (t, x, y, vx, vy, u, eğim) saklanır.
    Dönen: v (aşağı), x, yatay hız, eğim (derece), süre; varmayan inişte NaN.
    """
    def yay(q):
        return np.broadcast_to(np.asarray(q, float), (n,)).copy()
    A, alfa, w, Ki, gecikme, tau, tau_th, k, a_r, x0, vx0, b_x, b_y, t_a, d_y, erken = map(
        yay, (A, alfa, w, Ki if yasa == "PI" else 0, gecikme, tau, tau_th, k, a_r, x0, vx0, b_x, b_y, t_a, d_y, erken))
    x_b = x0 + b_x if x_b is None else yay(x_b)
    v_b = vx0 if v_b is None else yay(v_b)
    p, A = Plan(alfa), A * g
    Kp, Kd, t_x = w**2, np.sqrt(2) * w, p.t_p - erken

    def f(t, S, ariza, yedek, acik, son, son_x):
        x, y, vx, vy, um, us, th, Ix, Iy = S           # um: her ana motorun, us: yedeğin itki ivmesi
        calisan = N - ariza + yedek
        sinir = A * calisan / N
        if yasa == "G":
            u, aci, dur = vy**2 / (2 * np.maximum(y, 1e-7)) + g, 0 * x, np.ones(n, bool)
            ex = ey = 0 * x
        else:
            xp, vxp, axp = yatay_plan(np.where(son_x, 1.0, np.minimum(t / t_x, 1.0)), t_x, x_b, v_b)
            yp = np.where(son, 0.5 - 0.5 * (t - p.t_p), p.h_a - p.v_a * t + p.a_d * t**2 / 2)
            vyp = np.where(son, -0.5, -p.v_a + p.a_d * t)
            ex, ey = x + b_x - xp, y + b_y - yp
            ax = axp - Kp * ex - Kd * (vx - vxp) - Ki * Ix
            ay = np.where(son, 0, p.a_d) - Kp * ey - Kd * (vy - vyp) - Ki * Iy + g
            ham = np.arctan2(ax, np.maximum(ay, 0))
            aci = np.clip(ham, -ACI_ENB, ACI_ENB)      # önce eğim, sonra düşey isteği karşılayan itki
            u = np.maximum(ay, 0) / np.cos(aci)
            dur = (u > sinir) | (ay < 0) | (np.abs(ham) > ACI_ENB) | ~acik    # komut sınırdayken integral durur
        komut = np.where(acik, np.minimum(u, sinir), 0) / calisan
        top = k * (um * (N - ariza) + us)
        return np.array([vx, vy, top * np.sin(th) + a_r, top * np.cos(th) - g, (komut - um) / tau,
                         np.where(yedek > 0, (komut - us) / tau, 0), (np.where(acik, aci, 0) - th) / tau_th,
                         np.where(dur, 0, ex), np.where(dur, 0, ey)])

    S = np.zeros((9, n))
    S[:4] = x0, p.h_a, vx0, -p.v_a
    R, ucan, iz = np.full((5, n), np.nan), np.ones(n, bool), []
    sinirlar = np.sort(np.minimum([0 * x0, gecikme, t_a, t_a + d_y, t_x, p.t_p, 0 * x0 + 40], 40), axis=0)
    no = 0
    with np.errstate(divide="ignore", invalid="ignore", over="ignore"):
        for bas, bit in zip(sinirlar, sinirlar[1:]):
            if not ucan.any():
                break
            orta, M = (bas + bit) / 2, int(np.ceil((bit - bas)[ucan].max() / dt))
            z = ((orta >= t_a) * 1.0, (orta >= t_a + d_y) * 1.0, orta >= gecikme, orta >= p.t_p, orta >= t_x)
            H = (bit - bas) / max(M, 1)
            for j in range(M):
                t = bas + j * H
                if kayit and no % kayit == 0:
                    iz.append(np.where(ucan, [t, *S[:4], k * (S[4] * (N - z[0]) + S[5]), S[6]], np.nan))
                no += 1
                k1 = f(t, S, *z); k2 = f(t + H / 2, S + H / 2 * k1, *z)
                k3 = f(t + H / 2, S + H / 2 * k2, *z); k4 = f(t + H, S + H * k3, *z)
                Y = S + H / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
                vardi = ucan & (Y[1] <= 0)
                if vardi.any():
                    q = S[1] / (S[1] - Y[1])
                    o = S + q * (Y - S)
                    R[:, vardi] = np.array([-o[3], o[0], o[2], np.degrees(o[6]), t + q * H])[:, vardi]
                    ucan &= ~vardi
                if yasa == "G":                       # havada duran gemi: eşdeğer varış hızı
                    durdu = ucan & (Y[3] >= 0)
                    R[0, durdu] = np.sqrt(2 * g * np.maximum(Y[1], 0))[durdu]
                    R[1:, durdu] = np.array([Y[0], Y[2], np.degrees(Y[6]), t + H])[:, durdu]
                    ucan &= ~durdu
                S = np.where(ucan, Y, S)
                if not ucan.any():
                    break
    return (R, np.array(iz)) if kayit else R


def olcutler(R):
    """Düşey hız <= 2 m/s, |x| <= 5 m, |yatay hız| <= 1 m/s, |eğim| <= 3 derece."""
    return np.array([R[0] <= 2, np.abs(R[1]) <= 5, np.abs(R[2]) <= 1, np.abs(R[3]) <= 3])


def girdi_uret(n, tohum):
    """Örnek dağılımlar (araç verisi değildir)."""
    r = np.random.default_rng(tohum)
    return dict(gecikme=r.uniform(0, 0.5, n), tau=r.uniform(0.05, 0.3, n), tau_th=r.uniform(0.3, 0.7, n),
                k=r.normal(1, 0.02, n), a_r=r.normal(0, 0.3, n), x0=r.normal(50, 10, n), vx0=r.normal(0, 1, n),
                b_x=r.normal(0, 0.5, n), b_y=r.normal(0, 0.2, n), t_a=r.uniform(0, Plan().t_p, n))
