# Düşey iniş: tepki süresi, hafifleyen gemi, en düşük itki ve rastgele inişler

## Özet

1. Aşama 0: önceki modelin üç durumu değişmedi. A 9.308 s, B 7.746 s ve 17.29 m/s, C 10.641 s ve 1.735g.
2. Motorun zaman sabiti tau, tam itkili inişte, itki varıştan önce oturuyorsa tau kadar saf gecikme gibi davranır; tek fark yükseklikte kalan A tau^2/2'dir. Geri beslemeli inişte tau aynı süreli saf gecikmeden daha zararlıdır. A = 2g için varış hızı sqrt(2 A v_b tau) olur: tau = 0.1 s'de 17.23 m/s.
3. Bu kapalı formülün hatası tau = 0.65 s'den sonra 0.01 m/s'yi aşar; tau = 1 s'de 0.25 m/s'dir.
4. Telafi için ateşleme yükseltilir: tau = 0.1 s'de h_b 291.74 m'den 299.21 m'ye çıkar.
5. alfa = 1.7 ile planlanan geri beslemeli iniş, 0.1 s gecikmeyle en çok tau = 0.545 s'ye dayanır (varış hızı 1 m/s'yi aşmadan). Gecikme + tau toplamı saf gecikme sınırı olan 0.713 s'nin altında kalır.
6. Hafifleyen gemide tam duruş için ateşleme yüksekliği 287.26 m'dir. Sabit kütleyle hesaplanan yükseklikte ateşlenirse gemi yerden 8.76 m yukarıda durur.
7. İtki komutu kütleyle çarpıldığında geri beslemeli yörünge sabit kütleli yörüngeyle aynıdır.
8. En düşük itki 1.6g ise 364.68 m'den yüksekte ateşleyen gemi yere varmadan durur; 380 m'de ateşleme onu 40.86 m'de bırakır.
9. Rastgele inişlerde alfa küçüldükçe başarı artar: 2 m/s'yi aşmayanların oranı alfa = 1.5'te %81.7, 1.7'de %66.6, 1.9'da %14.7. Bedeli yakıttır.
10. alfa = 1.7'de, seçilen dağılımlarda ve bu 2000 inişte en büyük kazancı 1 m/s ölçütünde yükseklik sapmasını, 3 m/s ölçütünde itki hatasını kapatmak verir. 2 m/s'de sapma ile tau, 5 m/s'de itki hatası ile gecikme birbirinden ayrılamayacak kadar yakındır. 168 sınamanın 1 tanesi tutmadı (bkz. "Tutmayan sınamalar").

Bu dosyadaki bütün sonuçlar `hepsini_kos.m` koşusunun çıktılarından yazılır; elle girilmiş sonuç yoktur. Sayısal veriler (c, m0, dağılımlar) örnektir, bir araca ait değildir.

## Ortak tanımlar

y yükseklik, v aşağı yönlü hız, u gerçekleşen itki ivmesidir:

```math
v' = g - u, \qquad y' = -v, \qquad y(0) = 400\ \text{m}, \quad v(0) = 60\ \text{m/s}, \quad g = 9.81\ \text{m/s}^2, \quad A = 2g
```

Serbest düşüşte $v^2 + 2 g y$ sabittir:

```math
E_0 = v_0^2 + 2 g h = 11448\ \text{m}^2/\text{s}^2
```

$H$ yüksekliğinde ateşleme anındaki hız $v_H = \sqrt{E_0 - 2 g H}$'dir. Sabit $u$ ile net yavaşlama $u - g$, durma koşulu $v_H^2 = 2(u-g)H$'dir. $v_H^2$ yerine konunca $E_0 = 2uH$ bulunur. Buradan $h_b = E_0/(2A)$ = 291.743 m ve $h_\alpha = E_0/(2 \alpha g)$; $h_{1.7}$ = 343.227 m.

Geri besleme yasası: $u_{komut} = \min(v^2/(2\max(y, 10^{-9})) + g,\ A)$.

Bitiş nedeni her koşuda kaydedilir: "y=0" yere varış, "v=0" yukarıda duruş, "y=0 ve v=0" ise ikisinin sayısal çözünürlük içinde (y için 1e-6 m, v için 1e-3 m/s) birlikte olmasıdır. Yere değme anı atlanmış olsaydı bitişte y < 0 görülürdü ve koşu "ATLAMA" diye işaretlenirdi; böyle koşu yoktur. Fren evresinde en büyük çözücü adımı 0.02 s'dir.

## Aşama 0: önceki modelin iyileştirilmesi

**Soru.** Önceki betiklerdeki eksikler giderilince üç durumun sonucu değişiyor mu?

**Yapılanlar.** C itkisinin sabitliği ve u_ates farkı sınamaya alındı. C'nin ateşleme anı ve yüksekliği eklendi. ode45 kodunun gecikme evresine y = 0 olayı kondu. Rapor cümleleri sonuca ve değişkenlere bağlandı. Gölgelenen değişken giderildi, model görüntüsü betiği modeli kendi klasöründen yükleyip pencereleri kapatır oldu, şemadaki çizgi kesişmesi kaldırıldı.

| Sınama | Beklenen | Bulunan | Sonuç |
|---|---|---|---|
| A: Ateşleme anı (s) | 1.596 | 1.59604 | tuttu |
| A: Ateşleme yüksekliği (m) | 291.74 | 291.743 | tuttu |
| A: Ateşleme hızı (m/s) | 75.66 | 75.6571 | tuttu |
| A: Duruş anı (s) | 9.308 | 9.30828 | tuttu |
| A: Son hız (m/s) | 0 | 7.84332e-06 | tuttu |
| A: Son yükseklik (m) | 0 | -1.40779e-19 | tuttu |
| B: Varış anı (s) | 7.746 | 7.74621 | tuttu |
| B: Varış hızı (m/s) | 17.29 | 17.2859 | tuttu |
| B: Son yükseklik (m) | 0 | -9.55913e-15 | tuttu |
| C: Planlanan yükseklik h_alfa (m) | 343.23 | 343.227 | tuttu |
| C: Ateşleme anı (s) | 0.983 | 0.98254 | tuttu |
| C: Ateşleme yüksekliği (m) | 336.31 | 336.312 | tuttu |
| C: Duruş anı (s) | 10.641 | 10.6413 | tuttu |
| C: Ateşlemede itki (g) | 1.735 | 1.73495 | tuttu |
| C: Son hız (m/s) | 0 | 7.38235e-05 | tuttu |
| C: Son yükseklik (m) | 0 | -1.08511e-17 | tuttu |
| C: itkinin ateşleme değerinden en büyük sapması, y > 1 mm (g) | 0 | 6.06107e-06 | tuttu |

**Kuramla karşılaştırma.** Bitiş anının kapalı çözümden farkı A'da -8.0e-07 s, B'de -3.1e-13 s, C'de -6.7e-06 s. Ayrıntı: [asama0/sonuc.md](asama0/sonuc.md).

![Aşama 0 yörüngeleri](asama0/grafikler.png)

![Aşama 0 modeli](asama0/model.png)

## Aşama 1: motorun tepki süresi

Ateşlemeden sonra $\tau u' + u = u_{komut}$, $u = 0$ başlangıcıyla.

### 1a. h_b'de ateşleme, tam itki komutu

**Soru.** tau'lu motor, tau kadar saf gecikmeye denk midir?

**Türetme.** $s$ ateşlemeden sonraki süre, $v_b$ = 75.657 m/s ateşleme hızı olsun. $u_{komut} = A$ sabit olduğundan

```math
u(s) = A(1 - e^{-s/\tau})
```

Bir kez integral alınır ($\int_0^s u = A[s - \tau(1 - e^{-s/\tau})]$):

```math
v(s) = v_b + g s - A\left[s - \tau(1 - e^{-s/\tau})\right]
```

Bir kez daha integral alınır. Üstel terimin iki katlı integrali

```math
\int_0^s [\sigma - \tau + \tau e^{-\sigma/\tau}]d\sigma = s^2/2 - \tau s + \tau^2(1 - e^{-s/\tau})
```

olduğundan

```math
y(s) = h_b - v_b s - \tfrac{1}{2} g s^2 + A\left[\tfrac{1}{2}s^2 - \tau s + \tau^2(1 - e^{-s/\tau})\right]
```

$e^{-s/\tau}$ atılırsa hız $v_b + g s - A(s - \tau)$ olur. Bu, motoru $\tau$ kadar geç ve bir anda açılan inişin hızının aynısıdır. Saf gecikmede yükseklik terimi $A(s-\tau)^2/2 = A[s^2/2 - \tau s + \tau^2/2]$'dir. İki yükseklik arasında kalan fark

```math
\Delta y = A\tau^2 - \tfrac{1}{2}A\tau^2 = \tfrac{1}{2} A \tau^2
```

Yani tau'lu motor hızda tau kadar saf gecikmeye denktir, yükseklikte ise ondan $A\tau^2/2$ kadar yukarıda kalır.

Varış hızı: $a = A - g$ olsun. Motor $s = \tau$'da açılmış sayılırsa hız $v_b + g\tau$, etkin yükseklik $h_b - v_b\tau - g\tau^2/2 + A\tau^2/2$ olur. Sabit yavaşlamadan

```math
v_f^2 = (v_b + g\tau)^2 - 2a\left(h_b - v_b\tau - \tfrac{1}{2}g\tau^2 + \tfrac{1}{2}A\tau^2\right)
```

$v_b^2 = 2 a h_b$ sadeleşir. $v_b\tau$'nun katsayısı $2g + 2a = 2A$, $\tau^2$'nin katsayısı $g^2 + ag - aA = g^2 - a^2$'dir:

```math
v_f = \sqrt{2 A v_b \tau + (g^2 - a^2)\tau^2}, \qquad A = 2g \Rightarrow a = g \Rightarrow v_f = \sqrt{2 A v_b \tau}
```

```math
t_f = t_b + \frac{v_b + A\tau - v_f}{a}
```

**Sonuç.** "Üstel terimli" sütun $y(s) = 0$ denkleminin üstel terim atılmadan bulunan köküdür.

| tau (s) | v_f Simulink (m/s) | v_f kapalı | v_f üstel terimli | v_f saf gecikme | t_f (s) | A tau^2/2 (m) | exp(-s_f/tau) | kapalı formül hatası (m/s) |
|---|---|---|---|---|---|---|---|---|
| 0.05 | 12.1836 | 12.1836 | 12.1836 | 12.2033 | 8.1663 | 0.0245 | 8.5e-58 | -3.6e-12 |
| 0.10 | 17.2302 | 17.2302 | 17.2302 | 17.2859 | 7.7519 | 0.0981 | 1.8e-27 | -1.4e-12 |
| 0.20 | 24.3671 | 24.3671 | 24.3671 | 24.5246 | 7.2244 | 0.3924 | 6.0e-13 | 1.6e-12 |
| 0.30 | 29.8435 | 29.8435 | 29.8435 | 30.1323 | 6.8661 | 0.8829 | 2.3e-08 | 1.2e-07 |
| 0.50 | 38.5272 | 38.5278 | 38.5272 | 39.1473 | 6.3809 | 2.4525 | 7.0e-05 | 6.0e-04 |
| 1.00 | 54.2335 | 54.4866 | 54.2335 | 56.2251 | 5.7484 | 9.8100 | 1.6e-02 | 2.5e-01 |

Kapalı formülün hatası tau = 0.649 s'de 0.01 m/s'ye ulaşır ve sonra hızla büyür. Nedeni varışa kadar geçen sürenin tau'ya oranının küçülmesidir; itki henüz A'ya oturmamıştır. Üstel terim korununca bütün tau değerleri tutar.

![1a varış hızı](asama1/varis_hizi_1a.png)

![1a yörüngeleri](asama1/yorunge_1a.png)

### 1b. Telafi: h_b(tau)

**Soru.** Tam itki komutuyla tam y = 0'da durmak için hangi yükseklikte ateşlenmeli?

**Türetme.** Bilinmeyen fren süresi $s$ ve $E = 1 - e^{-s/\tau}$ olsun. $v(s) = 0$ koşulundan ateşleme hızı, $y(s) = 0$ koşulundan ateşleme yüksekliği bulunur:

```math
v_H = A(s - \tau E) - g s, \qquad H = v_H s + \tfrac{1}{2} g s^2 - A\left[\tfrac{1}{2}s^2 - \tau s + \tau^2 E\right]
```

Serbest düşüş bağıntısı tek bilinmeyenli denklemi verir ve fzero ile çözülür:

```math
v_H(s)^2 + 2 g H(s) - E_0 = 0
```

İniş süresi $(v_H - v_0)/g + s$'dir. Sonuç, $H \le 400$ m ise geçerlidir; bütün satırlar bu koşulu sağlar. Üstel terim atılırsa $(v_H + g\tau)^2 = 2a(H - v_H\tau - g\tau^2/2 + A\tau^2/2)$, $v_H^2 = E_0 - 2gH$ elde edilir.

| tau (s) | h_b(tau) (m) | üstelsiz (m) | h_b'ye göre artış (m) | süre, kuram (s) | süre, Simulink (s) | bitişte y (m) | bitişte v (m/s) | bitiş |
|---|---|---|---|---|---|---|---|---|
| 0.05 | 295.5015 | 295.5015 | 3.758 | 9.30861 | 9.30860 | -2.3e-19 | 7.7e-06 | y=0 ve v=0 |
| 0.10 | 299.2114 | 299.2114 | 7.468 | 9.30958 | 9.30958 | -2.4e-19 | 6.7e-06 | y=0 ve v=0 |
| 0.20 | 306.4872 | 306.4872 | 14.744 | 9.31347 | 9.31347 | -1.6e-18 | 7.8e-06 | y=0 ve v=0 |
| 0.30 | 313.5745 | 313.5745 | 21.831 | 9.31995 | 9.31995 | -5.4e-19 | 5.3e-06 | y=0 ve v=0 |
| 0.50 | 327.1986 | 327.1986 | 35.455 | 9.34066 | 9.34066 | -3.3e-19 | 5.2e-06 | y=0 ve v=0 |
| 1.00 | 358.2249 | 358.2236 | 66.482 | 9.43706 | 9.43706 | -7.3e-19 | 6.5e-06 | y=0 ve v=0 |

![1b yörüngeleri](asama1/yorunge_1b.png)

### 1c. h_1.7'de planlanan ateşleme, geri besleme

**Soru.** Geri besleme motorun gecikmesini kendiliğinden telafi eder mi?

| gecikme (s) | tau (s) | v_f Simulink (m/s) | v_f ode45 (m/s) | en büyük itki (g) | süre (s) | bitiş |
|---|---|---|---|---|---|---|
| 0.1 | 0.05 | 0.00001 | 0.00000 | 1.7533 | 10.5235 | y=0 ve v=0 |
| 0.1 | 0.10 | 0.00002 | 0.00001 | 1.7725 | 10.4060 | y=0 ve v=0 |
| 0.1 | 0.20 | 0.00002 | 0.00002 | 1.8138 | 10.1720 | y=0 ve v=0 |
| 0.1 | 0.30 | 0.00002 | 0.00004 | 1.8597 | 9.9384 | y=0 ve v=0 |
| 0.1 | 0.50 | 0.02229 | 0.02229 | 1.9715 | 9.4661 | y=0 |
| 0.1 | 1.00 | 33.89612 | 33.89612 | 1.9931 | 6.7305 | y=0 |
| 0.0 | 0.05 | 0.00001 | 0.00000 | 1.7174 | 10.7596 | y=0 ve v=0 |
| 0.0 | 0.10 | 0.00002 | 0.00001 | 1.7355 | 10.6388 | y=0 ve v=0 |
| 0.0 | 0.20 | 0.00002 | 0.00002 | 1.7745 | 10.3985 | y=0 ve v=0 |
| 0.0 | 0.30 | 0.00000 | 0.00002 | 1.8176 | 10.1590 | y=0 ve v=0 |
| 0.0 | 0.50 | 0.01627 | 0.01627 | 1.9215 | 9.6767 | y=0 |
| 0.0 | 1.00 | 30.06455 | 30.06455 | 1.9948 | 6.9678 | y=0 |

En büyük itki y > 1 mm iken alınmıştır; son 1 mm'de $v^2/(2y)$ ifadesi 0/0'a gider ve sayısal olarak anlamsızdır.

**Türetme: neden küçük tau'da sorunsuz?** Gereken yavaşlama $k = v^2/(2y)$, gerçekleşen net yavaşlama $q = u - g$ olsun. $v' = -q$ ve $y' = -v$ ile

```math
k' = \frac{v v'}{y} + \frac{v^3}{2y^2} = \frac{v}{y}(k - q)
```

Komut doymamışken $q' = (k - q)/\tau$'dur. Fark $d = k - q$ için

```math
d' = \left(\frac{v}{y} - \frac{1}{\tau}\right) d
```

Yavaşlama sabite yakınken kalan süre $T$ için $v/y = 2/T$'dir. Buradan $d \approx d_0 (T_0/T)^2 e^{-(T_0 - T)/\tau}$ bulunur. Bağıntı yaklaşıktır ve itki yavaşlamayı sabite yaklaştırdıktan sonra geçerlidir; $d_0$ ve $T_0$ o andaki değerlerdir. Fark önce söner, kalan süre $2\tau$'nun altına inince yeniden büyür. Bu yaklaşık bağıntı $T \to 0$'da her $\tau$ için ıraksar; gerçek denklemde ondan önce komut doyar ya da gemi yere sonlu hızla varır. Küçük tau'da $e^{-T_0/\tau}$ çarpanı büyümeyi varıştan hemen önceki çok kısa bir ana iter ve ölçülebilir hız kalmaz; büyük tau'da kalır. Ayrıca itki yükselene kadar k büyür; k + g, A'yı aşarsa komut doyar ve artık tam itki de yetmez.

![1c yörüngeleri](asama1/yorunge_1c.png)

### 1d. Dayanılan en büyük tau

**Soru.** Varış hızı 1 m/s'yi aşmadan tau en çok kaç olabilir? Gecikme + tau tek bir sınıra mı bağlıdır?

**Saf gecikme sınırı.** $h_\alpha$'dan $\delta$ kadar geç ateşlenip tam itkiyle durulabilen en büyük $\delta$, $(v + g\delta)^2 = 2a(h_\alpha - v\delta - g\delta^2/2)$ denkleminin köküdür. alfa = 1.7 için 0.7135 s çıkar; beklenen 0.713 s ile uyuşur. Bu sınır tam duruş içindir; 1 m/s'lik izin sınırı 1 ms'den az oynatır.

| alfa | gecikme (s) | en büyük tau (s) | toplam (s) | saf gecikme sınırı (s) | fark (s) | v_f, tau - 1 ms | v_f, sınırda | v_f, tau + 1 ms |
|---|---|---|---|---|---|---|---|---|
| 1.7 | 0.0 | 0.6216 | 0.6216 | 0.7135 | -0.0919 | 0.703 | 1.000 | 1.292 |
| 1.7 | 0.1 | 0.5454 | 0.6454 | 0.7135 | -0.0681 | 0.541 | 1.000 | 1.396 |
| 1.7 | 0.3 | 0.3824 | 0.6824 | 0.7135 | -0.0311 | 0.003 | 1.000 | 1.615 |
| 1.5 | 0.1 | 0.9664 | 1.0664 | 1.4152 | -0.3488 | 0.989 | 1.000 | 1.011 |
| 1.6 | 0.1 | 0.7746 | 0.8746 | 1.0332 | -0.1586 | 0.905 | 1.000 | 1.106 |
| 1.8 | 0.1 | 0.3199 | 0.4199 | 0.4411 | -0.0212 | 0.000 | 1.000 | 1.692 |
| 1.9 | 0.1 | 0.1039 | 0.2039 | 0.2057 | -0.0018 | 0.000 | 0.999 | 1.921 |

Sınır ode45 ile ikiye bölünerek bulundu, sınırda ve 1 ms iki yanında Simulink ile doğrulandı. Varış hızının tau ile artan olduğu taramayla denetlendi; ikiye bölme bu yüzden geçerlidir.

**Yorum.** Toplam her durumda saf gecikme sınırının altındadır; tau, aynı süreli saf gecikmeden daha zararlıdır. Neden motorun kendisi değildir: baştan tam itki komutu verilseydi aynı yükseklikten gecikmesiz tau = 0.750 s'ye kadar durulabilirdi, bu saf gecikme sınırından büyüktür ($A\tau^2/2$ payı). Zarar yasadan gelir: yasa ateşlemede A'yı değil, o anda yeterli görünen $v^2/(2y) + g$ değerini ister, itki yükselirken geçen süreyi hesaba katmaz. Gecikme arttıkça ilk komut A'ya yaklaşır ve toplam sınıra yaklaşır. alfa küçükken pay geniştir, tau büyür ve 1c'deki ikinci etki (son $2\tau$ içinde farkın büyümesi) baskınlaşır; bu yüzden alfa = 1.5'te açık en büyüktür ve varış hızı sınırda sıçramadan, yavaşça artar.

![Varış hızı ve tau](asama1/varis_hizi_1c_1d.png)

![Toplam gecikme sınırı](asama1/sinir_1d.png)

![Aşama 1 modeli](asama1/model.png)

![Motor alt sistemi](asama1/model_motor.png)

## Aşama 2: yakıt azaldıkça hafifleyen gemi

$m' = -T/c$, $u = T/m$, $0 \le T \le T_{enb} = 2 g m_0$; c = 3210 m/s, m0 = 126 t. Motor anında tepki verir.

**Türetme, 2a.** $T$ sabitken $m = m_0(1 - s/\theta)$, $\theta = m_0 c/T_{enb} = c/(2g)$ = 163.61 s. $u = T/m = -c\thinspace m'/m$ olduğundan

```math
\int_0^s u = c\ln\frac{m_0}{m} = -c\ln(1 - x), \qquad x = s/\theta
```

```math
\int_0^s\!\!\int_0^{\sigma} u = c\theta\left[(1-x)\ln(1-x) + x\right]
```

Durma koşulları 1b'deki yolla kurulur:

```math
v_H = -c\ln(1-x) - g s, \qquad H = v_H s + \tfrac{1}{2}g s^2 - c\theta\left[(1-x)\ln(1-x) + x\right], \qquad v_H^2 + 2gH = E_0
```

Bütün uçuş için $v' = g - u$'nun integrali $v_f = v_0 + g t_f - c\ln(m_0/m_f)$ verir; tam duruşta $c\ln(m_0/m_f) = v_0 + g t_f$'dir. 2b ve 2c'de aynı ifadeler $v(s) = 0$ ya da $y(s) = 0$ köküne kadar izlenir.

**Kuramsal öngörü, 2d.** $T_{komut} = m(v^2/(2y) + g)$ ise $u = T/m = v^2/(2y) + g$ olur, kütle sadeleşir. Denklemler sabit kütleli Durum C'nin aynısıdır, dolayısıyla yörünge de aynıdır. Tek koşul $T \le T_{enb}$'dir. $m \le m_0$ olduğundan $T/T_{enb} = (m/m_0)(u/2g) \le u/A$; sabit kütlede doymayan itki burada da doymaz.

| Durum | ateşleme (m) | gecikme (s) | süre (s) | bitişte y (m) | bitişte v (m/s) | yakıt (kg) | kuram süre | kuram y | kuram v | bitiş |
|---|---|---|---|---|---|---|---|---|---|---|
| 2a | 287.263 | 0.0 | 9.0789 | 0.0000 | 0.0000 | 5717.3 | 9.0789 | 0.0000 | 0.0000 | y=0 ve v=0 |
| 2b | 287.263 | 0.1 | 7.5942 | 0.0000 | 17.8400 | 4496.9 | 7.5942 | 0.0000 | 17.8400 | y=0 |
| 2c | 291.743 | 0.0 | 8.9660 | 8.7608 | 0.0000 | 5675.8 | 8.9660 | 8.7608 | 0.0000 | v=0 |
| 2d | 343.227 | 0.1 | 10.6413 | 0.0000 | 0.0001 | 6290.3 | 10.6413 | 0.0000 | 0.0000 | y=0 ve v=0 |

2a'da bağıntının iki yanı: $c\ln(m_0/m_f)$ = 149.063555 m/s, $v_0 + g t_f$ = 149.063555 m/s.

| Model | ateşleme (m) | süre (s) | fren (s) | yakıt (kg) |
|---|---|---|---|---|
| Hafifleyen gemi, T sabit | 287.263 | 9.0789 | 7.4238 | 5717.3 |
| Sabit A = 2g | 291.743 | 9.3083 | 7.7122 | 5801.6 |

Sabit A satırındaki yakıt, ivmenin 2g'de tutulduğu ve kütlenin $m_0 e^{-As/c}$ ile azaldığı inişindir.

**Yorum.** Gemi hafifledikçe aynı itki daha büyük ivme verir; 2a'nın sonunda 2.0951g'ye ulaşır (`sonuc.csv`'deki 2.0947g, y > 1 mm koşulunu sağlayan son kayıttır). Bu yüzden daha alçakta ateşlemek yeter. 0.1 s geç kalınca varış hızı 17.84 m/s olur; sabit kütlede 17.29 m/s idi. Sabit kütle için hesaplanan yükseklik erken kalır ve gemi 8.76 m'de durur; motor sönerse oradan düşüşün eşdeğer hızı 13.11 m/s'dir. 2d'de sabit kütleli Durum C ile en büyük fark yükseklikte 1.1e-07 m, hızda 4.3e-07 m/s; öngörü doğrulandı. En büyük itkinin T_enb'ye oranı %86.7.

![Aşama 2 yörüngeleri](asama2/yorunge.png)

![Aşama 2 modeli](asama2/model.png)

## Aşama 3: en düşük itki

**Soru.** Yanan motorun itkisi $u_{enaz}$'ın altına inemiyorsa hangi ateşleme yükseklikleri sorun çıkarır?

**Türetme.** $H$'de gecikmesiz ateşlemede yasanın istediği itki

```math
\frac{v_H^2}{2H} + g = \frac{E_0 - 2gH}{2H} + g = \frac{E_0}{2H}
```

Bu değer sınırın altındaysa komut $u_{enaz}$'a takılır. $E_0/(2H) \lt u_{enaz}$ koşulu

```math
H > h_{enaz} = \frac{E_0}{2u_{enaz}}
```

demektir. Takılınca net yavaşlama $u_{enaz} - g$ gerekenden büyüktür, k azalır ve komut sınırdan bir daha ayrılmaz. Gemi

```math
y_s = H - \frac{E_0 - 2gH}{2(u_{enaz} - g)} = \frac{2Hu_{enaz} - E_0}{2(u_{enaz} - g)} = \frac{u_{enaz}}{u_{enaz} - g}(H - h_{enaz})
```

yüksekliğinde durur. Türetme $g \lt u_{enaz} \le A$ ister. Kullanılabilir aralık $h_b \le H \le \min(h_{enaz}, h)$'dır; $h$ düşüşün başladığı yüksekliktir.

| u_enaz (g) | ateşleme (m) | h_enaz (m) | sorunlu | durduğu y (m) | kuram y (m) | bitişte v (m/s) | süre (s) | kuram süre (s) | bitiş |
|---|---|---|---|---|---|---|---|---|---|
| 1.4 | 343.227 | 416.78 | hayır | 0.0000 | 0.0000 | 0.00007 | 10.8807 | 10.8808 | y=0 ve v=0 |
| 1.4 | 360.000 | 416.78 | hayır | 0.0000 | 0.0000 | 0.00006 | 11.5070 | 11.5070 | y=0 ve v=0 |
| 1.4 | 370.000 | 416.78 | hayır | 0.0000 | 0.0000 | 0.00005 | 11.9150 | 11.9151 | y=0 ve v=0 |
| 1.4 | 380.000 | 416.78 | hayır | 0.0000 | 0.0000 | 0.00005 | 12.3528 | 12.3528 | y=0 ve v=0 |
| 1.4 | 395.000 | 416.78 | hayır | 0.0000 | 0.0000 | 0.00004 | 13.0736 | 13.0736 | y=0 ve v=0 |
| 1.6 | 343.227 | 364.68 | hayır | 0.0000 | 0.0000 | 0.00004 | 10.8807 | 10.8808 | y=0 ve v=0 |
| 1.6 | 360.000 | 364.68 | hayır | 0.0000 | 0.0000 | 0.00002 | 11.5070 | 11.5070 | y=0 ve v=0 |
| 1.6 | 370.000 | 364.68 | evet | 14.1896 | 14.1896 | 0.00000 | 11.4766 | 11.4766 | v=0 |
| 1.6 | 380.000 | 364.68 | evet | 40.8563 | 40.8563 | 0.00000 | 11.0596 | 11.0596 | v=0 |
| 1.6 | 395.000 | 364.68 | evet | 80.8563 | 80.8563 | 0.00000 | 10.4144 | 10.4144 | v=0 |

**Yorum.** 1.4g için sınır 416.78 m'dir, 400 m'nin üstündedir; bu düşüşte hiçbir ateşleme yüksekliği sorun çıkarmaz. 1.6g için sınır 364.68 m'dir ve fazladan her metre, durma yüksekliğini 2.67 m artırır.

![Durma yüksekliği](asama3/durma_yuksekligi.png)

![1.6g yörüngeleri](asama3/yorunge_1.6g.png)

![Aşama 3 modeli](asama3/model.png)

![İtki yasası, alt sınırlı](asama3/model_itki_yasasi.png)

## Aşama 4: ölçüm hatası ve rastgele inişler

**Soru.** Bütün etkiler birlikteyken hangi alfa ne kadar güvenlidir ve hangi belirsizlik en etkilidir?

**Yöntem.** Denetleyici 20 Hz'de ölçer; komut iki örnek arasında sabittir. Bu yüzden 0.05 s'lik her aralıkta itki, kütle ve hız kapalı ifadeyle bulunur. $C$ tutulan komut, $T_1, m_1, v_1$ aralık başı değerleri, $k$ itki çarpanı olsun:

```math
T(s) = C + (T_1 - C)e^{-s/\tau}, \qquad m(s) = m_1 - \frac{k}{c}\left[Cs + (T_1 - C)\tau(1 - e^{-s/\tau})\right]
```

```math
v(s) = v_1 + g s + c\ln\frac{m(s)}{m_1}
```

Yükseklik, v'nin en çok 1 ms adımlı Simpson toplamıdır. v = 0 ve y = 0 anları adım içinde ikiye bölmeyle bulunur. Ölçüt eşdeğer varış hızıdır: yere varışta v, yukarıda durursa $\sqrt{2gy}$.

**İtki yasası.** Komut $T_{komut} = \min\left(m\left[v_{olc}^2/(2\max(y_{olc}, 0.3)) + g\right], T_{enb}\right)$'dir. Aşama 1-3'teki $10^{-9}$ m yerine 0.3 m alt sınırı kullanılır; ölçülen yükseklik hata yüzünden sıfıra ya da eksiye düşebilir. Ateşleme kararı, ölçülen yükseklik $h_\alpha$'ya ilk indiği örnekte verilir ve geri alınmaz. $T(s)$ çarpansız itkidir, ateşlemede sıfırdan başlar; gerçekleşen itki $k T(s)$'dir ve $k \gt 1$ iken $T_{enb}$'yi biraz aşabilir. $k$ yakıt debisini de aynı oranda değiştirir, egzoz hızı $c$ aynı kalır; bu yüzden hız denkleminde yalnız $m/m_1$ görünür.

**Doğrulama.** Her alfa için ilk 10 iniş Simulink'te de koşuldu. 50 inişte en büyük fark: eşdeğer hız 4.3e-09 m/s, süre 1.7e-09 s, yakıt 6.3e-07 kg.

**Sonuç.** Oranlar yüzde, köşeli ayraç %95 güven aralığıdır (Wilson). Her satır 2000 iniştir.

| alfa | 1 m/s'yi aşmayan (%) | 2 m/s | 3 m/s | 5 m/s |
|---|---|---|---|---|
| 1.5 | 44.7 [42.5, 46.9] | 81.7 [79.9, 83.3] | 97.5 [96.7, 98.1] | 99.8 [99.4, 99.9] |
| 1.6 | 38.7 [36.6, 40.9] | 75.5 [73.5, 77.3] | 94.7 [93.6, 95.6] | 98.6 [97.9, 99.0] |
| 1.7 | 33.2 [31.1, 35.2] | 66.6 [64.5, 68.6] | 86.9 [85.4, 88.3] | 93.0 [91.8, 94.0] |
| 1.8 | 19.9 [18.2, 21.7] | 37.2 [35.1, 39.3] | 48.7 [46.5, 50.8] | 52.8 [50.6, 55.0] |
| 1.9 | 8.2 [7.1, 9.5] | 14.7 [13.2, 16.3] | 18.8 [17.1, 20.5] | 20.1 [18.4, 21.9] |

| alfa | ortanca (m/s) | %99'luk değer (m/s) | en büyük (m/s) | ortalama yakıt (kg) | ortalama süre (s) |
|---|---|---|---|---|---|
| 1.5 | 1.15 | 3.47 | 6.61 | 6639 | 11.68 |
| 1.6 | 1.29 | 5.99 | 13.69 | 6251 | 10.64 |
| 1.7 | 1.45 | 15.89 | 27.17 | 5956 | 9.90 |
| 1.8 | 3.41 | 33.22 | 38.21 | 5215 | 8.68 |
| 1.9 | 23.58 | 41.65 | 47.16 | 4370 | 7.58 |

![Dağılım](asama4/dagilim.png)

![Başarı oranı](asama4/basari_orani.png)

**1000 ve 2000 iniş** (1000 iniş, aynı dizinin ilk yarısıdır):

| alfa | 1 m/s (%) | 2 m/s (%) | 3 m/s (%) | 5 m/s (%) | %99'luk değer (m/s) |
|---|---|---|---|---|---|
| 1.5 | 43.4 / 44.7 | 81.5 / 81.7 | 97.2 / 97.5 | 99.9 / 99.8 | 3.46 / 3.47 |
| 1.6 | 37.6 / 38.7 | 75.8 / 75.5 | 94.9 / 94.7 | 98.7 / 98.6 | 5.40 / 5.99 |
| 1.7 | 32.3 / 33.2 | 66.6 / 66.6 | 87.5 / 86.9 | 93.5 / 93.0 | 13.85 / 15.89 |
| 1.8 | 19.7 / 19.9 | 36.6 / 37.2 | 49.4 / 48.7 | 53.5 / 52.8 | 32.83 / 33.22 |
| 1.9 | 8.6 / 8.2 | 14.2 / 14.7 | 19.3 / 18.8 | 20.7 / 20.1 | 41.39 / 41.65 |

Oranlar örnekleme belirsizliği içinde aynıdır. %99'luk değer az sayıda kötü inişe dayandığından daha oynaktır.

**Hangi belirsizlik en etkili?** alfa = 1.7'de her satırda tek etki kapatıldı; aynı rastgele sayılar kullanıldığından farklar eşlidir. Değerler başarı oranındaki değişimdir (yüzde puan, ± %95 güven yarı genişliği).

| Durum | 1 m/s | 2 m/s | 3 m/s | 5 m/s | ortanca (m/s) | %99'luk (m/s) |
|---|---|---|---|---|---|---|
| Hiçbiri kapalı değil | +0.0 ± 0.0 | +0.0 ± 0.0 | +0.0 ± 0.0 | +0.0 ± 0.0 | 1.45 | 15.89 |
| Gecikme 0 | +5.6 ± 1.4 | +8.3 ± 1.4 | +7.3 ± 1.2 | +5.7 ± 1.0 | 1.30 | 6.04 |
| Gecikme ortalamada (0.25 s) | +0.4 ± 1.3 | +1.1 ± 1.1 | +2.0 ± 1.0 | +2.1 ± 0.9 | 1.45 | 10.21 |
| tau 0 | -0.3 ± 2.6 | +17.0 ± 1.7 | +7.9 ± 1.2 | +4.9 ± 0.9 | 1.24 | 6.86 |
| tau ortalamada (0.175 s) | -5.6 ± 1.7 | -1.2 ± 1.3 | +0.7 ± 0.9 | +1.1 ± 0.7 | 1.58 | 12.59 |
| İtki hatası yok (k = 1) | +4.7 ± 2.0 | +13.4 ± 1.9 | +11.5 ± 1.5 | +6.3 ± 1.1 | 1.28 | 3.32 |
| Yükseklik sapması yok | +24.0 ± 2.6 | +17.9 ± 1.8 | +2.3 ± 0.8 | +0.1 ± 0.3 | 0.90 | 15.88 |
| Yükseklik gürültüsü yok | +0.7 ± 1.1 | +1.4 ± 0.8 | +0.1 ± 0.4 | +0.1 ± 0.1 | 1.46 | 15.89 |
| Hız gürültüsü yok | +0.8 ± 0.7 | +0.8 ± 0.6 | +0.2 ± 0.3 | +0.2 ± 0.2 | 1.45 | 15.89 |
| Bütün ölçüm hataları yok | +34.1 ± 2.5 | +19.1 ± 1.9 | +2.5 ± 0.8 | +0.1 ± 0.3 | 0.83 | 15.88 |
| Kütle sabit (yakıt etkisi yok) | -3.4 ± 1.1 | -7.6 ± 1.3 | -10.5 ± 1.4 | -9.2 ± 1.3 | 1.69 | 20.14 |

Tablo 2000 inişlik tek takımdandır; güven aralıkları bu takımın içindedir ve başka bir takımda değerler birkaç puan değişebilir. 24000 inişle hesaplanan etkiler `README.md`'dedir ve esas alınır.

Bu takımda en büyük artışı veren tek etki: 1 m/s ölçütünde "Yükseklik sapması yok" (+24.0 puan), 2 m/s'de "Yükseklik sapması yok" (+17.9), 3 m/s'de "İtki hatası yok (k = 1)" (+11.5), 5 m/s'de "İtki hatası yok (k = 1)" (+6.3).

**Yorum.**
- Sıkı ölçütü en çok yükseklik sapması belirler. Denetleyici yeri sapma kadar yanlış bilir: 0.2 m yukarıda durmak bile $\sqrt{2g \cdot 0.2}$ = 1.98 m/s eşdeğer hızdır. Gürültülerin tek başına kapatılması az etkiler. Sapma yokken durum değişir: bütün ölçüm hataları kapatılınca 1 m/s oranı 34.1 puan artar, yalnız sapma kapatılınca 24.0 puan. Yani sapma, gürültünün etkisini örter.
- Gevşek ölçütü itki payı belirler; bu payı itki eksiği, gecikme ve tau birlikte tüketir. alfa = 1.7'de 5 m/s'yi aşan 140 inişin 0 tanesi yukarıda durmuş, kalanı yere çarpmıştır. Bu inişlerde ortalama itki çarpanı 0.966, gecikme 0.368 s, tau 0.209 s'dir; dağılımların ortalamaları 1, 0.25 s ve 0.175 s idi. alfa büyüdükçe pay azalır.
- 2 m/s ölçütünde yükseklik sapması ile tau'nun etkileri yakındır; güven aralıkları örtüşür, aralarında kesin sıralama yapılamaz. 5 m/s ölçütünde itki hatası, gecikme ve tau için de durum aynıdır.
- 2, 3 ve 5 m/s ölçütlerinde gecikmeyi ve tau'yu ortalamaya sabitlemek, sıfırlamaktan çok daha az kazandırır: zararın çoğu değişkenlikten değil, ortalama büyüklüktendir. 1 m/s ölçütünde tau'yu sıfırlamak anlamlı bir kazanç vermez, ortalamaya sabitlemek oranı 5.6 puan düşürür; bu ölçütte tau ile başarı arasında basit bir ilişki yoktur.
- Yakıt etkisini kaldırmak başarıyı düşürür: hafifleyen gemi aynı itkiyle daha çok yavaşlar, bu fazladan paydır.
- alfa = 1.7'de yerden yukarıda duran inişlerin oranı %25.6. Bütün inişler içinde 2 m/s'yi çarparak aşanların oranı %23.9, yukarıda durarak aşanların oranı %9.6.
- Ortalama yakıt çarpan inişleri de içerir. alfa = 1.8 ve 1.9'daki düşük yakıtın bir bölümü tasarruf değil, inişin erken ve sert bitmesidir.
- alfa = 1.5'te bile 1 m/s ölçütünü sağlayanların oranı %44.7. alfa'yı küçültmek ölçüm sapmasını gidermez.

![Etkiler](asama4/etkiler.png)

![İlk 200 iniş](asama4/yorunge_ilk200.png)

![Aşama 4 modeli](asama4/model.png)

![Ölçüm alt sistemi](asama4/model_olcum.png)

![Motor alt sistemi](asama4/model_motor.png)

## Tutmayan sınamalar

Toplam 168 sınama, 1 tutmadı. Bütün liste: [butun_sinamalar.csv](butun_sinamalar.csv).

| Bölüm | Sınama | Beklenen | Bulunan | Sınır | Sonuç |
|---|---|---|---|---|---|
| 1a | tau=1.00 varış hızı, kapalı formül (m/s) | 54.48656 | 54.23353 | 0.01 | TUTMADI |

1a'nın tau = 1 s satırı modelin değil, üstel terimi atan kapalı formülün hatasıdır: varışta $e^{-s/\tau}$ = 0.0157 olup ihmal edilemez. Aynı koşu, üstel terim korunan kuramla 6.5e-13 m/s içinde tutar.

## Sınırlar

- Hareket yalnızca düşeydir; hava direnci, rüzgar ve yönelim yoktur.
- Aşama 1-3 her etkiyi tek başına inceler; birleşik etki yalnız Aşama 4'tedir. Aşama 4'te en düşük itki sınırı yoktur.
- c, m0 ve bütün dağılımlar örnektir. Oranlar bu dağılımlara bağlıdır, gerçek bir araca taşınamaz.
- Aşama 4'te başlangıç yüksekliği ve hızı kesin bilinir, kütle denetleyiciye hatasız verilir, ölçümde süzgeç yoktur.
- Eşdeğer varış hızı, yukarıda duran geminin motoru kapatıp düştüğünü varsayar.
- Geri beslemeli inişin son 1 mm'sinde $v^2/(2y)$ sayısal olarak anlamsızdır. Aşama 0, 1c, 2d ve 3 yörünge dosyalarının son satırlarındaki itki bu yüzden kısa süre sapabilir.
- Simulink ve ode45 kodları aynı çözücü ailesini kullanır; bağımsız olan denklemlerin kuruluşudur. Kapalı çözümler üçüncü denetimdir.
