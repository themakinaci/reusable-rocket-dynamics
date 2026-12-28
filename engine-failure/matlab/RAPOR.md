# Düşey ve düzlemsel inişte yörünge izleme ve motor arızası

## Özet

1. LQR kazançları $K_p=w^2$, $K_d=\sqrt2 w$ elle türetildi. Tepki süresi olan motorda P için koşul $w\tau\lt \sqrt2$, PI için ayrıca $K_i\lt kK_p(K_d-\tau K_p)$. $K_i=0.2$ ile w = 0.5 bu koşulu sağlamaz.
2. Kusursuz motorda P, planı 7e-12 m içinde izler.
3. İtki yüzde 4 eksik, gecikme 0.25 s iken (alfa = 1.7) G yere 10.6 m/s ile, P (w = 1.5) 0.81 m/s ile varır. Hafif koşulda ise G daha yavaş ve daha çabuk iner. PI, varış hızında P'ye belirgin üstünlük sağlamaz.
4. Düşeyde tek motor arızasından sonra her yükseklikte tam durmak ancak $A(N-1)/N\ge\alpha g$ ise mümkündür. A = 2g ve N = 3 yetmez; arıza h_a'da olursa varış hızı motorlar anında tepki verse bile 35.7 m/s (alfa = 1.5).
5. Planlanabilen en küçük alfa 1.4587. N = 3 için gereken en küçük A bu alfada 2.188g, alfa = 1.5'te 2.25g. A = 2g ancak N = 4 ya da daha çok motorla yeter.
6. A = 2g, N = 3 ve tau = 0 iken geminin tam durabilmesi için yedek motor, alfa = 1.5 ve arıza h_a'da iken en geç 5.53 s sonra, 7.8 m'de iken 0.78 s sonra açılmalıdır.
7. Düzlemsel inişte 50 m'lik yatay sapma, motorlar anında tepki verirken (tau = 0) gereken itkiyi yalnız yüzde 0.79 artırır: N = 3 için 2.269g. 15 derece sınırıyla planlanabilen en büyük sapma 106.4 m'dir.
8. Rastgele inişlerde (düşey öncelik kuralı, PI) dört ölçütü birlikte sağlayan oran: A = 2g arızasız yüzde 48.6, arızalı 2.5; A = 2.5g arızalı 46.9. Düşey öncelik kuralı varmayan iniş bırakmaz, ama birlikte başarıyı yükseltmez.
9. 166 sınamadan 0 tanesi tutmadı. Dağılımlar örnektir, araç verisi değildir.

## Ortak model

$g=9.81$ m/s², y yukarı, x yatay. Hava direnci yok, kütle sabit. İtki ivmesi $u=T/m$. Düşüş y = 400 m ve 60 m/s aşağı hızla başlar; $E_0=60^2+2g\cdot400=$ 11448 m²/s². N özdeş motorun her biri en çok A/N verir. Arızalanan motorun itkisi bir anda sıfırlanır, komut kalan motorlara eşit bölünür. Zaman, geminin $h_a=E_0/(2\alpha g)$ yüksekliğine vardığı anda başlar; 400 m'den oraya düşüş alfa = 1.5'te 0.181 s, alfa = 1.7'de 0.883 s sürer.

Eşdeğer varış hızı, yere varan gemide düşey hız, y > 0'da duran gemide $\sqrt{2gy}$'dir.

Çözücüler: `coz.m` (ode45, bağıl hata sınırı 1e-9, evre sınırları ve bitiş olayla), `toplu.m` (vektörel RK4, ayrı yazıldı) ve Simulink (`kur_duzlem.m`).

## Aşama 1: düşeyde yörünge izleme

**Soru.** Önceden çizilen planı izleyen P ve PI yasaları, yüksekliğe bağlı G yasasına göre ne kazandırır?

### Plan

Gemi $h_a$'ya $v_a=\sqrt{60^2+2g(400-h_a)}$ hızıyla varır. 0.5 m'de 0.5 m/s olması için sabit yavaşlama ve süresi:

```math
a_d=\frac{v_a^2-0.5^2}{2(h_a-0.5)},\qquad t_p=\frac{v_a-0.5}{a_d}
```

Sonra 0.5 m/s ile iner. $u_{plan}$ yavaşlamada $a_d+g$, son evrede $g$'dir.

### 1a. LQR kazançları

Sapma $e=y-y_{plan}$ için $\ddot e=\delta u$. Durum $(e,\dot e)$, $Q=\mathrm{diag}(w^4,0)$ ve $R=1$ alınır. Aranan simetrik matris:

```math
P=\begin{pmatrix}p_1&p_2\\p_2&p_3\end{pmatrix}
```

Riccati denklemi $A^TP+PA-PBB^TP+Q=0$ üç denklem verir:

```math
w^4-p_2^2=0,\qquad p_1-p_2p_3=0,\qquad 2p_2-p_3^2=0
```

Birinciden $p_2=w^2$, üçüncüden $p_3=\sqrt{2p_2}=\sqrt2 w$ (P'nin pozitif tanımlı olması için artı kök). Kazanç $K=B^TP=(p_2, p_3)$:

```math
K_p=w^2,\qquad K_d=\sqrt2\,w
```

Kapalı çevrim $s^2+\sqrt2ws+w^2=0$, sönüm oranı 0.707.

| w (1/s) | Kp elle | Kp lqr() | Kd elle | Kd lqr() |
|---|---|---|---|---|
| 0.5 | 0.2500 | 0.2500 | 0.707107 | 0.707107 |
| 1.0 | 1.0000 | 1.0000 | 1.414214 | 1.414214 |
| 1.5 | 2.2500 | 2.2500 | 2.121320 | 2.121320 |
| 2.0 | 4.0000 | 4.0000 | 2.828427 | 2.828427 |

### 1b. Tepki süresi olan motorda kararlılık

$\ddot e=k q$, $\tau\dot q+q=-K_pe-K_d\dot e$. Yerine konunca:

```math
\tau s^3+s^2+kK_ds+kK_p=0
```

Routh koşulu $1\cdot kK_d\gt \tau\cdot kK_p$, yani

```math
\tau<\frac{K_d}{K_p}=\frac{\sqrt2}{w}\quad\Longleftrightarrow\quad w\tau<\sqrt2
```

k bu sınırı değiştirmez. PI'da $\tau s^4+s^3+kK_ds^2+kK_ps+kK_i=0$. Routh dizisinin üçüncü satırı $b=k(K_d-\tau K_p)$, dördüncü satırı $kK_p-kK_i/b$'dir. İkisi de artı olmalıdır:

```math
w\tau<\sqrt2,\qquad K_i<k\,K_p\,(K_d-\tau K_p)
```

| w | tau (s) | k | P sınır tau (s) | P en sağ kök | PI sınır Ki | PI en sağ kök | Ki = 0.2 kararlı mı |
|---|---|---|---|---|---|---|---|
| 0.5 | 0.1 | 1.00 | 2.828 | -0.3670 | 0.1705 | 0.0201 | hayır |
| 0.5 | 0.2 | 0.96 | 2.828 | -0.3644 | 0.1577 | 0.0314 | hayır |
| 0.5 | 0.2 | 1.04 | 2.828 | -0.4011 | 0.1708 | 0.0215 | hayır |
| 1.0 | 0.1 | 1.00 | 1.414 | -0.7652 | 1.3142 | -0.3027 | evet |
| 1.0 | 0.2 | 0.96 | 1.414 | -0.7858 | 1.1656 | -0.3021 | evet |
| 1.0 | 0.2 | 1.04 | 1.414 | -0.8919 | 1.2628 | -0.3075 | evet |
| 1.5 | 0.1 | 1.00 | 0.943 | -1.2011 | 4.2667 | -0.0974 | evet |
| 1.5 | 0.2 | 0.96 | 0.943 | -1.1427 | 3.6101 | -0.0974 | evet |
| 1.5 | 0.2 | 1.04 | 0.943 | -1.2771 | 3.9109 | -0.0975 | evet |
| 2.0 | 0.1 | 1.00 | 0.707 | -1.6740 | 9.7137 | -0.0519 | evet |
| 2.0 | 0.2 | 0.96 | 0.707 | -1.1921 | 7.7892 | -0.0519 | evet |
| 2.0 | 0.2 | 1.04 | 0.707 | -1.2706 | 8.4383 | -0.0519 | evet |

Sınırlar polinom köklerinden sayısal olarak da bulundu; fark en çok 6e-15. **w = 0.5'te Ki = 0.2 kararsızdır.** Büyük w'de PI kararlıdır ama en yavaş kökü sıfıra yakındır (yaklaşık $-K_i/K_p$); integral yavaş dolar.

### 1c. Kusursuz motor

| alfa | w | Plandan en büyük sapma (m) | Varış hızı (m/s) | Varış anı (s) | Planın anı (s) |
|---|---|---|---|---|---|
| 1.5 | 0.5 | 1.5e-12 | 0.500000 | 13.4769 | 13.4769 |
| 1.5 | 1.0 | 3.4e-12 | 0.500000 | 13.4769 | 13.4769 |
| 1.5 | 1.5 | 5.1e-12 | 0.500000 | 13.4769 | 13.4769 |
| 1.5 | 2.0 | 6.8e-12 | 0.500000 | 13.4769 | 13.4769 |
| 1.7 | 0.5 | 2.0e-12 | 0.500000 | 10.9115 | 10.9115 |
| 1.7 | 1.0 | 3.4e-12 | 0.500000 | 10.9115 | 10.9115 |
| 1.7 | 1.5 | 5.1e-12 | 0.500000 | 10.9115 | 10.9115 |
| 1.7 | 2.0 | 6.8e-12 | 0.500000 | 10.9115 | 10.9115 |

Sapma sayısal hata düzeyindedir.

### 1d. Gecikme, tepki süresi ve itki hatası

Koşullar: (i) gecikme 0.1 s, tau 0.1 s, k = 1; (ii) 0.25 s, 0.2 s, k = 0.96; (iii) 0.25 s, 0.2 s, k = 1.04. Hücreler: eşdeğer varış hızı (m/s), h_a'dan süre (s), en büyük itki (g). Plan yere değene dek 0.5 m/s inişi sürdürür.

| Koşul | alfa | w (1/s) | G: v, t, u/g | P: v, t, u/g | PI: v, t, u/g |
|---|---|---|---|---|---|
| i | 1.5 | 0.5 | 0.000, 12.01, 1.550 | 0.488, 14.47, 1.687 | 6.516, 11.61, 1.693 |
| i | 1.5 | 1.0 | 0.000, 12.01, 1.550 | 0.569, 13.94, 1.849 | 0.601, 13.98, 1.852 |
| i | 1.5 | 1.5 | 0.000, 12.01, 1.550 | 0.624, 13.74, 1.977 | 0.640, 13.80, 1.977 |
| i | 1.5 | 2.0 | 0.000, 12.01, 1.550 | 0.645, 13.63, 1.997 | 0.649, 13.65, 1.997 |
| i | 1.7 | 0.5 | 0.000, 9.52, 1.773 | 0.572, 12.42, 1.912 | 2.469, 10.46, 1.919 |
| i | 1.7 | 1.0 | 0.000, 9.52, 1.773 | 0.625, 11.52, 2.000 | 0.691, 11.62, 2.000 |
| i | 1.7 | 1.5 | 0.000, 9.52, 1.773 | 0.681, 11.25, 2.000 | 0.703, 11.33, 2.000 |
| i | 1.7 | 2.0 | 0.000, 9.52, 1.773 | 0.700, 11.10, 2.000 | 0.704, 11.14, 2.000 |
| ii | 1.5 | 0.5 | 2.725, 10.16, 1.919 | 4.155, 11.74, 1.847 | 11.809, 11.38, 1.882 |
| ii | 1.5 | 1.0 | 2.725, 10.16, 1.919 | 1.163, 12.34, 1.920 | 0.796, 14.59, 1.920 |
| ii | 1.5 | 1.5 | 2.725, 10.16, 1.919 | 0.692, 13.72, 1.920 | 0.831, 14.07, 1.920 |
| ii | 1.5 | 2.0 | 2.725, 10.16, 1.919 | 0.846, 13.66, 1.920 | 0.881, 13.78, 1.920 |
| ii | 1.7 | 0.5 | 10.602, 7.74, 1.920 | 5.548, 8.98, 1.920 | 8.931, 13.60, 1.920 |
| ii | 1.7 | 1.0 | 10.602, 7.74, 1.920 | 0.682, 11.39, 1.920 | 1.204, 12.62, 1.920 |
| ii | 1.7 | 1.5 | 10.602, 7.74, 1.920 | 0.809, 11.28, 1.920 | 0.932, 11.61, 1.920 |
| ii | 1.7 | 2.0 | 10.602, 7.74, 1.920 | 1.056, 11.18, 1.920 | 1.069, 11.28, 1.920 |
| iii | 1.5 | 0.5 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | 0.808, 17.50, 1.946 | 11.991, 11.07, 1.974 |
| iii | 1.5 | 1.0 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | 0.835, 14.81, 2.078 | 0.906, 14.25, 2.078 |
| iii | 1.5 | 1.5 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | 0.866, 14.14, 2.080 | 0.919, 14.06, 2.080 |
| iii | 1.5 | 2.0 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | 0.891, 13.85, 2.080 | 0.914, 13.83, 2.080 |
| iii | 1.7 | 0.5 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | 0.942, 15.23, 2.080 | 6.522, 11.00, 2.080 |
| iii | 1.7 | 1.0 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | 0.941, 12.37, 2.080 | 1.185, 12.04, 2.080 |
| iii | 1.7 | 1.5 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | 0.989, 11.64, 2.080 | 1.041, 11.66, 2.080 |
| iii | 1.7 | 2.0 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | 1.026, 11.32, 2.080 | 1.039, 11.34, 2.080 |

![Aşama 1d varış hızları](asama1/varis_hizi_1d.png)

**Planın sonu için öbür okuma.** Plan y = 0'a varınca orada durursa (aynı biçimde hücreler):

| Koşul | alfa | w (1/s) | G: v, t, u/g | P: v, t, u/g | PI: v, t, u/g |
|---|---|---|---|---|---|
| i | 1.5 | 0.5 | 0.000, 12.01, 1.550 | 0.120, 15.32, 1.687 | 6.516, 11.61, 1.693 |
| i | 1.5 | 1.0 | 0.000, 12.01, 1.550 | 0.256, 14.11, 1.849 | 0.250, 14.19, 1.852 |
| i | 1.5 | 1.5 | 0.000, 12.01, 1.550 | 0.405, 13.78, 1.977 | 0.335, 13.88, 1.977 |
| i | 1.5 | 2.0 | 0.000, 12.01, 1.550 | 0.528, 13.64, 1.997 | 0.489, 13.67, 1.997 |
| i | 1.7 | 0.5 | 0.000, 9.52, 1.773 | 0.044, 15.35, 1.912 | 2.469, 10.46, 1.919 |
| i | 1.7 | 1.0 | 0.000, 9.52, 1.773 | 0.178, 11.91, 2.000 | 0.168, 12.14, 2.000 |
| i | 1.7 | 1.5 | 0.000, 9.52, 1.773 | 0.354, 11.34, 2.000 | 0.234, 11.53, 2.000 |
| i | 1.7 | 2.0 | 0.000, 9.52, 1.773 | 0.517, 11.13, 2.000 | 0.457, 11.18, 2.000 |
| ii | 1.5 | 0.5 | 2.725, 10.16, 1.919 | 4.155, 11.74, 1.847 | 11.809, 11.38, 1.882 |
| ii | 1.5 | 1.0 | 2.725, 10.16, 1.919 | 1.163, 12.34, 1.920 | VARMADI (y = 0.000 m) |
| ii | 1.5 | 1.5 | 2.725, 10.16, 1.919 | 0.578, 13.74, 1.920 | 0.219, 14.37, 1.920 |
| ii | 1.5 | 2.0 | 2.725, 10.16, 1.919 | 0.754, 13.67, 1.920 | 0.628, 13.82, 1.920 |
| ii | 1.7 | 0.5 | 10.602, 7.74, 1.920 | 5.548, 8.98, 1.920 | 8.327, 13.72, 1.920 |
| ii | 1.7 | 1.0 | 10.602, 7.74, 1.920 | 0.471, 11.48, 1.920 | VARMADI (y = 0.000 m) |
| ii | 1.7 | 1.5 | 10.602, 7.74, 1.920 | 0.578, 11.34, 1.920 | 0.077, 12.20, 1.920 |
| ii | 1.7 | 2.0 | 10.602, 7.74, 1.920 | 0.861, 11.20, 1.920 | 0.714, 11.33, 1.920 |
| iii | 1.5 | 0.5 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | VARMADI (y = 1.509 m) | 11.991, 11.07, 1.974 |
| iii | 1.5 | 1.0 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | VARMADI (y = 0.377 m) | 0.404, 14.54, 2.078 |
| iii | 1.5 | 1.5 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | VARMADI (y = 0.168 m) | 0.252, 14.33, 2.080 |
| iii | 1.5 | 2.0 | 1.243, 13.14, 1.671 (y = 0.079 m'de durdu) | 0.444, 13.93, 2.080 | 0.520, 13.90, 2.080 |
| iii | 1.7 | 0.5 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | VARMADI (y = 1.509 m) | 6.516, 11.00, 2.080 |
| iii | 1.7 | 1.0 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | VARMADI (y = 0.377 m) | 0.364, 12.66, 2.080 |
| iii | 1.7 | 1.5 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | VARMADI (y = 0.168 m) | VARMADI (y = 0.010 m) |
| iii | 1.7 | 2.0 | 1.068, 10.06, 1.931 (y = 0.058 m'de durdu) | 0.501, 11.41, 2.080 | 0.465, 11.45, 2.080 |

Bu okumada itki fazlası (iii), w en çok 1.5 iken P'yi yerin üstünde asılı bırakır (w = 2'de gemi durmadan yere değer); son evredeki kalıcı sapma formülü tam bu yüksekliği verir. Ana sonuç birinci okumadır; neden KARARLAR.md'de.

**Kalıcı sapma.** Sapma sabitse gerçekleşen itki planınkine eşittir: $k(u_{plan}-K_pe)=u_{plan}$.

```math
e_\infty=\frac{u_{plan}}{K_p}\Bigl(1-\frac1k\Bigr)
```

k < 1'de gemi planın altında, k > 1'de üstünde kalır. PI'da dengede $\dot I=e=0$ olmak zorundadır; sapma sıfıra gider, farkı integral taşır: $K_iI_\infty=u_{plan}(1-1/k)$. Bunun süresi $K_p/K_i$ düzeyindedir (w = 1.5'te en yavaş kök -0.0974 1/s, yani yaklaşık 10 s); iniş ise 14 s'den kısadır. Bu yüzden PI sapmayı iniş içinde yalnız azaltır.

Yavaşlamanın sonundaki sapma (gecikme ve tau 0, alfa = 1.5):

| k | w | Ki | P formülü (m) | Benzetim (m) |
|---|---|---|---|---|
| 0.96 | 0.5 | 0.0 | -2.4535 | -2.5169 |
| 0.96 | 0.5 | 0.2 | -2.4535 | 0.6955 |
| 0.96 | 1.0 | 0.0 | -0.6134 | -0.6134 |
| 0.96 | 1.0 | 0.2 | -0.6134 | -0.0329 |
| 0.96 | 1.5 | 0.0 | -0.2726 | -0.2726 |
| 0.96 | 1.5 | 0.2 | -0.2726 | -0.0975 |
| 0.96 | 2.0 | 0.0 | -0.1533 | -0.1533 |
| 0.96 | 2.0 | 0.2 | -0.1533 | -0.0864 |
| 1.04 | 0.5 | 0.0 | 2.2648 | 2.2946 |
| 1.04 | 0.5 | 0.2 | 2.2648 | -0.4588 |
| 1.04 | 1.0 | 0.0 | 0.5662 | 0.5662 |
| 1.04 | 1.0 | 0.2 | 0.5662 | 0.0307 |
| 1.04 | 1.5 | 0.0 | 0.2516 | 0.2516 |
| 1.04 | 1.5 | 0.2 | 0.2516 | 0.0901 |
| 1.04 | 2.0 | 0.0 | 0.1415 | 0.1415 |
| 1.04 | 2.0 | 0.2 | 0.1415 | 0.0798 |

w = 0.5'te P'nin geçici olayı t_p'ye kadar tam sönmez; küçük fark bundandır.

### 1e. G'ye göre kazanç ve kayıp

- **Kazanç:** itki eksikken (ii) ve w en az 1 iken varış hızı düşer. alfa = 1.7'de G 10.60, P (w = 1.5) 0.81, PI 0.93 m/s. alfa = 1.5'te sırayla 2.72, 0.69, 0.83 m/s. Son evre, hatayı kapatacak süre verir.
- **Kayıp:** hafif koşulda (i) G neredeyse sıfır hızla durur, P ve PI 0.5 m/s dolayında ya da üstünde değer. Süre uzar (alfa = 1.5, w = 1.5, koşul i: 1.73 s). En büyük itki artar (1.55g yerine 1.98g).
- **Kazanç yok:** itki fazlayken (iii) fark küçüktür; G 1.07, P (w = 1.5) 0.99 m/s (alfa = 1.7). PI, P'ye göre belirgin bir varış hızı kazancı vermez; w = 0.5'te kararsız olduğu için çok daha kötüdür.

**Sınama.** P ve PI için ode45 ile RK4 arasında en büyük varış hızı farkı 2.2e-05 m/s. G, koşul (i)'de önceki çalışmanın çözücüsüyle 1e-09 içinde aynıdır. Kararsız PI durumunda komut itki sınırının üstünde kalır ve integral sık sık açılıp kapanır; iki çözücü ancak ince ayarla aynı değere yakınsar:

| Çözücü ve ayar | Değer | Varış hızı (m/s) |
|---|---|---|
| ode45, geçiş genişliği (m/s^2) | 0.001 | 8.92987 |
| ode45, geçiş genişliği (m/s^2) | 0.0001 | 8.93104 |
| ode45, geçiş genişliği (m/s^2) | 2e-05 | 8.93114 |
| RK4, adım (s) | 0.0025 | 8.92825 |
| RK4, adım (s) | 0.001 | 8.93056 |
| RK4, adım (s) | 0.00025 | 8.93099 |
| RK4, adım (s) | 0.0001 | 8.93113 |

**Sınırlar.** Durum kusursuz ölçülür. G'de ayarlanacak katsayı yoktur; P ve PI ile karşılaştırma w seçimine bağlıdır. Plan 0.5 m/s'yi hedefler; P ve PI bunun belirgin altına inmek için kurulmamıştır.

## Aşama 2: düşeyde motor arızası

**Soru.** Bir motor sönünce gemi yine durabilir mi; duramıyorsa yere kaçla çarpar, yedek motor ne kadar geç açılabilir? (tau = 0, gecikme 0, yasa G.)

### 2a. Durma koşulu ve varış hızı

Plan üzerinde $v^2=2(\alpha-1)g y$ ve $u=\alpha g$'dir. Arızadan sonra sınır $A'=A(N-1)/N$ olur.

1. $A'\ge\alpha g$ ise G yasasının istediği itki karşılanır, yörünge değişmez, gemi durur.
2. $A'\lt \alpha g$ ise yavaşlama gerekenden azdır. $v^2/(2y)$ büyür, komut sınırda kalır.
3. O zaman yavaşlama sabit $A'-g$'dir ve $v_{yer}^2=v_f^2-2(A'-g)h_f$, $v_f^2=2(\alpha-1)gh_f$. Buradan

```math
\text{koşul: }A\frac{N-1}{N}\ge\alpha g,\qquad v_{yer}=\sqrt{2\,(\alpha g-A')\,h_f}
```

Koşul $h_f$'ye bağlı değildir: arıza ne kadar alçakta olursa olsun $A'\lt \alpha g$ ise gemi tam duramaz. A = 2g, N = 3 için $A'=1.333g$; üç alfada da durmaz.

| alfa | h_f / h_a | h_f (m) | Arıza anındaki hız (m/s) | Varış, formül (m/s) | Varış, benzetim (m/s) |
|---|---|---|---|---|---|
| 1.5 | 1.00 | 388.99 | 61.774 | 35.6651 | 35.6651 |
| 1.5 | 0.75 | 291.74 | 53.498 | 30.8869 | 30.8869 |
| 1.5 | 0.50 | 194.50 | 43.681 | 25.2190 | 25.2190 |
| 1.5 | 0.25 | 97.25 | 30.887 | 17.8326 | 17.8326 |
| 1.5 | 0.10 | 38.90 | 19.535 | 11.2783 | 11.2783 |
| 1.5 | 0.02 | 7.78 | 8.736 | 5.0438 | 5.0438 |
| 1.6 | 1.00 | 364.68 | 65.521 | 43.6807 | 43.6807 |
| 1.6 | 0.75 | 273.51 | 56.743 | 37.8286 | 37.8286 |
| 1.6 | 0.50 | 182.34 | 46.330 | 30.8869 | 30.8869 |
| 1.6 | 0.25 | 91.17 | 32.760 | 21.8403 | 21.8403 |
| 1.6 | 0.10 | 36.47 | 20.720 | 13.8130 | 13.8130 |
| 1.6 | 0.02 | 7.29 | 9.266 | 6.1774 | 6.1774 |
| 1.7 | 1.00 | 343.23 | 68.658 | 49.6908 | 49.6908 |
| 1.7 | 0.75 | 257.42 | 59.459 | 43.0335 | 43.0335 |
| 1.7 | 0.50 | 171.61 | 48.548 | 35.1367 | 35.1367 |
| 1.7 | 0.25 | 85.81 | 34.329 | 24.8454 | 24.8454 |
| 1.7 | 0.10 | 34.32 | 21.711 | 15.7136 | 15.7136 |
| 1.7 | 0.02 | 6.86 | 9.710 | 7.0273 | 7.0273 |

![Aşama 2a](asama2/varis_hizi_2a.png)

### 2b. En küçük alfa ve gereken A

Yavaşlama en erken 400 m'de başlayabilir: $h_a=E_0/(2\alpha g)\le400$.

```math
\alpha_{enk}=\frac{E_0}{2g\cdot400}=1+\frac{60^2}{2g\cdot400},\qquad A_{enk}=\alpha g\frac{N}{N-1}
```

$\alpha_{enk}=$ 1.4587.

| N | alfa | En küçük A (g) | A = 2g yeter mi | A binde 1 eksikken en büyük varış hızı (m/s) | A binde 1 fazlayken (m/s) |
|---|---|---|---|---|---|
| 2 | 1.4587 | 2.9174 | hayır | 3.3835 | 5.8e-05 |
| 2 | 1.5000 | 3.0000 | hayır | 3.3835 | 6.0e-05 |
| 3 | 1.4587 | 2.1881 | hayır | 3.3835 | 5.8e-05 |
| 3 | 1.5000 | 2.2500 | hayır | 3.3835 | 6.0e-05 |
| 4 | 1.4587 | 1.9450 | evet | 3.3835 | 5.8e-05 |
| 4 | 1.5000 | 2.0000 | evet | 3.3835 | 6.0e-05 |
| 6 | 1.4587 | 1.7505 | evet | 3.3835 | 5.8e-05 |
| 6 | 1.5000 | 1.8000 | evet | 3.3835 | 6.0e-05 |

**A = 2g ve N = 3 yeterli değildir**, en küçük alfada bile. N = 4 ve alfa = 1.5 tam sınırdadır, payı yoktur.

![Aşama 2b](asama2/gereken_A_2b.png)

### 2c. Arızanın zararsız olduğu yükseklik

$v_{yer}\le2$ m/s koşulundan $h_f\le 2^2/[2(\alpha g-A')]$. A = 2g için:

| N | alfa | En büyük h_f (m) | h_f / v_f (s) | Benzetimde varış (m/s) |
|---|---|---|---|---|
| 2 | 1.4587 | 0.4444 | 0.222 | 2.00000 |
| 2 | 1.5000 | 0.4077 | 0.204 | 2.00000 |
| 2 | 1.6000 | 0.3398 | 0.170 | 2.00000 |
| 2 | 1.7000 | 0.2912 | 0.146 | 2.00000 |
| 3 | 1.4587 | 1.6260 | 0.425 | 2.00000 |
| 3 | 1.5000 | 1.2232 | 0.353 | 2.00000 |
| 3 | 1.6000 | 0.7645 | 0.255 | 2.00000 |
| 3 | 1.7000 | 0.5560 | 0.201 | 2.00000 |

Yani arıza ancak son bir iki metrede zararsızdır.

### 2d. Yedek motor

Arızadan sonra $d$ saniye boyunca yavaşlama $b=A'-g$'dir: $v_1=v_f-bd$, $y_1=h_f-v_fd+bd^2/2$. Sonra tam itkiyle yavaşlama en çok $B=A-g$'dir. Durmanın sınırı $v_1^2=2By_1$:

1. $v_f^2-2bv_fd+b^2d^2=2Bh_f-2Bv_fd+Bbd^2$
2. $(B-b)(2v_fd-bd^2)=2Bh_f-v_f^2=2h_f(A-\alpha g)$
3. $B-b=A/N$ olduğundan

```math
b\,d^2-2v_fd+\frac{2N(A-\alpha g)h_f}{A}=0,\qquad d_y=\frac{2N(A-\alpha g)h_f/A}{v_f+\sqrt{v_f^2-2bN(A-\alpha g)h_f/A}}
```

Küçük kök alınır. $v_f\propto\sqrt{h_f}$ olduğundan $d_y\propto\sqrt{h_f}$.

| alfa | h_f / h_a | h_f (m) | d_y formül (s) | d_y ikiye bölme (s) | Fark (s) |
|---|---|---|---|---|---|
| 1.5 | 1.00 | 388.99 | 5.5331 | 5.5331 | 7.2e-10 |
| 1.5 | 0.75 | 291.74 | 4.7918 | 4.7918 | 6.2e-10 |
| 1.5 | 0.50 | 194.50 | 3.9125 | 3.9125 | 5.1e-10 |
| 1.5 | 0.25 | 97.25 | 2.7665 | 2.7665 | 3.4e-09 |
| 1.5 | 0.10 | 38.90 | 1.7497 | 1.7497 | 5.1e-09 |
| 1.5 | 0.02 | 7.78 | 0.7825 | 0.7825 | 1.2e-08 |
| 1.6 | 1.00 | 364.68 | 3.6769 | 3.6769 | 4.8e-10 |
| 1.6 | 0.75 | 273.51 | 3.1843 | 3.1843 | 4.2e-10 |
| 1.6 | 0.50 | 182.34 | 2.5999 | 2.5999 | 1.8e-09 |
| 1.6 | 0.25 | 91.17 | 1.8384 | 1.8384 | 2.3e-09 |
| 1.6 | 0.10 | 36.47 | 1.1627 | 1.1627 | 4.0e-09 |
| 1.6 | 0.02 | 7.29 | 0.5200 | 0.5200 | 9.8e-09 |
| 1.7 | 1.00 | 343.23 | 2.3851 | 2.3851 | 3.1e-10 |
| 1.7 | 0.75 | 257.42 | 2.0655 | 2.0655 | 1.4e-09 |
| 1.7 | 0.50 | 171.61 | 1.6865 | 1.6865 | 1.2e-09 |
| 1.7 | 0.25 | 85.81 | 1.1925 | 1.1925 | 2.1e-09 |
| 1.7 | 0.10 | 34.32 | 0.7542 | 0.7542 | 3.8e-09 |
| 1.7 | 0.02 | 6.86 | 0.3373 | 0.3373 | 8.8e-09 |

![Aşama 2d](asama2/yedek_suresi_2d.png)

Düşük alfa hem arızada daha yavaş çarpma hem daha uzun süre verir.

### 2e. Tepki süresi 0.2 s iken (alfa = 1.5)

tau varken gemi tam sıfır hızla durmaz; bu yüzden d_y için ölçüt 2 m/s alındı ve formül buna göre genişletildi: son terim $N[2(A-\alpha g)h_f+2^2]/A$ olur. Arızasız inişin varış hızı 1e-05 m/s'dir.

| h_f / h_a | h_f (m) | Varış, formül (m/s) | Varış, tau = 0.2 (m/s) | Fark (m/s) | d_y, tau = 0 (s) | d_y, tau = 0.2 (s) | Fark (s) |
|---|---|---|---|---|---|---|---|
| 1.00 | 388.99 | 35.665 | 39.983 | 4.318 | 5.540 | 4.512 | -1.028 |
| 0.75 | 291.74 | 30.887 | 36.244 | 5.357 | 4.800 | 3.580 | -1.219 |
| 0.50 | 194.50 | 25.219 | 29.758 | 4.539 | 3.922 | 2.857 | -1.066 |
| 0.25 | 97.25 | 17.833 | 21.300 | 3.468 | 2.781 | 1.916 | -0.865 |
| 0.10 | 38.90 | 11.278 | 13.787 | 2.508 | 1.772 | 1.086 | -0.686 |
| 0.02 | 7.78 | 5.044 | 6.601 | 1.557 | 0.833 | 0.327 | -0.505 |

Fark küçük değildir: kapalı formül varış hızını 1.6 - 5.4 m/s eksik, yedek için süreyi 0.5 - 1.2 s fazla gösterir. Kalan motorlar ve yedek tam itkiye gecikmeyle çıktığı için formül iyimserdir.

**Sınama.** 2a, 2b, 2c ve 2d'nin bütün kapalı formülleri benzetimle 1e-3 sınırı içinde tuttu.

**Sınırlar.** Arıza anında bilinir, yalnız bir motor arızalanır, dönme momenti yoktur, ölçüm kusursuzdur.

## Aşama 3: yatay sapmayla düzlemsel iniş

**Soru.** Gemi 50 m yandan gelirken aynı koşullar geçerli mi, eğilme ne kadar ek itki ister?

**Düşey öncelik kuralı.** Önce açı: $\theta_k=\mathrm{atan2}(a_x, \max(a_y+g,0))$, 15 dereceyle sınırlı. Sonra itki düşey isteği karşılayacak kadar: $u_k=\max(a_y+g,0)/\cos\theta_k$, çalışan motorların sınırıyla sınırlı. Vektör kuralında $u_k=|(a_x, a_y+g)|$ olur; açı sınıra dayanmadıkça ikisi aynıdır. Aşağıdaki ana sonuçlar düşey öncelik kuralıyladır, vektör kuralı karşılaştırma için verildi. Aksi yazılmadıkça PI, w = 1.5, Ki = 0.2, tau = 0.1 s, N = 3.

### 3a. Planlanabilen en büyük yatay sapma

$x_{plan}=x_0(1-10s^3+15s^4-6s^5)$, $s=t/t_p$. İki kez türev:

```math
\ddot x_{plan}=\frac{x_0}{t_p^2}(-60s+180s^2-120s^3)
```

Türevi sıfırlayan $6s^2-6s+1=0$, $s=(3\mp\sqrt3)/6$. Orada parantez $\mp10/\sqrt3$'tür:

```math
|\ddot x|_{enb}=\frac{10}{\sqrt3}\frac{x_0}{t_p^2},\qquad \tan15^\circ=\frac{|\ddot x|_{enb}}{a_d+g}\;\Rightarrow\;x_{0,enb}=\frac{\sqrt3}{10}\,t_p^2\,(a_d+g)\tan15^\circ
```

Değer: 106.36 m ($t_p=$ 12.477 s, $a_d+g=$ 14.721 m/s²).

| x0 (m) | Planın en büyük yatay ivmesi (m/s²) | Gereken açı (derece) | Formüle göre olur mu | Plandan en büyük x sapması (m) | Açı komutu sınırda (s) | Varış hızı (m/s) | x (m) | Yatay hız (m/s) | Açı (derece) |
|---|---|---|---|---|---|---|---|---|---|
| 25 | 0.927 | 3.60 | evet | 0.140 | 0.00 | 0.636 | 0.069 | -0.149 | -0.36 |
| 50 | 1.854 | 7.18 | evet | 0.278 | 0.00 | 0.636 | 0.138 | -0.297 | -0.71 |
| 75 | 2.782 | 10.70 | evet | 0.415 | 0.00 | 0.636 | 0.206 | -0.445 | -1.07 |
| 100 | 3.709 | 14.14 | evet | 1.213 | 5.33 | 0.646 | 0.276 | -0.750 | -1.06 |
| 125 | 4.636 | 17.48 | hayır | 35.564 | 12.55 | 0.627 | -35.583 | -1.374 | 15.00 |
| 150 | 5.563 | 20.70 | hayır | 73.663 | 12.85 | 0.625 | -73.704 | -11.957 | 15.00 |

100 m'ye kadar gemi hedefe varır, 125 ve 150 m'de hedefi metrelerce kaçırır. Formül sınırı, yönelim ve itki hızlıyken (tau_th = tau = 0.02 s) benzetimde açının sınıra ilk değdiği 105.96 m ile tutar. Gerçek tepki süreleriyle (0.5 ve 0.1 s) denetleyici gecikmeyi kapatmak için daha büyük açı ister; komut sınıra 75.9 m'den sonra değer. 100 m'de komut 5.3 s sınırda kalır; bu değer pay bırakmaz.

Vektör kuralıyla aynı tablo:

| x0 (m) | Plandan en büyük x sapması (m) | Açı komutu sınırda (s) | Süre (s) | Varış hızı (m/s) | x (m) | Yatay hız (m/s) | Açı (derece) | Bitiş |
|---|---|---|---|---|---|---|---|---|
| 25 | 0.140 | 0.00 | 13.77 | 0.636 | 0.069 | -0.149 | -0.36 | y=0 |
| 50 | 0.278 | 0.00 | 13.77 | 0.636 | 0.138 | -0.297 | -0.71 | y=0 |
| 75 | 0.415 | 0.00 | 13.77 | 0.636 | 0.206 | -0.445 | -1.07 | y=0 |
| 100 | 1.123 | 5.31 | 13.76 | 0.638 | 0.300 | -0.732 | -1.46 | y=0 |
| 125 | 10.354 | 21.71 | 23.84 | 26.669 | -0.101 | -0.636 | -2.28 | y=0 |
| 150 | 32.005 | 39.29 | 40.00 | - | -0.130 | -0.137 | 13.91 | VARMADI |

Vektör kuralında aşırı yatay istek gemiyi yukarı iter: 125 m'de iniş uzar ve sert biter, 150 m'de gemi 40 s'de yere varmaz. Düşey öncelik kuralında düşey hareket bozulmaz, ama yatay hata kalır.

### 3b. Arıza anı

x0 = 50 m, düşey öncelik kuralı. Vektör kuralı bu koşularda aynı sonuçları verdi (en büyük fark 9e-13 m/s), çünkü açı sınıra dayanmadı.

| t_a (s) | 2g: v (m/s) | 2g: x (m) | 2g: yatay hız (m/s) | 2g: açı (derece) | 2.5g: v | 2.5g: x | 2.5g: yatay hız | 2.5g: açı | 3g: v |
|---|---|---|---|---|---|---|---|---|---|
| 0 | 38.496 | 16.573 | -8.678 | -0.89 | 0.636 | 0.139 | -0.297 | -0.73 | 0.636 |
| 1 | 33.523 | 10.065 | -7.983 | 1.73 | 0.638 | 0.133 | -0.298 | -0.66 | 0.638 |
| 2 | 30.486 | 6.945 | -7.390 | 3.16 | 0.638 | 0.133 | -0.298 | -0.66 | 0.638 |
| 3 | 27.908 | 4.644 | -6.757 | 4.50 | 0.638 | 0.132 | -0.298 | -0.65 | 0.638 |
| 4 | 25.045 | 2.696 | -5.854 | 5.78 | 0.638 | 0.132 | -0.299 | -0.63 | 0.638 |
| 5 | 22.155 | 1.407 | -4.845 | 6.58 | 0.639 | 0.132 | -0.300 | -0.63 | 0.639 |
| 6 | 19.342 | 0.637 | -3.891 | 6.95 | 0.639 | 0.133 | -0.299 | -0.64 | 0.639 |
| 7 | 16.552 | 0.180 | -2.994 | 7.06 | 0.639 | 0.132 | -0.297 | -0.61 | 0.639 |
| 8 | 13.727 | -0.051 | -2.131 | 6.90 | 0.640 | 0.132 | -0.300 | -0.59 | 0.640 |
| 9 | 10.825 | -0.103 | -1.323 | 6.30 | 0.644 | 0.131 | -0.301 | -0.56 | 0.644 |
| 10 | 7.829 | -0.032 | -0.631 | 5.09 | 0.646 | 0.128 | -0.306 | -0.51 | 0.646 |
| 11 | 4.745 | 0.098 | -0.125 | 3.10 | 0.610 | 0.135 | -0.303 | -0.68 | 0.610 |
| 12 | 1.169 | 0.244 | 0.111 | -0.61 | 0.484 | 0.174 | -0.264 | -1.33 | 0.484 |
| 12.48 | 0.498 | 0.210 | -0.238 | -1.84 | 0.498 | 0.210 | -0.238 | -1.84 | 0.498 |
| arıza yok | 0.636 | 0.138 | -0.297 | -0.71 | 0.636 | 0.138 | -0.297 | -0.71 | 0.636 |

![Aşama 3b varış hızı](asama3/varis_hizi_3b.png)

![Aşama 3b yörüngeler](asama3/yorunge_3b.png)

**Aşama 2'nin koşulu geçerli mi?** Motorlar anında tepki verirse evet, küçük bir ekle; tepki süresi varken daha çok itki gerekir (tablonun altı). Plan boyunca gereken itki $\sqrt{\ddot x_{plan}^2+(a_d+g)^2}$'dir:

```math
\frac{u_{enb}}{a_d+g}=\sqrt{1+\Bigl(\frac{10x_0}{\sqrt3\,t_p^2(a_d+g)}\Bigr)^2}
```

x0 = 50 m'de bu, 1.5006g yerine 1.5125g demektir (yüzde 0.79). N = 3'te gereken A 2.2509g'den 2.2687g'ye çıkar. A, 0.05g aralıkla tarandı ve 3b tablosundaki arıza anlarının hepsi denendi:

| A (g) | Denenen arıza anlarının en kötüsünde varış hızı (m/s) | Hepsi 2 m/s'nin altında mı | Dört ölçüt tamam mı |
|---|---|---|---|
| 2.00 | 38.496 | hayır | hayır |
| 2.05 | 35.086 | hayır | hayır |
| 2.10 | 31.307 | hayır | hayır |
| 2.15 | 27.013 | hayır | hayır |
| 2.20 | 21.923 | hayır | hayır |
| 2.25 | 15.289 | hayır | hayır |
| 2.30 | 0.699 | evet | evet |
| 2.35 | 0.648 | evet | evet |
| 2.40 | 0.646 | evet | evet |

Denenen anlar tam saniyeler ve planın sonudur; bunlarda 2.25g yetmez, 2.30g yeter. Yukarıdaki koşul, anında tepki veren motorların planı aynen izleyebilmesi içindir; bu taramada tau = 0.1 s olduğu için eşik daha yüksektir. Arıza anı sık tarandığında en kötü an 0.12 s çıkar ve bütün anlar için eşik 50 m sapmada 2.303g, sapmasız 2.292g olur (`solve.py`; tau = 0.2 s iken 2.348g ve 2.336g). 2.30g bu yüzden bütün anlar için yetmez. Formülün üstünde gereken payı yatay sapma değil, ağırlıkla tepki süresi belirler. A = 2g'de denenen anlardan yalnız 12 s ve sonrasındaki arıza zararsızdır (plan süresi 12.48 s).

### 3c. Bozucular birlikte

A = 2.5g, gecikme 0.25 s, tau 0.2 s, k = 0.96, a_r = 0.3 m/s², düşey öncelik kuralı:

| Yasa | Arıza anı (s) | Varış hızı (m/s) | x (m) | Yatay hız (m/s) | Açı (derece) | Süre (s) | Dört ölçüt tamam mı |
|---|---|---|---|---|---|---|---|
| P | yok | 0.704 | 0.296 | -0.256 | -3.24 | 13.74 | hayır |
| P | 6 | 0.704 | 0.296 | -0.250 | -3.29 | 13.74 | hayır |
| PI | yok | 0.841 | 0.115 | -0.315 | -1.61 | 14.07 | evet |
| PI | 6 | 0.845 | 0.107 | -0.309 | -1.56 | 14.09 | evet |

Vektör kuralı aynı sonuçları verir (en büyük fark 7e-10 m/s). 2.5g'de arıza sonucu neredeyse değiştirmez. PI x sapmasını küçültür; P yalnız açı ölçütünü (3 derece) az farkla kaçırır. PI'nın düşey varış hızı biraz daha büyüktür.

### 3d. Simulink ile karşılaştırma

Model `kur_duzlem.m` ile kurulur; ateşleme, arıza, yedek ve yere değme anları sıfır geçişiyle yakalanır. 19 iniş ayrı ode45 çözümüyle karşılaştırıldı. Varışta en büyük farklar:

| Büyüklük | Fark | Sınır | Sonuç |
|---|---|---|---|
| Simulink ile ode45, 19 iniş, en büyük fark: düşey hız (m/s) | 9.8e-10 | 1e-04 | tuttu |
| Simulink ile ode45, 19 iniş, en büyük fark: x (m) | 9.0e-10 | 1e-04 | tuttu |
| Simulink ile ode45, 19 iniş, en büyük fark: yatay hız (m/s) | 1.0e-10 | 1e-04 | tuttu |
| Simulink ile ode45, 19 iniş, en büyük fark: açı (derece) | 2.9e-08 | 1e-04 | tuttu |
| Simulink ile ode45, 19 iniş, en büyük fark: varış anı (s) | 6.0e-09 | 1e-04 | tuttu |

![Model](asama3/model.png)

![Denetleyici](asama3/model_denetleyici.png)

![Motorlar](asama3/model_motorlar.png)

![Gövde](asama3/model_govde.png)

![Plan](asama3/model_plan.png)

![Olay mantığı](asama3/model_olay_mantigi.png)

**Sınırlar.** Arıza dönme momenti doğurmaz; gerçekte simetrik olmayan itki gemiyi döndürür. Yönelim birinci derecedendir, açısal hız ve hava direnci yoktur. Rüzgar sabit ivmeyle temsil edilmiştir.

## Aşama 4: rastgele inişler

**Soru.** Belirsizlikler birlikteyken iniş ne sıklıkla ölçütleri sağlar?

**Dağılımlar örnektir, araç verisi değildir;** oranlar gerçek bir araç için başarı olasılığı sayılmaz. Her durumda aynı 2000 girdi (`asama4/girdiler.csv`, tohum 1). Ölçütler: düşey hız en çok 2 m/s, |x| en çok 5 m, |yatay hız| en çok 1 m/s, |açı| en çok 3 derece. Yere varmayan iniş hiçbir ölçütü sağlamış sayılmaz. alfa = 1.5, w = 1.5, PI'da Ki = 0.2, N = 3. Yedekli durumda yedek, arızadan 1 s sonra açılır.

### Ana sonuç (düşey öncelik kuralı)

Yüzde ve %95 Wilson aralığı:

| Durum | Varmayan | Hepsi | Düşey hız | x | Yatay hız | Açı |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 0 | 48.4 [46.2, 50.5] | 100.0 [99.8, 100.0] | 81.3 [79.5, 82.9] | 75.8 [73.8, 77.6] | 49.6 [47.4, 51.7] |
| 2.0g, arızasız, PI | 0 | 48.6 [46.4, 50.8] | 100.0 [99.8, 100.0] | 81.2 [79.4, 82.9] | 75.4 [73.5, 77.2] | 49.9 [47.7, 52.0] |
| 2.0g, arızalı, P | 0 | 2.5 [1.9, 3.2] | 4.4 [3.6, 5.4] | 63.9 [61.8, 66.0] | 19.5 [17.8, 21.2] | 21.1 [19.3, 22.9] |
| 2.0g, arızalı, PI | 0 | 2.5 [1.9, 3.3] | 4.6 [3.7, 5.6] | 64.1 [62.0, 66.2] | 19.6 [17.9, 21.4] | 21.2 [19.4, 23.0] |
| 2.5g, arızasız, P | 0 | 48.3 [46.1, 50.5] | 100.0 [99.8, 100.0] | 79.2 [77.4, 80.9] | 74.9 [72.9, 76.7] | 49.2 [47.0, 51.3] |
| 2.5g, arızasız, PI | 0 | 47.9 [45.7, 50.1] | 100.0 [99.8, 100.0] | 79.1 [77.2, 80.8] | 74.4 [72.4, 76.3] | 49.1 [46.9, 51.3] |
| 2.5g, arızalı, P | 0 | 46.9 [44.7, 49.0] | 96.1 [95.2, 96.9] | 78.4 [76.5, 80.1] | 73.6 [71.6, 75.5] | 48.6 [46.4, 50.8] |
| 2.5g, arızalı, PI | 0 | 46.9 [44.7, 49.1] | 96.4 [95.4, 97.1] | 78.4 [76.5, 80.1] | 73.2 [71.2, 75.1] | 48.6 [46.4, 50.7] |
| 2.0g, arızalı, P, yedekli | 0 | 38.6 [36.5, 40.8] | 80.0 [78.1, 81.6] | 80.7 [78.9, 82.3] | 74.6 [72.6, 76.5] | 44.7 [42.5, 46.9] |
| 2.0g, arızalı, PI, yedekli | 0 | 38.2 [36.1, 40.4] | 80.3 [78.4, 81.9] | 80.6 [78.8, 82.3] | 74.1 [72.1, 75.9] | 44.5 [42.3, 46.7] |

![Başarı oranları](asama4/basari_orani.png)

![İlk 200 iniş](asama4/yorunge_ilk200.png)

### Başarısızlık hangi ölçütten geliyor

Bir iniş birden çok ölçütü kaçırabilir; "yalnız" sütunları tek nedeni sayar (düşey öncelik kuralı, iniş sayısı).

| Durum | Başarısız | Düşey hız | x | Yatay hız | Açı | Yalnız düşey | Yalnız x | Yalnız yatay hız | Yalnız açı | Birden çok |
|---|---|---|---|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 1033 | 0 | 375 | 485 | 1009 | 0 | 0 | 24 | 494 | 515 |
| 2.0g, arızasız, PI | 1028 | 0 | 376 | 492 | 1003 | 0 | 0 | 24 | 482 | 522 |
| 2.0g, arızalı, P | 1951 | 1912 | 722 | 1611 | 1579 | 97 | 0 | 1 | 13 | 1840 |
| 2.0g, arızalı, PI | 1950 | 1909 | 718 | 1608 | 1577 | 101 | 0 | 1 | 15 | 1833 |
| 2.5g, arızasız, P | 1034 | 0 | 416 | 503 | 1017 | 0 | 0 | 17 | 464 | 553 |
| 2.5g, arızasız, PI | 1042 | 0 | 419 | 512 | 1018 | 0 | 0 | 24 | 462 | 556 |
| 2.5g, arızalı, P | 1063 | 78 | 432 | 528 | 1028 | 7 | 0 | 20 | 449 | 587 |
| 2.5g, arızalı, PI | 1062 | 73 | 432 | 536 | 1029 | 5 | 0 | 21 | 441 | 595 |
| 2.0g, arızalı, P, yedekli | 1228 | 401 | 387 | 508 | 1106 | 93 | 0 | 18 | 393 | 724 |
| 2.0g, arızalı, PI, yedekli | 1236 | 395 | 388 | 519 | 1110 | 96 | 0 | 20 | 397 | 723 |

- **Arızasız inişte** düşey ölçüt hep sağlanır; başarısızlık yataydan, en çok açıdan gelir.
- **A = 2g ve arıza** düşey hızı bozar; Aşama 2'deki koşulun beklenen sonucudur. 1 s sonra açılan yedek kaybın büyük bölümünü geri getirir, hepsini değil.
- **A = 2.5g ve arızada** 73 iniş sert biter (PI). Bunlarda ortalama ateşleme gecikmesi 0.34 s (öbürlerinde 0.25 s), arıza anı 4.7 s (öbürlerinde 6.4 s), itki çarpanı 0.981 (öbürlerinde 1.000).

**Yatay başarısızlığın kaynağı.** Plan 50 m'ye göre yapılır, gerçek x0 ise ortalama çevresinde 10 m standart sapmayla dağılır. Açı komutunu tek başına sınıra dayayan x hatası $(a_d+g)\tan15^\circ/K_p=$ 1.75 m'dir; inişlerin yüzde 84.9 kadarı bunu daha başta aşar. Başlangıç hatasına göre oranlar (PI, yüzde):

| x0 hatası (m) | İniş | 2g arızasız: hepsi | x | Yatay hız | Açı | 2.5g arızalı: hepsi |
|---|---|---|---|---|---|---|
| 0 - 2 | 338 | 75.4 | 100.0 | 99.1 | 75.7 | 72.2 |
| 2 - 5 | 424 | 67.7 | 99.1 | 95.5 | 68.6 | 63.7 |
| 5 - 10 | 559 | 44.0 | 88.0 | 75.0 | 45.4 | 41.0 |
| 10 - 15 | 390 | 29.2 | 57.9 | 53.6 | 30.8 | 29.0 |
| 15 ve üstü | 289 | 24.2 | 51.2 | 48.4 | 26.3 | 28.4 |

Açı ölçütünün ayrıca bir alt sınırı vardır: yatay bozucuyu dengelemek için $\tan\theta=-a_r/g$ gerekir. |a_r| > 0.514 m/s² ise dengede bile 3 derece aşılır; bu, inişlerin beklenen yüzde 8.7, girdilerdeki yüzde 8.3 kadarıdır. Kazanç seçimi bu denge açısını değiştirmez.

### İki itki kuralı yan yana

Hücreler: vektör kuralı / **düşey öncelik kuralı**.

| Durum | Varmayan | Hepsi (%) | Düşey hız (%) | x (%) | Yatay hız (%) | Açı (%) |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 74 / **0** | 51.5 / **48.4** | 77.6 / **100.0** | 96.3 / **81.3** | 80.7 / **75.8** | 63.6 / **49.6** |
| 2.0g, arızasız, PI | 74 / **0** | 51.2 / **48.6** | 77.7 / **100.0** | 96.3 / **81.2** | 80.4 / **75.4** | 63.3 / **49.9** |
| 2.0g, arızalı, P | 53 / **0** | 3.0 / **2.5** | 4.0 / **4.4** | 72.9 / **63.9** | 23.7 / **19.5** | 25.1 / **21.1** |
| 2.0g, arızalı, PI | 54 / **0** | 2.9 / **2.5** | 4.0 / **4.6** | 73.2 / **64.1** | 23.6 / **19.6** | 25.0 / **21.2** |
| 2.5g, arızasız, P | 31 / **0** | 53.2 / **48.3** | 79.9 / **100.0** | 98.5 / **79.2** | 81.2 / **74.9** | 66.3 / **49.2** |
| 2.5g, arızasız, PI | 31 / **0** | 52.5 / **47.9** | 79.9 / **100.0** | 98.5 / **79.1** | 80.7 / **74.4** | 65.8 / **49.1** |
| 2.5g, arızalı, P | 60 / **0** | 46.1 / **46.9** | 67.1 / **96.1** | 94.9 / **78.4** | 73.2 / **73.6** | 58.5 / **48.6** |
| 2.5g, arızalı, PI | 60 / **0** | 45.8 / **46.9** | 67.2 / **96.4** | 94.9 / **78.4** | 72.7 / **73.2** | 57.9 / **48.6** |
| 2.0g, arızalı, P, yedekli | 90 / **0** | 41.2 / **38.6** | 62.7 / **80.0** | 95.5 / **80.7** | 78.4 / **74.6** | 57.9 / **44.7** |
| 2.0g, arızalı, PI, yedekli | 90 / **0** | 41.0 / **38.2** | 62.7 / **80.3** | 95.5 / **80.6** | 78.3 / **74.1** | 57.4 / **44.5** |

Aynı girdiler üzerinde eşli farklar (dört ölçüt birlikte, yüzde puan ve %95 yarı aralık):

| Karşılaştırma | Fark | Yarı aralık | Kazanılan iniş | Kaybedilen iniş |
|---|---|---|---|---|
| PI - P, A=2.0g, arızasız | +0.25 | 1.06 | 61 | 56 |
| PI - P, A=2.0g, arızalı | +0.05 | 0.26 | 4 | 3 |
| PI - P, A=2.5g, arızasız | -0.40 | 1.03 | 51 | 59 |
| PI - P, A=2.5g, arızalı | +0.05 | 1.02 | 55 | 54 |
| düşey öncelik kuralı - vektör kuralı, A=2.0g, arızasız, P | -3.15 | 1.10 | 32 | 95 |
| düşey öncelik kuralı - vektör kuralı, A=2.0g, arızasız, PI | -2.55 | 1.08 | 36 | 87 |
| düşey öncelik kuralı - vektör kuralı, A=2.0g, arızalı, P | -0.50 | 0.37 | 2 | 12 |
| düşey öncelik kuralı - vektör kuralı, A=2.0g, arızalı, PI | -0.40 | 0.37 | 3 | 11 |
| düşey öncelik kuralı - vektör kuralı, A=2.5g, arızasız, P | -4.90 | 1.33 | 45 | 143 |
| düşey öncelik kuralı - vektör kuralı, A=2.5g, arızasız, PI | -4.60 | 1.39 | 57 | 149 |
| düşey öncelik kuralı - vektör kuralı, A=2.5g, arızalı, P | +0.75 | 1.21 | 84 | 69 |
| düşey öncelik kuralı - vektör kuralı, A=2.5g, arızalı, PI | +1.15 | 1.27 | 96 | 73 |
| düşey öncelik kuralı - vektör kuralı, A=2.0g, arızalı, P, yedekli | -2.55 | 1.01 | 28 | 79 |
| düşey öncelik kuralı - vektör kuralı, A=2.0g, arızalı, PI, yedekli | -2.75 | 1.03 | 28 | 83 |

- Düşey öncelik kuralı yere varmayan inişleri sıfırlar ve arızasız durumda düşey ölçütü yüzde 100'e çıkarır.
- **Dört ölçütün birlikte başarısı ise artmaz;** A = 2g'de ve arızasız 2.5g'de düşer. Olası neden süredir: vektör kuralında gemilerin bir bölümü yukarı itilip havada uzun kalır ve yatay hatayı kapatacak zaman bulur. A = 2g, arızasız, PI durumunda yere varanların ortalama süresi vektör kuralında 15.1 s, en uzunu 39.3 s; düşey öncelik kuralında 13.9 s ve 14.9 s. Ortancalar aynıdır (14.0 ve 14.0 s). Düşey öncelik kuralında büyük yatay hata kapanmadan yere değilir.
- P ile PI arasında birlikte başarıda anlamlı bir fark yoktur (yarı aralıklar farktan büyüktür).

### Sınama

Adım 1.25 ms'dir; iki katı adımla karşılaştırma (düşey öncelik kuralı):

| Durum | Düşey hız farkı (m/s) | x farkı (m) | Yatay hız farkı (m/s) | Açı farkı (derece) | Başarısı değişen iniş | Herhangi bir ölçütü değişen iniş |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 4.1e-06 | 1.2e-04 | 4.6e-05 | 3.8e-04 | 0 | 0 |
| 2.0g, arızasız, PI | 5.5e-03 | 6.9e-03 | 2.7e-03 | 2.9e-02 | 0 | 0 |
| 2.0g, arızalı, P | 1.5e-05 | 8.4e-05 | 3.5e-05 | 3.1e-04 | 0 | 0 |
| 2.0g, arızalı, PI | 9.5e-04 | 3.1e-03 | 1.2e-03 | 1.2e-02 | 0 | 0 |
| 2.5g, arızasız, P | 5.4e-06 | 9.7e-05 | 7.3e-05 | 8.0e-04 | 0 | 0 |
| 2.5g, arızasız, PI | 2.6e-03 | 8.2e-03 | 3.6e-03 | 3.6e-02 | 0 | 0 |
| 2.5g, arızalı, P | 2.2e-05 | 9.7e-05 | 7.8e-05 | 7.0e-04 | 0 | 0 |
| 2.5g, arızalı, PI | 3.1e-03 | 6.6e-03 | 3.9e-03 | 4.4e-02 | 0 | 0 |
| 2.0g, arızalı, P, yedekli | 1.7e-05 | 1.0e-04 | 5.0e-05 | 3.5e-04 | 0 | 0 |
| 2.0g, arızalı, PI, yedekli | 2.5e-03 | 6.4e-03 | 2.5e-03 | 2.9e-02 | 0 | 0 |

PI'da fark daha büyüktür, çünkü komut sınırdayken integral ani açılıp kapanır. 20 iniş (A = 2g ve 2.5g, arızalı, PI) Simulink ile karşılaştırıldı; en büyük fark düşey hızda 3.3e-04 m/s, x'te 7.0e-04 m, açıda 6.3e-04 derece.

**Sınırlar.** Dağılımlar ve bağımsız olmaları varsayımdır. Hız ölçümü kusursuz alınmıştır, ölçüm gürültüsü yoktur. Plan uçuş başında gerçek x0'a göre yenilenmez; planı ölçülen konuma ve hıza göre çizmenin etkisi Aşama 5'te incelendi (`asama5/RAPOR-5.md`).

## Tutmayan sınamalar

Tutmayan sınama yoktur.

İlk ayarlarla üç sınama tutmamıştı: Aşama 1'de ode45 ile RK4 arasındaki hız ve varış anı farkı, Aşama 4'te adım yarıya inince sonucu değişen bir iniş (A = 2.5g, arızasız, PI). Sınırlar değiştirilmedi; adım ve geçiş genişliği küçültülünce tuttular. Ayrıntı KARARLAR.md'dedir.

Bütün sınamalar `butun_sinamalar.csv` dosyasındadır.

## Animasyon verisi

`yorunge` klasöründe, saniyede 60 örnek: `asama3_ariza6s_A2.0g.csv`, `asama3_ariza6s_A2.5g.csv`, `asama3_arizasiz_A2.0g.csv`, `asama4_ariza_A2.0g_ilk200.csv`, `asama4_ariza_A2.5g_ilk200.csv` (son ikisinde ilk sütun iniş numarası). Hepsi düşey öncelik kuralıyladır.
