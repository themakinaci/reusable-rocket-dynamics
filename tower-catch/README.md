# Starship üst kademesinin kule kollarıyla yakalanması: iniş dinamiği ve kol yükü

![Kule kollarıyla yakalama](output/tower-catch.png)

Flight 16'da Ship 43'ün kule kollarıyla yakalanması (tower catch), yayımlanmış görüntü kaydının analiziyle ölçülür ve modellenir. Önce idealleştirilmiş düşey iniş analitik olarak çözülür ve ispatlanır, ardından varsayımlar üç sayısal modelde sırayla kaldırılır, son olarak her sonuç ölçümle karşılaştırılır.

**Başlıca sonuçlar:**
- Başlangıç koşulları aynı olan inişlerde harcanan yakıt yalnız iniş süresine bağlıdır. En az yakıtlı çözüm, serbest düşüş ve ardından tam itkidir; ateşleme gecikmesine ve itki eksiğine karşı pay içermez (Bölüm 3–6).
- Hava kuvveti yokken ve dönüş yeterince yavaşken, dönüşte kazanılan yatay hızın sıfırlanması gövdenin dikeyi aşmasını gerektirir (Teorem 5, Bölüm 8a).
- İki motorlu fren evresinde ölçülen düşey kuvvet/ağırlık oranı 1.28'dir [1.23–1.34]. Motorlar kapandıktan sonra ölçülen en büyük kol kuvveti/ağırlık oranı, yaklaşık 0.3 s'lik zaman penceresinde 1.23'tür [1.17–1.33].
- Geminin kütlesi, harcadığı yakıt ve kolların sertliği bu kayıttan belirlenemez (Bölüm 11).

SpaceX'in tasarımı, yükleri ya da denetim yöntemi hakkında bilgi verilmez; sonuçlar buradaki modellere ve yayımlanmış görüntü kaydına aittir.

## Soru
Bir üst kademe, yakalama düzeyinden $h$ kadar yukarıda ve aşağı yönlü $v_0$ hızıyla alçalmaktadır. Motorları onu yakalama düzeyinde durdurur, kulenin kolları ağırlığını devralır.

- (a) İtkinin yaptığı iş nedir, iniş biçimine bağlı mıdır?
- (b) Harcanan yakıt neye bağlıdır?
- (c) En az yakıtla iniş hangisidir?
- (d) Bu iniş küçük hatalara ne kadar dayanır?
- (e) Kollara binen en büyük yük nedir?

## Büyüklük mertebeleri
Yuvarlak değerler: $m = 100$ t, $\rho = 1.2$ kg/m³, $C_d = 1$, $A_g = 450$ m² (gövdenin yan alanı). Bunlar örnek değerlerdir: Önceki uçuşların yayınlarında süzülme hızı 94–98 m/s dolayında okunmuştur, yani gerçek $C_dA$ burada alınandan küçüktür.

- **Limit hız.** Yatay süzülmede sürükleme ağırlığı dengeler: $v_t = \sqrt{2mg/(\rho C_dA_g)} \approx 60.3$ m/s (217 km/sa).
- **Hava kütlesi.** Gemi saniyede $\rho A_gv_t \approx 32.6$ t havanın içinden geçer. Sürükleme $(C_d/2)\cdot (32.6\thinspace\text{t/s})\cdot (60.3\thinspace\text{m/s}) \approx 0.98$ MN'dir, geminin ağırlığı kadar.
- **Durma mesafesi.** $T = 2mg$ ile net yavaşlama $g$'dir: 185.3 m ve 6.15 s.
- **Momentum ve itme.** Geminin momentumu $mv_t = 6.03 \times 10^6$ kg·m/s. Motorun itmesi $2mv_t = 12.06 \times 10^6$ N·s, momentumun iki katı: Yarısı hızı sıfırlar, yarısı bu sürede ağırlığı taşır.
- **Enerji.** Kinetik enerji 182 MJ. Motorun yaptığı işin büyüklüğü 364 MJ (gemi üzerinde yapılan işin ortalama gücü 59 MW; egzozun taşıdığı güç değildir), çünkü 185 m'lik alçalmanın potansiyel enerjisi de karşılanır.

Aşağıdaki bölümler bu hesabın hangi parçalarının varsayımdan bağımsız olduğunu gösterir.

## 1. Model
$y$: yakalama düzeyinden yükseklik, $v = -y'$: aşağı yönlü hız, $m$: kütle, $T$: yukarı yönlü itki, $c$: etkin egzoz hızı.

```math
m v' = mg - T \qquad (1)
```

```math
y' = -v \qquad (2)
```

```math
T = -c\thinspace m', \qquad 0 \le T \le T_{\max} \qquad (3)
```

Başlangıç: $y(0) = h \gt 0$, $v(0) = v_0 \ge 0$, $m(0) = m_0$. Bitiş: $y(t_f) = 0$, $v(t_f) = 0$, $m(t_f) = m_f$. $T$ parçalı sürekli, $T_{\max} \gt m_0g$. Gemi yakalama düzeyinin altına inmez: $y \ge 0$. Yakıtın yettiği kabul edilir.

Varsayımlar: Hareket düşeydir. Hava direnci yoktur. $g$ ve $c$ sabittir. İtki 0 ile $T_{\max}$ arasında her değeri gecikmesiz alır. Gemi dikleşme manevrasını bitirmiştir. Bu varsayımlar Bölüm 9'daki modellerde tek tek kaldırılır.

(1), egzozun araca göre $c$ hızıyla atıldığı değişken kütleli hareket denklemidir; $m'v$ terimi içermez, çünkü atılan kütlenin momentumu $T$'nin içindedir.

## 2. İtkinin yaptığı iş (a)
$E = m v^2/2 + m g y$ olsun. İtki yukarı yönlü, $dy = -v \thinspace dt$ olduğundan yaptığı iş, $v$'nin işareti ne olursa olsun, $W = -\int T v \thinspace dt$'dir.

**Sabit kütle.** (1) ve (2)'den

```math
E' = m v v' + m g y' = v\left(mg - T\right) - mgv = -T v
```

$t = 0$'dan $t_f$'ye integral alınır, $E(t_f) = 0$ olduğundan

```math
W = -\left(\frac{m v_0^2}{2} + m g h\right) \qquad (4)
```

**Sonuç 1.** Kütle sabitken itkinin yaptığı iş yalnız başlangıç durumuna bağlıdır. Motorların ne zaman ve ne kadar yandığı sonuca girmez.

**Değişken kütle.** $e = v^2/2 + g y$ birim kütlenin enerjisi olsun. $E = m e$, $e' = -T v/m$. O halde

```math
E' = m' e - T v
```

```math
-W = \int T v \thinspace dt = m_0 e_0 - \int \lvert m' \rvert \thinspace e \thinspace dt \qquad (5)
```

Gemi hiç yükselmiyorsa ($v \ge 0$) $-W = \lvert W \rvert$ olur, $e$ artmaz ve $0 \le e \le e_0$ kalır. $\int \lvert m' \rvert \thinspace dt = m_0 - m_f$ olduğundan

```math
m_f e_0 \le \lvert W \rvert \le m_0 e_0 \qquad (6)
```

$v \ge 0$ yeterli koşuldur, gerekli değildir. Gemi arada yükselirse (6) bozulabilir: $h = 100$ m, $v_0 = 0$ başlangıcından 3.5 s tam itkiyle yükselip sonra en kısa biçimde (serbest düşüş ve tam itki) inen gemide $\lvert W \rvert = 117.31$ MJ, $m_f e_0 = 117.55$ MJ olur ($m_0 = 126$ t, $T_{\max} = 2m_0g$, $c = 3210$ m/s). (4), (5) ve Bölüm 3–4'teki sonuçlar yükselme içeren inişlerde de geçerlidir.

İnişte yakılan kütle toplamın yüzde birkaçı olduğundan işin iniş biçimine bağlılığı da en çok bu kadardır. 300 rastgele iniş profilinde $\lvert W \rvert /(m_0e_0)$ 0.961 ile 0.986 arasında kaldı.

## 3. Yakıt (b)
(1), $m$'ye bölünür ve $T/m = -c m'/m$ yazılır:

```math
v' = g + c \left(\ln m\right)'
```

İntegral alınır:

```math
c \ln\frac{m_0}{m_f} = v_0 + g t_f \qquad (7)
```

```math
\text{yakıt} = m_0 \left[1 - \exp\left(-\frac{v_0 + g t_f}{c}\right)\right] \qquad (8)
```

**Sonuç 2.** Aynı başlangıçtan yapılan inişlerde yakıt yalnız iniş süresine bağlıdır ve süreyle kesin artar. En az yakıtlı iniş, en kısa süreli iniştir.

$g t_f$ terimi yerçekimi kaybıdır (gravity loss). (4) ile (7) birlikte okunur: Yavaş iniş, neredeyse aynı işi daha büyük itmeyle (impulse) yapar.

## 4. En kısa iniş (c)
### 4.1 Sabit itki ivmesi
Önce itkinin birim kütleye verdiği ivmenin üst sınırı sabit alınır: $0 \le T/m \le A$, $A \gt g$. İlk hızla hemen tam itki uygulandığında durma mesafesi $h_{\min} = v_0^2/(2(A - g))$'dir. $y \ge 0$ varsayımı yalnız burada gerekir: Her inişte $v(t) \ge v_0 - (A - g)t$ olur; $v(t_f) = 0$ olduğundan $t_f \ge s_1 = v_0/(A - g)$. Gemi $s_1$ anına kadar en az $h_{\min}$ alçalır; $h \lt h_{\min}$ ise $y(s_1) \le h - h_{\min} \lt 0$ olur. O halde $y \ge 0$ olan bir iniş ancak $h \ge h_{\min}$ ise vardır.

**Teorem 3.** $h \ge h_{\min}$ olsun. En kısa iniş, bir $t_s$ anına kadar serbest düşüş ve sonra tam itkidir. Başka her iniş kesin olarak daha uzun sürer (itkinin sonlu sayıda andaki değeri önemsizdir).

*İspat.* Süresi $t_f$ olan bir iniş alınsın. $v' = g - T/m$ olduğundan $g - A \le v' \le g$. İlk eşitsizlik $t$'den $t_f$'ye, ikincisi 0'dan $t$'ye integrallenir:

```math
v(t) \le v_0 + g t, \qquad v(t) \le (A - g)(t_f - t)
```

```math
h = \int_0^{t_f} v \thinspace dt \le H(t_f), \qquad H(s) = \int_0^s \min\lbrace v_0 + g t, \thinspace (A - g)(s - t)\rbrace \thinspace dt
```

$H$ *kesin artandır.* $s \lt s'$ olsun. $[0, s]$ üzerinde integrand azalmaz. $[s, s']$ üzerinde $t \gt 0$ ve $t \lt s'$ için iki terim de pozitiftir, bu aralığın katkısı kesin pozitiftir. Demek ki $H(s') \gt H(s)$.

*Varlık.* $s_1 = v_0/(A - g)$ için küçük olan hep ikinci terimdir ve $H(s_1) = h_{\min}$. $H$ sürekli ve kesin artandır. $s/4 \le t \le s/2$ aralığında integrand en az $\min \lbrace g, 2(A - g)\rbrace \cdot s/4$ olduğundan $H(s)$, $s^2$ ile orantılı bir alt sınırı aşar; $H$ sınırsızdır. $h \ge h_{\min}$ için $H(t^\ast) = h$ olan tek bir $t^\ast \ge s_1$ vardır; $H(0) = 0 \lt h$ olduğundan $t^\ast \gt 0$. $t_s = ((A - g)t^\ast - v_0)/A \ge 0$ alınsın; $t^\ast - t_s = (gt^\ast + v_0)/A \gt 0$ olduğundan $t_s \lt t^\ast$. $t_s$ anına kadar serbest düşüp sonra tam itki uygulayan geminin hızı her an iki sınırın küçüğüne eşittir ve aldığı yol $H(t^\ast) = h$'dir. $v \ge 0$ olduğundan $y$ azalarak 0'a iner, $y \ge 0$ sağlanır. Bu iniş mümkündür.

*En kısalık ve teklik.* $H(t_f) \ge h = H(t^\ast)$ olduğundan $t_f \ge t^\ast$. $t_f = t^\ast$ ise $v$ ile $\min \lbrace \dots \rbrace$ fonksiyonunun integralleri eşittir; ikisi sürekli ve biri ötekinden büyük olmadığından aynıdırlar. $T = m(g - v')$, $T$'nin sürekli olduğu her noktada belirlenmiş olur. ∎

Ateşleme hızı $v_i = v_0 + g t_s$ ve ateşleme yüksekliği $h_b$ için

```math
h_b = \frac{v_i^2}{2(A - g)}, \qquad v_i^2 = v_0^2 + 2g(h - h_b) \quad\Rightarrow\quad v_i^2 = \frac{(v_0^2 + 2gh)(A - g)}{A} \qquad (9)
```

$v_0 = 60.3$ m/s, $A = 2g$ ve $h = h_b$ için $h_b = 185.3$ m, yakma süresi 6.15 s; $m = 100$ t için $\lvert W \rvert = 364$ MJ.

### 4.2 Sabit en büyük itki, azalan kütle
Gerçekte $T_{\max}$ sabittir, $T_{\max}/m$ yakıt azaldıkça büyür.

Hemen tam itki uygulandığında hız $s_1$ anında sıfırlanır: $v_0 + g s_1 + c \ln (1 - T_{\max} s_1/(c m_0)) = 0$. Sol yan $s_1 = 0$'da $v_0 \ge 0$'dır, $s_1 \to c m_0/T_{\max}$ iken $-\infty$'a gider ve türevi $g - T_{\max}/m \lt 0$'dır; $[0, c m_0/T_{\max})$ aralığında tek bir $s_1$ vardır. Bu inişin yolu $h_{\min}$'dir. $y \ge 0$ koşulu burada da $h \ge h_{\min}$ demektir: Her inişte $m(t) \ge m_0 - T_{\max} t/c$, dolayısıyla $T/m$, hemen tam itki uygulayan geminin itki ivmesini aşmaz ve $v(t)$ o geminin hızından küçük olamaz. O geminin hızı $s_1$'den önce pozitif olduğundan $t_f \ge s_1$ ve $y(s_1) \le h - h_{\min}$.

**Teorem 4.** $h \ge h_{\min}$ olsun. (1)–(3) modelinde de en kısa, dolayısıyla en az yakıtlı iniş, serbest düşüş ve ardından tam itkidir.

*İspat.* $\tau = t_f - t$ olsun. (7), $t$ ile $t_f$ arasına uygulanır: $v(t) = c \ln (m(t)/m_f) - g\tau$. Kütle için iki sınır vardır: $m(t) \le m_0$ ve $\lvert m' \rvert \le T_{\max}/c$ olduğundan $m(t) \le m_f + T_{\max} \tau /c$. Buradan

```math
v(t) \le \min\lbrace v_0 + g t, \thinspace B(\tau, m_f)\rbrace, \qquad B(\tau, \mu) = c \ln\left(1 + \frac{T_{\max} \tau}{c \mu}\right) - g \tau
```

Birinci terim $m = m_0$ halidir. $m_f$, $t_f$'nin fonksiyonudur: $\mu (s) = m_0 \exp (-(v_0 + g s)/c)$, $s$ ile azalır.

```math
h \le H(t_f), \qquad H(s) = \int_0^s \min\lbrace v_0 + g t, \thinspace B(s - t, \mu(s))\rbrace \thinspace dt
```

*Hangi terim etkin?* $\mu (s)$'nin tanımından

```math
B(s - t, \mu(s)) - (v_0 + g t) = c \ln\left[\frac{\mu(s) + T_{\max}(s - t)/c}{m_0}\right] \qquad (9\text{a})
```

İkinci terim ancak ve ancak $\mu (s) + T_{\max}(s - t)/c \le m_0$ iken küçüktür. O zaman $[0, s - t]$ aralığında $\partial B/\partial \tau \ge T_{\max}/m_0 - g \gt 0$ olur; $B$, $\tau$ ile kesin artar ve $B(0, \mu) = 0$ olduğundan $t \lt s$ için pozitiftir.

$H$ *kesin artandır.* $s \lt s'$ olsun. $[0, s]$ üzerinde: $s'$ için birinci terim küçükse integrand azalmamıştır. İkinci terim küçükse, $B$ yukarıda gösterildiği gibi $[0, s' - t]$ aralığında $\tau$'ya göre kesin artan (bütün $\tau$'larda değil) ve $\mu$'ye göre azalan olduğundan

```math
B(s' - t, \mu(s')) \gt B(s - t, \mu(s')) \ge B(s - t, \mu(s))
```

$[s, s']$ üzerinde: birinci terim $t \gt 0$ için, ikinci terim etkin olduğu yerde $t \lt s'$ için pozitiftir, bu aralığın katkısı kesin pozitiftir. Demek ki $H(s') \gt H(s)$.

*Varlık.* $H$ süreklidir. İkinci terim en çok $s - t \le T_0 = c m_0/T_{\max}$ iken etkindir ve etkin olduğu yerde negatif değildir. $s \gt T_0$ için $H(s) \ge \int_0^{s - T_0} (v_0 + g t) \thinspace dt \ge g(s - T_0)^2/2$; $H$ sınırsızdır. $s_1$'in tanımı $\mu (s_1) + T_{\max} s_1/c = m_0$ demektir. (9a)'ya göre $s = s_1$ için ikinci terim her $t$'de etkindir; $H(s_1) = h_{\min}$. $h \ge h_{\min}$ için $H(t^\ast) = h$ olan tek bir $t^\ast \ge s_1$ vardır. Tam itkiye geçiş anı $t_s = t^\ast - c(m_0 - \mu (t^\ast))/T_{\max}$'tır. Aynı eşitlikten bu ifade $t^\ast = s_1$'de sıfırdır; $t^\ast$'a göre türevi $1 - g\mu /T_{\max} \gt 0$ olduğundan $t_s \ge 0$. $H(0) = 0 \lt h$ olduğundan $t^\ast \gt 0$, dolayısıyla $\mu (t^\ast) \lt m_0$ ve $t_s \lt t^\ast$. Serbest düşüş ve tam itkiden oluşan inişte $v$ her an iki sınırın küçüğüne eşittir ve yol $h$'dir; $v \ge 0$ olduğundan $y \ge 0$ kalır.

*En kısalık ve teklik.* $H(t_f) \ge h = H(t^\ast)$ olduğundan $t_f \ge t^\ast$. $t_f = t^\ast$ ise $v = \min \lbrace \dots \rbrace$ ve $m_f = \mu (t^\ast)$ olur; $m(t) = m_f \exp ((v + g\tau)/c)$ belirlenir, $T$'nin sürekli olduğu her noktada ($t \ne t_s$) $T = -c m'$ de belirlenir. ∎

Sayısal sınama: 300 rastgele profilin hiçbiri, aynı başlangıcın en kısa inişinden kısa sürmedi (en küçük fark 1.43 s).

## 5. Yavaş inişin bedeli
(7)'den süresi $\Delta t$ kadar uzun bir iniş için tam olarak

```math
m_f(t_f + \Delta t) = m_f(t_f) \exp\left(-\frac{g \Delta t}{c}\right) \qquad (10)
```

Örnek (gösterim için seçilmiş başlangıç): $h = 400$ m, $v_0 = 60$ m/s, $m_0 = 126$ t, $T_{\max} = 2m_0g$, $c = 3210$ m/s.

| iniş | süre (s) | yakıt (t) | fazlası (t) |
|---|---|---|---|
| en kısa (1.66 s düşüş + 7.42 s yakma) | 9.08 | 5.72 | 0 |
| | 12 | 6.79 | 1.07 |
| | 15 | 7.87 | 2.16 |
| | 18 | 8.95 | 3.24 |
| | 24 | 11.08 | 5.36 |

## 6. En kısa inişin hatalara duyarlılığı (d)
En kısa inişte ateşlemeden sonra itki zaten en büyüktür; geç kalan ya da eksik iten motorun açığını kapatacak pay yoktur. Sabit $A$ ile hesaplanır.

**Gecikme.** Ateşleme $\delta$ kadar gecikirse hız $v_i + g\delta$, kalan yol $h_b - v_i\delta - g\delta^2/2$ olur. Yakalama düzeyine varış hızı $v_c$ için

```math
v_c^2 = (v_i + g\delta)^2 - 2(A - g)\left(h_b - v_i\delta - \frac{g\delta^2}{2}\right)
```

$h_b = v_i^2/(2(A - g))$ yerine konup açılırsa

```math
v_c = \sqrt{A \delta \left(2v_i + g \delta\right)}, \qquad 0 \le \delta \le \frac{v_i}{g}\left(\sqrt{\frac{A}{A - g}} - 1\right) \qquad (11)
```

Koşul, motorun gemi yakalama düzeyine varmadan ateşlenmesidir. Aşılırsa varış hızı $v_i\sqrt{A/(A - g)}$'de kalır; aşağıdaki örnekte sınır 2.55 s ve 85.3 m/s'dir.

**İtki eksiği.** İtki $A$ yerine $(1 - \varepsilon)A$ ise

```math
v_c = \sqrt{2 \varepsilon A h_b} \qquad (12)
```

İkisi de hatanın karekökü ile büyür: Küçük hata, büyük varış hızı verir. $A = 2g$, $v_i = 60.3$ m/s:

| hata | varış hızı (m/s) |
|---|---|
| 0.01 s gecikme | 4.87 |
| 0.05 s | 10.90 |
| 0.10 s | 15.44 |
| 0.50 s | 35.09 |
| %0.1 itki eksiği | 2.70 |
| %1 | 8.53 |
| %5 | 19.07 |

**Pay bırakmak.** Aynı $(h, v_0)$ başlangıcında ateşleme (9)'daki $h_b$'den daha yüksekte, $h_b \le h_a \le h$ olan bir $h_a$'da planlansın; gemi $h$'den $h_a$'ya serbest düşer. Oradaki hız $v_a = \sqrt{v_0^2 + 2g(h - h_a)}$'dır. Gecikme süresince gemi serbest düşer. Tam itkiyle durabilmesi için $h_b$'ye inmeden ateşlemesi yeterli ve gereklidir:

```math
v_a \delta + \frac{g \delta^2}{2} \le h_a - h_b \qquad (13)
```

Örnek: $h = 400$ m, $v_0 = 60$ m/s, $A = 2g$ için $h_b = 291.7$ m. $h_a = 320$ m seçilirse $v_a = 71.9$ m/s ve en büyük gecikme 0.38 s'dir: 28 m'lik pay ancak bu kadar süre kazandırır.

**Sonuç 5.** Erken ve kısılmış yakma (10)'daki yakıtı harcar, karşılığında (13)'teki gecikme payını kazandırır.

(11) ve (12) hataya karşı düzeltme yapılmadığı durum içindir. Kısılabilen motor ve geri beslemeli denetim M1'de incelenir.

## 7. Yakalama yükü (e)
Temas anında ($t = 0$) geminin hızı $v \ge 0$ olsun. Kollar toplam sertliği $k$ olan sönümsüz doğrusal yay kabul edilir. $x$: çökme, $N = kx$: kolların toplam kuvveti. Temastan sonra itki $\theta mg$'de sabit kalır, $0 \le \theta \le 1$.

```math
m x'' = (1 - \theta) m g - k x, \qquad x(0) = 0, \quad x'(0) = v
```

En büyük çökmede $x' = 0$. Enerji korunumu:

```math
\frac{k x_m^2}{2} = \frac{m v^2}{2} + (1 - \theta) m g x_m
```

```math
N_{\max} = k x_m = (1 - \theta) m g + \sqrt{\left((1 - \theta) m g\right)^2 + k m v^2} \qquad (14)
```

Yük iki pime eşit dağılırsa pim başına $N_{\max}/2$. $\theta = 0$ için, durgun çökme $x_s = mg/k$ ile

```math
F_{\mathrm{pim}} = \frac{mg}{2} \left[1 + \sqrt{1 + \frac{v^2}{g x_s}}\right] \qquad (15)
```

**Sonuç 6.** $v = 0$'da bile, motorlar temas anında birden kesilirse $F_{\mathrm{pim}} = mg$ olur: durgun yük $mg/2$'nin iki katı. Sonuç sertliğe bağlı değildir.

**İtkiyi yavaş kısmak.** $v = 0$ iken itki $mg$'den sıfıra $t_r$ sürede doğrusal insin. $\omega = \sqrt{k/m}$, $T_n = 2\pi /\omega$ doğal periyottur. Rampa süresince

```math
x = x_s \left[\frac{t}{t_r} - \frac{\sin(\omega t)}{\omega t_r}\right], \qquad x' = \frac{x_s}{t_r}\left(1 - \cos \omega t\right) \ge 0
```

olduğundan yük rampa içinde tepe yapmaz. Sonrasında $x$, $x_s$ çevresinde $x_s\lvert \sin (\pi t_r/T_n) \rvert /(\pi t_r/T_n)$ genliğiyle salınır; rampa sonundaki değer bu salınımın bir noktasıdır. O halde en büyük yük $t \ge t_r$ aralığında, rampa sonunda ya da sonrasında ulaşılır:

```math
\frac{N_{\max}}{mg} = 1 + \frac{\lvert \sin(\pi t_r/T_n) \rvert}{\pi t_r/T_n} \qquad (16)
```

$t_r \to 0$ limiti 2'dir. Genlik $x_s$'yi aşmadığından gemi kollardan ayrılmaz.

| $t_r/T_n$ | 0 | 0.25 | 0.5 | 1 | 1.5 | 3.3 |
|---|---|---|---|---|---|---|
| $N_{\max}/(mg)$ | 2 | 1.900 | 1.637 | 1.000 | 1.212 | 1.078 |

(14)'ten $\theta = 0$ için $N_{\max}/(mg)$; pim başına yük bunun yarısıdır, oran $m$'ye bağlı değildir:

| $x_s$ (m) | $v = 0$ | 0.5 m/s | 1 m/s |
|---|---|---|---|
| 0.05 | 2.000 | 2.229 | 2.743 |
| 0.10 | 2.000 | 2.120 | 2.421 |
| 0.30 | 2.000 | 2.042 | 2.157 |

Hareket denkleminin sayısal çözümü üç basamağa kadar aynıdır. Kol sertliği için yayımlanmış veri bulunmadığından $x_s$ aralık olarak verilmiştir.

**Kolların payı.** Kolların emdiği enerji $mv^2/2 + mg x_m$'dir. Motorların yaptığı işin yanında küçüktür: Gemiyi motorlar durdurur, kollar kalan hızı ve ağırlığı alır.

**Sınır.** Sönümsüz modelde $v \gt 0$ ise gemi geri sekip kollardan ayrılır. (14) ilk çökmedeki en büyük yüktür, sonrası için sönüm gerekir.

## 8. Asılı denge
Gemi pimler etrafında serbestçe dönebilsin. Kütle merkezi pim ekseninden $\ell$ kadar aşağıda, pim eksenine göre eylemsizlik momenti $I$ olsun.

```math
I \varphi'' = -m g \ell \sin \varphi
```

$\ell \gt 0$ ise $\varphi = 0$ dengesi (Lyapunov anlamında) kararlıdır, küçük salınımın açısal frekansı $\sqrt{mg\ell /I}$'dır. $\ell \lt 0$ ise kararsızdır. Yakalama noktalarının kütle merkezinin üstünde olması bu yüzden gerekir.

## 8a. Dönüşte ters yatmanın gerekliliği
Gemi yatay süzülmeden dikey konuma motorla döner. Soru: Neden dikeyde durmayıp bir süre ters yöne yatar?

Düşey düzlemde rijit gövde alınır. $\varphi$: eksenin dikeyle açısı, burun $+x$ yönündeyken pozitif; $\omega = \varphi'$; $\delta$: motorun gövdeye göre yönlendirme açısı; $\ell$: kütle merkezinin motora uzaklığı; eylemsizlik momenti $\kappa m$; $\kappa$, $\ell \gt 0$ sabit. Atılan yakıtın gövdenin dönmesinden taşıdığı momentum ihmal edilir (aşağıda geri eklenir). Hava kuvveti yoksa

```math
v_x' = \frac{T}{m} \sin(\varphi + \delta), \qquad \kappa \omega' = -\ell \frac{T}{m} \sin \delta \qquad (17)
```

**Teorem 5.** Hareket (17)'ye uysun. Başta $0 \lt \varphi \lt \pi$, $\omega = 0$ ve $v_x = v_{x0} \ge 0$; sonda $\omega = 0$ ve $v_x = 0$ olsun. Dönüş boyunca $\varphi \le \pi$ ve $(\kappa /\ell) \omega^2 \le (T/m) \cos \delta$ sağlansın; uzunluğu pozitif bir zaman aralığında $\sin \varphi \ne 0$ olsun ve eşitsizlik kesin sağlansın. O halde bir an $\varphi \lt 0$ olur: Gemi dikeyi aşıp ters yöne yatar.

*İspat.* Kütle merkezinin eksen boyunca $\kappa /\ell$ kadar burun tarafındaki $P$ noktasının yatay hızı $u = v_x + (\kappa /\ell) \omega \cos \varphi$'dir. (17)'den

```math
u' = \frac{T}{m} \sin(\varphi + \delta) + \frac{\kappa}{\ell}\left(\omega' \cos \varphi - \omega^2 \sin \varphi\right)
```

```math
u' = \sin \varphi \left[\frac{T}{m} \cos \delta - \frac{\kappa}{\ell} \omega^2\right] \qquad (18)
```

çünkü $(\kappa /\ell) \omega' \cos \varphi = -(T/m) \sin \delta \cos \varphi$, $\sin (\varphi + \delta)$'nın ikinci terimini götürür. Uçlarda $\omega = 0$ olduğundan $u(0) = v_{x0}$, $u(t_f) = 0$; (18)'in integrali $-v_{x0} \le 0$'dır. $\varphi$ hiç negatif olmasaydı $\varphi \le \pi$ ile birlikte hep $[0, \pi]$'de kalır, sağ yan hiçbir an negatif olmaz, verilen aralıkta pozitif olur ve integral pozitif çıkardı. Çelişki. ∎

$P$, motorun yan kuvvetinin yatay hareketini etkilemediği noktadır (vuruş merkezi, center of percussion). $\kappa = 231$ m², $\ell = 24$ m için $P$ kütle merkezinin 9.6 m üstündedir. $T/m = 10$ m/s² ve küçük $\delta$ için sınır dönme hızı 58 derece/s'dir; M2'nin bu açıdan sınanan üç çözümünde dönme hızı kendi sınırının 0.53 katını aşmaz.

**İhmal edilen terim.** Egzoz lüleyle birlikte yana savrulur. Bu momentum hesaba katılınca (17)'nin birinci denklemine $(T/(mc)) \ell \omega \cos \varphi$, ikincisine $-(T/(mc))(\ell^2 - \kappa) \omega$ eklenir; (18)'in sağ yanına eklenen terim $(T/(mc))(\kappa /\ell) \omega \cos \varphi$'dir. İşareti belirli olmadığından teorem bu terimle kesin değildir. Sınanan üç M2 çözümünde integrali −0.04 ile −0.05 m/s arasındadır, itkinin verdiği 30–60 m/s'nin yanında küçüktür.

**Hava varken.** (18)'e gövdeye binen hava kuvvetinin payı eklenir. Alçalan ve burnu $+x$ yönünde yatık gemide hava gövdeyi $-x$ yönünde iter, yani itkinin verdiği yatay hızın bir kısmını siler. Bu yüzden teorem havalı durumda kesin değildir: Ters yatma azalır, gemi başta yeterince $-x$ yönünde gidiyorsa ortadan kalkabilir. Büyüklüğü M2 verir.

## 9. Sayısal modeller
Her model bir öncekinin bir varsayımını kaldırır ve özel halde ona ya da kapalı formüle indirgenerek sınanır. Ayrıntı, duyarlılık ve yakınsama ilgili belgededir.

| Model | İçerik | Belge |
|---|---|---|
| M1 | düşey hareket, azalan kütle, hava direnci, motor kademeleri, geri beslemeli denetim, motor arızası | [sim/M1.md](sim/M1.md) |
| M2 | düşey düzlemde rijit gövde, itki yönlendirmesi, hava kuvveti ve momenti | [sim/M2.md](sim/M2.md) |
| M3 | kollara oturma: yay ve sönüm, iki pim, kademeli motor kapanışı | [sim/M3.md](sim/M3.md) |

**M1: Fren ivmesi ve motor arızası.** En düşük itki %25 alınırsa ölçülen iniş (2.76 m/s²: gemiyi 77 m ve 20.5 m/s'den son 1.4 m'ye 1.65 m/s ile getiren sabit yavaşlama; Bölüm 10'daki 2.7 m/s² ise ölçülen yüksekliklere sabit yavaşlamalı eğri uydurularak bulundu), en sert taranan inişten yaklaşık 0.9 t fazla yakar. Karşılığında iki motordan biri söndüğünde kollara 3 m/s'den hızlı varma oranı %2'dir; 8 m/s²'lik frende %50. En düşük itki %35 dolayındaysa sert fren seçeneği büyük ölçüde kalkar ve yavaş inişi motorun alt sınırı açıklar. Veri bu iki açıklamayı ayıramaz.

![Son 77 metre](output/landing-burn.png)

**M2: Dönüşün bedeli.** En az yakıtlı iniş yatay süzülmeden 6.61 t ve 437 m, aynı hızla dik inen gemi için 4.83 t ve 122 m ister. Fark yaklaşık 1.8 t [1.5–2.2] ve 315 m'dir [240–380]. Ters yatmanın büyüklüğü zorunlu değildir: Aynı sürelerde 5° de yeter, 22° de olur; en çok ilk yatay hıza bağlıdır.

![Dikeyi aşmak](output/flip.png)

![Dönüş ve iniş](output/tower-catch.gif)

**M3: Kollara oturma.** Kol özellikleri, ölçülen hareketten ters problem (inverse problem) çözülerek kestirildi. Gemi 22.2 s'de neredeyse durur, son motor sönerken yeniden iner ve 23.6 s'ye kadar yaklaşık 0.6 m alçalır. Son motorun itkisi 21.85 s'den sonra azaldıysa (alevdeki şok aralığı bunu gösterir) kollar 21.9–22.0 s'de, motor sönmeden önce yük almaya başlar ve 21.9–22.2 s arasında yukarı kuvvetin dörtte biri ile beşte ikisi arasını verir. Sertlik iyi belirlenmez.

![Kollara oturma](output/catch.png)

## 10. Araç verileri ve güven düzeyi
| Büyüklük | Değer | Durum |
|---|---|---|
| Uzunluk | 52.1 m | SpaceX araç sayfası; görüntü ölçümünde ölçek olarak kullanılır |
| İnişteki kütle | 126–150 t | 126 t, Block 3 kuru kütlesi için yayımlanmış olası üst sınır [1]; kalan yakıt için ölçüm yok, aralık varsayımdır |
| Raptor 3 deniz düzeyi itkisi | 250 tf | [2]; başka kaynaklarda 280 tf hedefi geçer |
| $c$ | 3210 m/s (327 s) | Raptor 2 dönemine ait deniz düzeyi değeri [3]; Raptor 3 için birincil kaynakta bulunamadı |
| En düşük itki | %25–40 | %40 ikincil kaynakta, sürüm belirtilmeden [3]; %25 akademik bir modelde [9]. Raptor 3 için resmi değer bulunamadı |
| Kollara varış hızı | 1.6–2.0 m/s (21.2–21.6 s); temas anında yaklaşık 1.2 m/s [0.8 – 1.8] | ilki aşağıdaki ölçüm, ikincisi M3 modeli; Flight 16 |
| Kol sertliği | yok | yayımlanmış değer bulunmadı; ters problemden kestirilen aralık M3'te |

**Motor olayları, Flight 16 (Ship 43).** Planlanan çizelge [4] ile SpaceX'in yayımladığı 27 s'lik görüntü kaydından [6] gözle okunan anlar (±0.3 s, ateşlemeden itibaren):

| olay | plan (T+) | plan, ateşlemeden (s) | ölçüm (s) |
|---|---|---|---|
| ateşleme | 22:31:51 | 0 | 0 |
| 3 → 2 motor | 22:32:01 | 10 | 11.0 |
| 2 → 1 motor | 22:32:08 | 17 | 17.7 |
| yakalama ışığının sürekli yanması | – | – | yaklaşık 17.8 |
| kapanış | 22:32:09 | 18 | 18.9 |

Yakalama ışığı 27 s'lik kayıttan değil, canlı yayın görüntüsünden [8] okunup motor anlarıyla eşlenmiştir. Ölçülen anlar planla 1 s içinde uyumludur; bu, kaydın gerçek hızda olduğunu da destekler. Flight 15'in planlanan yakması da 18 s'dir (T+22:32:16 – 22:32:34) [7]. Plan değerleri gerçekleşen süre diye yazılmaz.

**Alçalma, Flight 16.** Geminin üç boyutlu yörüngesi, 27 s'lik kaydın [6] görüntü analiziyle belirlendi. Ateşleme, kayıt zamanıyla 3.4 s'dedir. Betik `sim/olcum.py`, okumalar `sim/olcum_veri.json`.

*Kamera.* Kamera yerinde durup döner. Kuledeki yüzlerce noktanın kareler arasında eşlenmesi her karenin dönmesini ve yakınlaştırmasını verir (ortanca artık 0.3 px, 1920 px genişlikte). Yakınlaştırma sabit değildir, yaklaşık %5 oynar; sabit odak varsayımında artık iki katına çıkar. Geminin görüntüdeki büyümesinin asıl nedeni bakış açısının değişmesidir: Kuyruğun genişliği yalnız %26, görünen boyu %60 büyür.

*Ölçek.* Odak ve merceğin bozulması kuleden tek başına ayrılamaz. Ölçeği geminin bilinen boyu (52.1 m) ve çapı (9 m) bağlar. Her karede burnun ucu ile kuyruktaki dairenin elipsi okunur: 7 okuma, 5 bilinmeyen (kuyruğun yeri ve gövdenin iki yöndeki eğimi). Odak 2200–4800 px aralığında taranır, en küçük ki-kare 3180 px dolayındadır. 17 karenin ortak çözümünde okumaların ki-karesi 38.9, serbestlik derecesi 31'dir. Son üç karede geminin 1° içinde dik olduğu ayrıca varsayılır; bu koşulun ki-kareye katkısı 0.3'tür ve yukarıdaki sayılara katılmamıştır. Ki-kare, seçilen okuma hatası ölçeğine (1920 px genişlikte yaklaşık 1 px) göredir: Okumaların tek bir geometriyle bu düzeyde uyuştuğunu gösterir, ölçeğin kendisini doğrulamaz. Kamera kuleden yaklaşık 220 m [170 – 300] uzakta, kuyruk yakalamada yaklaşık 105 m [80 – 150] yukarıdadır.

| kayıt zamanı (s) | 14.5 | 15.5 | 16.5 | 17.5 | 18.5 | 19.5 | 20.5 | 21.5 |
|---|---|---|---|---|---|---|---|---|
| yakalama konumuna göre yükseklik (m) | 76 | 55 | 39 | 27 | 16 | 8 | 2 | 0 |

İki motorlu evreye (14.5 – 20.5 s) sabit yavaşlama uydurulursa:

| büyüklük | değer | %95 aralık |
|---|---|---|
| 14.5 s'de düşey hız | 20 m/s | 18 – 23 |
| evre boyunca ortalama yavaşlama | 2.7 m/s² | 2.2 – 3.4 |
| yavaşlatan düşey kuvvet/ağırlık, $1 + a/g$ | 1.28 | 1.23 – 1.34 |

Yavaşlama sabit değildir: 15 s'den başlatılan uydurma 2.5, 16 s'den başlatılan 2.1 m/s² verir. Fren evrenin başında daha serttir. 14.5 s'de gemi iki yönde yaklaşık 5° ve 6° eğiktir (eksenin dikeyle açısı 7.5°), 15.5 s'den sonra eğim 3°'yi aşmaz; bakış yönündeki yer değiştirme 5 m içindedir.

Aralıklar 500 yinelemedendir. *Aralıkta olanlar:* bütün okumalara ve elips eksenlerine eklenen rastgele ve ortak hatalar, geminin boyu (±0.3 m), odak. *Olmayanlar:* gövde çapındaki belirsizlik, merceğin ikinci dereceden sonraki bozulması, asal noktanın kaymış olması, kuledeki eşlemenin kendi hatası.

*Son saniyeler.* Gövdedeki 500 noktanın 59.94 kare/s ile izlenmesi (`sim/olcum_temas.py`, M3) iniş hızını 21.2 s'de 1.6, 21.6 s'de 2.0 m/s verir (ölçek belirsizliği yaklaşık %5). Gemi 22.2 s'de neredeyse durur, son motor 22.2 – 22.5 s arasında sönerken yeniden iner ve 23.6 s'ye kadar yaklaşık 0.6 m alçalır (geminin kameraya uzaklığı sabit sayılırsa 0.59, yavaşça değişirse 0.66 m).

**Yayın göstergesi geciklidir.** SpaceX yayınındaki 0.1 km basamaklı yükseklik göstergesi [8] son iki basamak geçişi arasında 100 m düşüş gösterir; görüntü analizi aynı anlar arasında 42 m verir. İki kayıt, motor anları arasındaki ortalama 0.7 s farkla (0.8, 0.6, 0.7 s) eşlenmiştir. Gösterge yaklaşık 4 s [3.3 – 4.5] geç sayılırsa kayıtlar uyuşur. Bu kaba bir değerdir: Kaydırılmış gösterge okumalarından yalnız biri ölçülen aralığa düşer. Gösterge motor olaylarıyla aynı anda okunmuş gibi kullanılmaz.

**Yol ve açı.** Geminin art arda konumlarını gösteren bileşik fotoğrafta (kaynağı ve uçuşu belirlenemedi; görsel burada yer almaz) gemi boyuyla ölçek 0.42 m/px'tir. Gemi ateşleme dolayında yakalama konumundan yaklaşık 680 m yukarıda ve 340 m yandadır. Yataydan (dikeyden 85°) döner, dikeyi aşıp ters yöne yaklaşık 33° yatar ve kuleye yaklaşırken dikleşir. Ters yatma, itkiyle yatay hızı söndürür. Bu ölçüde perspektif düzeltmesi yoktur; uzaklıklar mertebe olarak okunur. Kareler eşit zaman aralıklı olmadığından bu fotoğraftan hız çıkarılmaz.

**İtki/ağırlık** (126 t, 250 tf; tam – en düşük %40 ile): 3 motor 5.95 – 2.38, 2 motor 3.97 – 1.59, 1 motor 1.98 – 0.79. Ölçülen 1.28 [1.23 – 1.34], 250 tf için motor başına şu itki demektir: 126 t'da %32 [31–34], 140 t'da %36 [34–38], 150 t'da %38 [37–40]. En düşük itki %40 ise kütle yaklaşık 156 t [149 – 163] olmalıdır. İtki 280 tf ise yüzdeler onda bir küçülür. Kütle, itki ve alt sınır bilinmediğinden bunlar arasında seçim yapılamaz. İki motorlu evrede yaklaşık 3 t yakıt yanar; hava direnci ağırlığın %1'i dolayındadır.

Tek motor kalınca aynı kısıklıkta çalışsaydı ağırlığın yaklaşık üçte ikisini taşır, gemi duruncaya kadarki sürede yaklaşık 2 m/s hızlanırdı. Ölçülen hız yalnız 0.4 m/s dolayında artar, sonra düşer. Alevdeki şok aralığının uzaması kalan motorun itkisinin artırıldığını gösterir (M3). Şok aralığı 21.85 s'den sonra yeniden kısalır, yani itki azalır. Bu azalma gerçekse M3 modellerinde temas 21.9–22.0 s'de, son motor sönmeden öncedir ve 21.9–22.2 s arasında yukarı kuvvetin dörtte biri ile beşte ikisi arasını kollar verir. İtki sönene kadar yüksek kaldıysa temas daha geç, pay daha küçük olabilir. Bu pay modele bağlıdır, doğrudan ölçülmemiştir.

## 11. Modellerin ölçümle karşılaştırılması
Her satırda karşılaştırmanın ne kadar değer taşıdığı yazılır:
- **Girdi:** Model bu ölçümü zaten kullanıyor. Uyuşma bir şey kanıtlamaz.
- **Sınama:** Ölçüm modele verilmedi, karşılaştırma modeli yanlışlayabilirdi.
- **Uydurma:** Bilinmeyenler bu ölçümden bulundu. Uyuşma yalnız modelin hareketi anlatabildiğini gösterir.

### 11.1 Ölçülen büyüklükler
| Büyüklük | Değer | Kaynak |
|---|---|---|
| Ateşleme, 3 → 2, 2 → 1, 1 → 0 | 3.4, 14.4, 21.1–21.3, 22.2–22.5 s | gözle okuma, M3 |
| 14.5 s'de yükseklik ve hız | 76 m, 20 m/s [18–23] | Bölüm 10 |
| 14.5–20.5 s ortalama yavaşlama | 2.7 m/s² [2.2–3.4] | Bölüm 10 |
| İki motorda düşey kuvvet/ağırlık | 1.28 [1.23–1.34] | Bölüm 10 |
| 14.5 s'de eksenin dikeyle açısı | 7.5° | Bölüm 10 |
| 21.2–21.6 s iniş hızı | 1.6–2.0 m/s | M3 |
| 22.2–23.6 s arasında son alçalma | 0.59–0.66 m | M3 |
| Motorlar sönükken ölçülen en büyük kol kuvveti/ağırlık, ~0.3 s'lik pencerede | 1.23 [1.17–1.33] | M3 |

### 11.2 Model–ölçüm farkları
| Model | Karşılaştırılan | Fark | Değeri |
|---|---|---|---|
| M1 | 14.5 s'den sonra yükseklik | rms 0.8 m, en çok 1.2 m | girdi (başlangıç ve yavaşlama ölçümden) |
| M1 | iki motorlu evrenin süresi | 6.8 s ve 6.8 s | girdi (kapanış eşiği seçildi) |
| M2, çözüm C | 15 s'den sonra yükseklik | en çok 3.2 m | kısmi sınama (iki uçtaki durum, 14.4 ve 21.2 s, ile süreler verildi; yalnız arası serbest) |
| M2, çözüm C | 15 s'den sonra eğimin büyüklüğü | en çok 4.3° | kısmi sınama (aynı nedenle) |
| M2, çözüm A | 14.4 s'de eğim | 29° ve 7.5° | sınama; **uyuşmuyor**, bu ölçüt uçuşu anlatmıyor |
| M2, çözüm C | ateşleme yeri ve ters yatma (bileşik fotoğraf) | 782 m, 334 m, 27° ve 680 m, 340 m, 33° | yalnız mertebe; fotoğrafın uçuşu belirsiz, ilk yatay hız +10 m/s seçildi |
| M3, iki yay / tek yay | 21.3–23.6 s'de yükseklik | rms 1.0 / 1.8 cm | uydurma |
| M3 | motorlar sönükken en büyük kol kuvveti/ağırlık | 1.26 / 1.11 ve 1.23 | uydurma; aynı hareketten |
| M3 | 21.85 s'de itki/ağırlık | 1.35 / 1.32 ve şok aralığından 0.95–1.21 | iki veri arasındaki çelişki (şok aralığı modele şekil ve önsel olarak girer, konum verisi itkiyi yukarı çeker); **fark kapanmadı** |

### 11.3 Analitik sonuçların ölçümle ilişkisi
| Sonuç | Ölçüm | Değerlendirme |
|---|---|---|
| En kısa iniş: serbest düşüş, sonra tam itki (Teorem 3, 4) | Motorlar 3 → 2 → 1 sırayla kapanır, yakma yaklaşık 19 s sürer | Uçuş en kısa iniş değildir. Teorem alt sınırı verir; uçuş bu sınırla çelişmez, onu sınamaz da |
| Dönüşün ideal bedeli (M2) | Yakıt ölçülemez | İdeal iniş 5.7 s ve 6.61 t; ölçülen sürelerle çözümler 11.0–12.1 t. İkisi de model sonucudur |
| Ters yatma gerekir (Teorem 5) | Bileşik fotoğrafta yaklaşık 33° ters yatma | Uyumlu. Teorem havasız durum içindir ve büyüklük vermez |
| Sönümsüz kolda yük, $v = 0$, kapanma 0.2–0.4 s: (16) | 1.23 | Formül, M3'te bulunan çökmelerle (0.71 ve 0.92 m) 1.91–1.98 verir. Ölçülen yük çok küçüktür: sönüm ve kademeli devir göz ardı edilemez |

### 11.4 Sonuçların geçerlilik düzeyi
**Ölçümün desteklediği:**
- İki motorlu frende kuvvet ağırlığın yaklaşık 1.28 katıdır.
- Son motorun itkisi tek kalınca artırılmıştır (alevdeki şok aralığı).
- Gemi 22.2 s'de neredeyse durur, son motor sönerken yeniden iner ve 23.6 s'ye kadar yaklaşık 0.6 m alçalır.
- Son motor söndükten sonra kollarda ölçülen en büyük kuvvet, yaklaşık 0.3 s'lik pencerede, ağırlığın yaklaşık 1.2 katıdır.

**Koşula ya da modele bağlı:**
- Temasın son motor sönmeden önce olması ve kolların payı (itkinin 21.85 s'den sonra azalmış olması koşuluyla).
- Yumuşak frenin nedeni: motor arızasına karşı pay da, motorların en düşük itkisi de açıklayabilir (M1).
- Ters yatmanın büyüklüğü: ilk yatay hıza ve seçilen kumandaya bağlıdır (M2).

**Bu veriyle belirlenemeyen:**
- Geminin kütlesi, yaktığı yakıt, motor başına itki yüzdesi. Kuvvet/ağırlık oranından yalnız kütleye bağlı bir ilişki çıkar: 250 tf için 126 t'da %32, 140 t'da %36, 150 t'da %38.
- Kolların sertliği (ağırlık altında çökme iki yayda 0.7–3.8 m).
- Yaklaşık 0.3 s'den kısa bir çarpma darbesi olup olmadığı.
- SpaceX'in denetim yöntemi ya da tasarım gerekçesi.

## 12. Sınırlar
- Tek uçuş, tek resmi görüntü kaydı. Ölçek geminin bilinen boyu ve çapından gelir; bağımsız bir uzunlukla denetlenmedi.
- M1, M2 ve M3 ayrı ayrı kuruldu, uç uca tek bir benzetim değildir. M1 inişi 1.65 m/s'lik yaklaşma hızında bitirir; M3'te temas anındaki hız yaklaşık 1.2 m/s'dir, çünkü motor arada yavaşlatmayı sürdürür.
- M2 ateşlemede 140 t ile başlar ve 14.4 s'de 132 t'a iner; M1 14.5 s'de 140 t alır.
- (14)–(16) sönümsüz kol içindir.
- Kütle, motor itkisinin alt sınırı, kütle merkezi ve hava katsayıları Block 3 için yayımlanmadığından varsayımdır; duyarlılıkları model belgelerindedir.

**Doğrulama düzeyi.** İspatlar metinde verilmiştir; bir bölümü Lean 4 ile de ispatlandı (Bölüm 13). Formüller `sim/kontrol.py` ile sayısal olarak sınandı. Teoremler ölçümle sınanmadı. Modellerin ölçümle hangi ölçüde sınandığı Bölüm 11'dedir. Çalışma hakem denetiminden geçmemiştir. Teorem 3 ve 4 bilinen en az yakıtlı yumuşak iniş probleminin çözümüyle [5] uyumludur; buradaki ispat temel eşitsizliklerle verilmiştir. Yeni bir sonuç iddiası yoktur.

## 13. Biçimsel ispat (Lean 4, `lean/TowerCatch.lean`)

Biçimsel ispat (formal proof), bilgisayarın her adımını denetlediği ispattır. Dosyada 23 teorem vardır.

Lean ile ispatlananlar:

- **İş ve yakıt:** (4), (5), (6), (7) ve yakıtın süreyle artması.
- **Teorem 3:** en kısalık, en kısa inişin varlığı, durmak için en az $h_{\min}$ kadar alçalmak gerektiği ($y \ge 0$ ile $h \ge h_{\min}$ sonucu sabit $A$ için ayrıca yazılmadı); en kısa inişte hız profilinin ve itkinin tekliği.
- **Bölüm 4.2:** $y \ge 0$ iken $t_f \ge s_1$ ve $h \ge h_{\min}$. $s_1$'in varlığı varsayımdır, ispatı metindedir. **Teorem 4'te** yalnız en kısalık.
- **(11), (12), (13):** Varış hızı enerji denkleminden verilince (11) karekök biçimiyle ve gecikme sınırıyla; (12) karesiyle; (13)'teki koşulun denkliği ve oradaki yüksekliğin (9)'daki $h_b$'ye eşit olduğu.
- **(14):** iki yönlü çalışan sönümsüz yayda yükün üst sınırı; bu değere $x \ge 0$ iken, yani temas kesilmeden ulaşıldığı; $v = 0$, $\theta = 0$ halinde $N_{\max} = 2mg$.
- **Teorem 5:** (17)'ye uyan harekette ters yatmanın gerekliliği. $\varphi (0) \gt 0$ varsayımı Lean'de gerekmez.

Lean'de olmayanlar: Teorem 4'te varlık ve teklik, (16), Bölüm 8, Teorem 5'in ihmal edilen terimi ve havalı hali, sayısal modeller.

| Bölüm | Teoremler |
|---|---|
| 2, 3: iş ve yakıt | `work_const_mass`, `work_var_mass`, `work_bounds`, `fuel_eq`, `fuel_mono` |
| 4.1: sabit itki ivmesi | `opt_exists`, `min_time`, `min_time_unique`, `min_time_thrust_unique`, `height_needed` |
| 4.2: azalan kütle | `min_time_mass`, `height_needed_mass` |
| 6: gecikme, eksik itki, pay | `delay_speed`, `delay_range`, `delay_impact`, `deficit_speed`, `margin_iff`, `margin_height` |
| 7: yakalama yükü | `load_bound`, `load_attained`, `load_attained_first`, `sudden_cutoff` |
| 8a: ters yatma | `overshoot_needed` |

Lean dosyası fiziksel modelin kendisini değil, modelden çıkan sonuçları ispatlar. Bütün teoremler yalnızca Lean'in standart aksiyomlarına (`propext`, `Classical.choice`, `Quot.sound`) dayanır; `sorry` yoktur. Sürümler: Lean 4.36.0, Mathlib v4.36.0.

## Çalıştırma

```
python solve.py              # PNG'ler + GIF; formül denetimleri
python solve.py --no-gif     # yalnızca PNG'ler

python sim/olcum.py          # alçalmanın ölçümü, yaklaşık 5 dakika
python sim/calistir_m1.py    # yaklaşık 40 s
python sim/calistir_m2.py    # yaklaşık yarım saat (iki çekirdek)
python sim/calistir_m3.py    # yaklaşık 20 dakika (iki çekirdek)
python sim/saglamlik.py      # M2 ve M3 sağlamlık denetimi, yaklaşık 15 dakika
python sim/olcum_temas.py video.mp4    # son saniyelerin ölçümü; opencv ve ffmpeg gerekir

cd lean && lake exe cache get && lake build
```

Gerekenler: numpy, scipy, matplotlib (sonuçlar Python 3.13, numpy 2.5.3, scipy 1.18.1, matplotlib 3.11.2 ile üretildi). Klasör ayrı indirilirse depo kökündeki `common/` de gerekir. Görüntü kaydı SpaceX'e aittir, depoda yoktur; bağlantısı kaynaklardadır [6]. Kayıttan okunan değerler `sim/olcum_veri.json` ve `sim/olcum_temas.json` içindedir. `solve.py` uzun hesapları yinelemez, `sim/sonuc/` altındaki çıktıları çizer.

## Kaynaklar
1. "Using Starship to send heavy payloads directly to Europa", Scientific Reports (2026), Ek B. https://www.nature.com/articles/s41598-026-82470-1
2. NASASpaceFlight, "Starship Flight 12: Block 3 Impresses on First Flight" (2026). https://www.nasaspaceflight.com/2026/05/starship-flight-12-block-3-pad-2/
3. Wikipedia, "SpaceX Raptor" (ikincil kaynak). https://en.wikipedia.org/wiki/SpaceX_Raptor
4. Flight 16 planlanan çizelgesi: https://www.starbaseevents.com/flights/16 ve https://starship.beyondstagezero.com/ (ikincil kaynaklar)
5. J. S. Meditch, "On the problem of optimal thrust programming for a lunar soft landing", IEEE Transactions on Automatic Control 9(4) (1964) 477–484. https://doi.org/10.1109/TAC.1964.1105758
6. SpaceX, "Starship 43 landing burn and catch on Flight 16", X, 23.12.2026. https://x.com/SpaceX/status/2135780179980992920
7. "Starship Flight 15: Ship 42 caught by the tower", planlanan zamanlar tablosu. https://www.drohnen.de/97929/starship-flight-15-live-ship-catch-en/
8. StarDash, Flight 16 yakalama verisi, SpaceX yayın görüntüsüyle, X, 23.12.2026. https://stardash.live/
9. L. Chen vd., arXiv:2508.06520 (dönüş ve iniş eniyilemesi, itki %25–100 alınmış). https://arxiv.org/abs/2508.06520

---

**English summary.** Measurement and modelling of a Starship tower catch (Flight 16, Ship 43) from public footage. For an idealized vertical landing, propellant use depends only on landing time, and the minimum-time (hence minimum-propellant) landing is free fall followed by full thrust, also with decreasing mass; its lack of margin against ignition delay and thrust deficit is quantified. Without air forces, and if the turn is slow enough, the flip must overshoot the vertical to cancel the horizontal velocity it creates. Three numerical models relax the assumptions: vertical descent with engine failure (M1), planar rigid-body flip (M2) and contact with the arms (M3). In the footage, the upward force during the two-engine burn is 1.28 times the weight [1.23–1.34], and the peak arm force measured after engine shutdown, over a window of about 0.3 s, is 1.23 times the weight [1.17–1.33]; a shorter impact peak would not be seen. Each comparison is labelled by how independent it is; the arm model needs a higher final thrust than the plume shock spacing suggests, and this difference remains open. Vehicle mass, propellant use and arm stiffness cannot be determined from this footage. 23 theorems are formally proved in Lean 4 with Mathlib. The work has not been peer reviewed and is not affiliated with SpaceX. License: code MIT, other content CC BY 4.0.
