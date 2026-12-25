"""M3: kollara oturma. numpy, scipy. Butun kuvvetler geminin agirligina, yer degistirmeler 1 m'ye gore; y asagi arti.
Dusey denklem: y'' = g (1 - th(t)) - N/m. th: son motorun itkisi / agirlik, N: kollarin toplam kuvveti (yalniz yukari iter, N >= 0).
Baglanti yasalari (N/m, 1/s^2 ve 1/s cinsinden sabitlerle; e: cokme = y - yt):
  "kv": k1 e + c e'                     (yay ve sonumleyici yan yana; v hiziyla temasta kuvvet birden c v olur, bu sicrama yasanin kendi kusurudur)
  "zener": k1 e + k2 (e - q), q' = (k2/c)(e - q)   (yanina sonumleyicili ikinci yay: hizli yukte sert, yavas yukte yumusak)"""
import numpy as np
G = 9.81

def benzet(yasa, k1, k2, c, yt, y0, v0, th, t, alt=3, sekme=True):
    """t: esit aralikli zamanlar; th(z): itki orani. Parametreler sayi ya da ayni boyda dizi olabilir (yigin). RK4. Doner: y, v, N/(m g), her biri zaman x yigin."""
    k1, k2, c, yt, y0, v0 = np.broadcast_arrays(*(np.atleast_1d(np.asarray(a, float)) for a in (k1, k2, c, yt, y0, v0))); h = (t[1] - t[0])/alt; s = np.array([y0, v0, 0*y0]); Y = np.zeros((len(t), 3, len(y0)))
    def kuvvet(s):
        e = s[0] - yt; f = k1*e + (c*s[1] if yasa == "kv" else k2*(e - s[2])); return np.where((e > 0) | ((e == 0) & (s[1] > 0)), np.maximum(f, 0), 0.) if sekme else f
    def tur(z, s):
        e = s[0] - yt; return np.array([s[1], G*(1 - th(z)) - kuvvet(s), 0*e if yasa == "kv" else k2/c*(np.maximum(e, 0) - s[2] if sekme else e - s[2])])
    for i, z in enumerate(t):
        Y[i] = s[0], s[1], kuvvet(s)/G
        for j in range(alt):
            a = z + j*h; q1 = tur(a, s); q2 = tur(a + h/2, s + h/2*q1); q3 = tur(a + h/2, s + h/2*q2); q4 = tur(a + h, s + h*q3); s = s + h/6*(q1 + 2*q2 + 2*q3 + q4)
    return Y.transpose(1, 0, 2)

def iki_pim(m, k, c, I, l, b, d, v, w, T_, t, alt=8, x_kac=0.):
    """Iki pim (yarim aralik b, kutle merkezinin l ustunde), her birinde yay k/2 ve sonum c/2 (yalniz iter). x_kac: kutle merkezinin pim ortasindan yatay kacikligi, w: baslangic donmesi, d: iki rayin yukseklik farki.
    Kucuk aci. Durum: dusey cokme y, hiz, aci a, donme. T_(t): itki (N). Doner: y, a, F1, F2."""
    h = (t[1] - t[0])/alt; s = np.array([0., v, 0., w]); Y = np.zeros((len(t), 4))
    def F(s):
        o = []
        for i, sg in ((0, 1), (1, -1)):
            r = sg*b - x_kac; e = s[0] + r*s[2] - (d if i else 0.); f = k/2*e + c/2*(s[1] + r*s[3]); o.append(max(f, 0.) if e > 0 else 0.)
        return o
    def tur(z, s):
        f1, f2 = F(s); N = f1 + f2; return np.array([s[1], G - (N + T_(z))/m, s[3], (-(b - x_kac)*f1 + (b + x_kac)*f2 - N*l*s[2])/I])
    for i, z in enumerate(t):
        Y[i] = s[0], s[2], *F(s)
        for j in range(alt):
            a = z + j*h; q1 = tur(a, s); q2 = tur(a + h/2, s + h/2*q1); q3 = tur(a + h/2, s + h/2*q2); q4 = tur(a + h, s + h*q3); s = s + h/6*(q1 + 2*q2 + 2*q3 + q4)
    return Y.T
