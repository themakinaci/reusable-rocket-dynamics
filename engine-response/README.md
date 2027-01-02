# Düşey iniş: motorun tepki süresi, hafifleyen gemi ve rastgele inişler

![Motor geç tepki verirse](output/tepki_suresi.gif)

*Turuncu gemi, anında tepki veren motora göre hesaplanan yükseklikte ateşler ve düzeye 29.8 m/s ile varır. Yeşil gemi aynı motorla daha yukarıda ateşler, itkiyi geri beslemeyle ayarlar ve durur.*

[Düşey iniş](../vertical-landing) çalışmasında motor komuta anında uyar, geminin kütlesi değişmez ve ölçümler hatasızdır. Burada bu kabuller sırayla kaldırılır, motorun kısılabildiği en düşük itki de incelenir. Son bölümde tepki süresi, azalan kütle, itki ve ölçüm hatası birlikte, rastgele inişlerle sınanır.

**Sonuçlar** (400 m, 60 m/s, $g = 9.81$ m/s², en büyük itki ivmesi 2g)

- **Tam itkili inişte kısa tepki süresi gecikme gibi davranır.** 0.1 s'lik tepki süresi 17.23 m/s varış hızı demektir; aynı süreli ateşleme gecikmesinde bu değer 17.29 m/s'dir. Buradaki geri besleme yasasında ise dayanılan en büyük tepki süresi, dayanılan en büyük gecikmeden kısadır.
- **Hafifleyen gemi daha alçakta ateşler.** Tam duruş için ateşleme 291.74 m yerine 287.26 m'de olmalıdır. 291.74 m'de ateşleyen gemi 8.76 m yukarıda durur.
- **Motor yeterince kısılamıyorsa erken ateşleme de sorundur.** En düşük itki 1.6g ise 380 m'de ateşleyen gemi 40.86 m'de durur.
- **Pay arttıkça başarı artar.** Örnek hata dağılımlarıyla koşulan 24000 inişte 2 m/s'yi aşmayan inişlerin oranı, fren 1.5g'ye göre planlanırsa %83, 1.7g'de %69, 1.9g'de %14'tür.

## 1. Model

$y$: yükseklik, $v$: aşağı yönlü hız, $T$: itki, $m$: kütle, $u = T/m$: itki ivmesi.

```math
v' = g - u, \qquad y' = -v, \qquad m' = -\frac{T}{c}
```

```math
y(0) = 400\thinspace\text{m}, \qquad v(0) = 60\thinspace\text{m/s}, \qquad E_0 = v_0^2 + 2gh = 11448\thinspace\text{m}^2/\text{s}^2
```

```math
A = 2g, \qquad T_{enb} = A m_0, \qquad c = 3210\thinspace\text{m/s}, \qquad m_0 = 126\thinspace\text{t}
```

$c$ ve $m_0$ örnek değerlerdir, araç verisi değildir. Hareket düşeydir, hava direnci yoktur. Geri besleme yasası önceki çalışmadan alınır: $u = \min \lbrace v^2/(2y) + g, A\rbrace$. Kütle değişirken komut itki olarak verilir: $T = \min \lbrace m(v^2/(2y) + g), T_{enb}\rbrace$. Fren $\alpha g$'ye göre planlanırsa ateşleme yüksekliği $h_\alpha = E_0/(2\alpha g)$'dir.

## 2. Tepki süresi

Motor komuta $\tau$ zaman sabitiyle yaklaşır:

```math
\tau u' + u = u_{komut}
```

**Saf gecikmeyle ilişkisi.** Komut $A$ iken $u = A(1 - e^{-s/\tau})$ olur; $s$, ateşlemeden sonraki süredir. İki kez integral alınıp üstel terim atılırsa hız, motoru $\tau$ kadar geç ve bir anda açılan inişin hızıyla aynıdır. Yükseklik ise ondan $A\tau^2/2$ kadar fazladır. $h_b = E_0/(2A)$ yüksekliğinde ateşlenen inişin varış hızı, $A = 2g$ için

```math
v_f = \sqrt{2 A v_b \tau}
```

$v_b = 75.66$ m/s ateşleme hızıdır.

| $\tau$ (s) | Varış hızı (m/s) | Kapalı formül (m/s) | Aynı süreli saf gecikme (m/s) |
|---|---|---|---|
| 0.05 | 12.184 | 12.184 | 12.203 |
| 0.1 | 17.230 | 17.230 | 17.286 |
| 0.3 | 29.844 | 29.844 | 30.132 |
| 0.5 | 38.527 | 38.528 | 39.147 |
| 1 | 54.234 | 54.487 | 56.225 |

$\tau$ büyüdükçe formül bozulur, çünkü gemi motor tam itkiye ulaşmadan düzeye varır. Hata $\tau = 0.65$ s'de 0.01 m/s'yi aşar.

**Telafi.** $\tau$ biliniyorsa ateşleme yükseltilir: $\tau = 0.1$ s için 299.21 m, 0.3 s için 313.57 m.

**Geri besleme.** Fren 1.7g'ye göre planlanıp 0.1 s geç ateşlenirse yasa $\tau = 0.3$ s'yi kendiliğinden giderir, 1 s'yi gideremez (33.9 m/s). Varış hızı 1 m/s'yi aşmadan dayanılan en büyük $\tau$:

| Ateşleme gecikmesi (s) | En büyük $\tau$ (s) | Toplam (s) | Saf gecikme sınırı (s) |
|---|---|---|---|
| 0 | 0.622 | 0.622 | 0.713 |
| 0.1 | 0.545 | 0.645 | 0.713 |
| 0.3 | 0.382 | 0.682 | 0.713 |

Toplam, saf gecikme sınırının altında kalır. Aynı yükseklikte gecikmesiz ateşlenip baştan tam itki istenseydi $\tau = 0.750$ s'ye dayanılırdı; kaybın kaynağı, motorun gecikmesini hesaba katmayan geri besleme yasasıdır. Yasa ateşlemede $A$'yı değil, o anda yeterli görünen $v^2/(2y) + g$ değerini ister. Ayrıca istenen ve gerçekleşen itki arasındaki fark, komut doymamışken önce söner, kalan süre yaklaşık $2\tau$'nun altına inince yeniden büyür; bu etki büyük $\tau$'da öne çıkar (ayrıntı: [RAPOR.md](matlab/RAPOR.md), Aşama 1c ve 1d).

## 3. Hafifleyen gemi

İtki sabitken kütle azaldıkça ivme büyür; bu inişin sonunda 2.095g'ye ulaşır.

| Durum | Ateşleme (m) | Süre (s) | Sonuç | Yakıt (kg) |
|---|---|---|---|---|
| Tam itki, doğru yükseklik | 287.26 | 9.079 | durur | 5717 |
| Tam itki, 0.1 s geç | 287.26 | 7.594 | 17.84 m/s ile varır | 4497 |
| Tam itki, sabit kütleye göre yükseklik | 291.74 | 8.966 | 8.76 m yukarıda durur | 5676 |
| 1.7g'ye göre plan, geri besleme, 0.1 s geç | 343.23 | 10.641 | durur | 6290 |

Son satırdaki yörünge sabit kütleli inişinkiyle aynıdır. İtki komutu $m(v^2/(2y) + g)$ olarak verildiğinde ivmede kütle sadeleşir.

## 4. En düşük itki

$H$ yüksekliğinde ateşleyen gemiye geri besleme yasası $E_0/(2H)$ ivmesini verir. Motor $u_{enaz}$'ın altına inemiyorsa ve

```math
H > h_{enaz} = \frac{E_0}{2u_{enaz}}
```

ise gemi gerekenden sert yavaşlar ve yere varmadan durur:

```math
y_s = \frac{u_{enaz}}{u_{enaz} - g}(H - h_{enaz})
```

1.6g için sınır 364.68 m'dir. 1.4g için 416.78 m çıkar; bu, düşüşün başladığı 400 m'nin üstündedir, yani bu inişte sorun doğmaz.

![Durma yüksekliği](matlab/asama3/durma_yuksekligi.png)

## 5. Rastgele inişler

![200 rastgele iniş](output/rastgele_inisler.gif)

Bu bölümde tepki süresi, azalan kütle, itki ve ölçüm hatası birliktedir. Denetleyici $t = 0$'dan başlayarak saniyede 20 kez ölçer, komut iki ölçüm arasında sabittir. Ölçülen yükseklik sıfıra ya da eksiye düşebileceği için yasada $y$ yerine $\max(y, 0.3\thinspace\text{m})$ kullanılır. Ölçülen yükseklik $h_\alpha$'ya ilk indiği ölçümde ateşleme komutu verilir ve geri alınmaz. Motor bundan ateşleme gecikmesi kadar sonra, iki ölçüm arasında da olabilen bir anda açılır.

Tepki süresi burada itkiye uygulanır:

```math
\tau T' + T = T_{komut}
```

$T$ ateşlemede sıfırdan başlar. Gerçekleşen itki $kT$, yakıt debisi $kT/c$'dir; $k$ itki çarpanıdır ve $T_{enb}$ sınırından sonra uygulanır. Dağılımlar örnektir:

| Büyüklük | Dağılım |
|---|---|
| Ateşleme gecikmesi | 0–0.5 s, düzgün |
| Tepki süresi $\tau$ | 0.05–0.3 s, düzgün |
| İtki çarpanı $k$ | normal, ortalama 1, standart sapma 0.02 |
| Yükseklik ölçümünde sabit sapma | normal, ortalama 0, standart sapma 0.2 m |
| Ölçüm gürültüsü, her ölçümde bağımsız | normal, ortalama 0, standart sapma 0.1 m ve 0.1 m/s |

Ölçüt **eşdeğer varış hızıdır**: yere varan gemide $v$, $y$ yüksekliğinde duran gemide motor kapanınca kazanacağı $\sqrt{2gy}$.

| $\alpha$ | 2 m/s'yi aşmayan (%) | 5 m/s'yi aşmayan (%) | MATLAB, 2000 iniş: 2 m/s (%) |
|---|---|---|---|
| 1.5 | 83.3 ± 0.5 | 99.8 ± 0.1 | 81.7 [79.9, 83.3] |
| 1.6 | 76.6 ± 0.5 | 98.6 ± 0.1 | 75.5 [73.5, 77.3] |
| 1.7 | 68.9 ± 0.6 | 92.8 ± 0.3 | 66.6 [64.5, 68.6] |
| 1.8 | 39.2 ± 0.6 | 54.1 ± 0.6 | 37.2 [35.1, 39.3] |
| 1.9 | 14.4 ± 0.4 | 19.0 ± 0.5 | 14.7 [13.2, 16.3] |

İlk iki oran sütunu `solve.py` ile koşulan 24000 iniştendir; belirsizlikler %95 güven düzeyindedir. İki programın farkı örneklemden gelir: aynı girdi ve aynı ölçüm gürültüsüyle koşulan inişler iki programda $10^{-9}$ m/s içinde aynıdır. MATLAB'da beş $\alpha$ aynı 2000 girdiyi kullandığı için farklar çoğunlukla aynı yöndedir.

**Neyin etkisi büyük?** $\alpha = 1.7$'de 24000 iniş, her seferinde tek etki kapatılarak aynı girdilerle yinelendi. Değerler oranın değişimidir (yüzde puan, %95 güven):

| Kapatılan etki | 2 m/s'yi aşmayan | 5 m/s'yi aşmayan |
|---|---|---|
| Yükseklik sapması | +14.8 ± 0.5 | +0.1 ± 0.1 |
| Tepki süresi (2 ms) | +14.4 ± 0.5 | +5.7 ± 0.3 |
| İtki hatası | +12.2 ± 0.6 | +6.8 ± 0.3 |
| Ateşleme gecikmesi | +8.0 ± 0.4 | +6.1 ± 0.3 |
| Gecikmenin yalnız değişkenliği (0.25 s sabit) | +1.2 ± 0.3 | +2.3 ± 0.3 |
| Tepki süresinin yalnız değişkenliği (0.175 s sabit) | −1.0 ± 0.4 | +1.3 ± 0.2 |

Sıralama seçilen dağılımlara bağlıdır.

- **2 m/s ölçütünde** yükseklik sapması ile tepki süresi başta ve birbirine yakındır. Yeri 0.2 m yukarıda sanan denetleyici gemiyi orada durdurur, bu 1.98 m/s'lik düşüştür. Yeri aşağıda sanan denetleyici ise gemiyi durmadan yere vardırır.
- **5 m/s ölçütünde** sapmanın etkisi yoktur; itki hatası, gecikme ve tepki süresi aynı payı tüketir. MATLAB'daki 2000 inişte bu hızı aşan 140 inişin tamamı yere çarpmıştır. Bu inişlerde ortalama itki çarpanı 0.966, gecikme 0.37 s, $\tau$ 0.21 s'dir.
- **Gecikme ve tepki süresinin etkisi çoğunlukla ortalamadan gelir**, değişkenliğin payı küçüktür.

[RAPOR.md](matlab/RAPOR.md) aynı tabloyu 2000 inişle verir. O takımda sapmanın 2 m/s etkisi +17.9 puan çıkar; hesap doğrudur, örneklem küçüktür. Buradaki değerler esas alınmalıdır.

$\alpha = 1.5$'in bedeli yakıttır: gecikmesiz inişte 1.7'ye göre yaklaşık 0.7 t ([düşey iniş çalışmasındaki α tablosu](../vertical-landing#2-elle-çözüm)).

## 6. Doğrulama

- `solve.py` 178 denetim yapar: MATLAB sonuçlarını kapalı formüllerle ve ayrı bir sayısal çözümle karşılaştırır, rastgele inişleri yeni girdilerle yineler. 20 denetim yalnız MATLAB tablolarının kendi içinde tutarlılığına bakar.
- Rastgele iniş programları iki ayrı yöntem kullanır: MATLAB'da itki, kütle ve hız kapalı ifadeyle, yükseklik Simpson toplamıyla; Python'da hepsi dördüncü derece Runge–Kutta ile. 250 inişte gürültü dahil bütün girdiler ortaktır; en büyük fark $2 \times 10^{-10}$ m/s'dir. `hepsini_kos` koşulduysa `solve.py` 10000 inişin tamamını karşılaştırır; en büyük fark $10^{-9}$ m/s'dir. Bu sınama aynı denklemlerin doğru çözüldüğünü gösterir, modelin kabullerini sınamaz.
- MATLAB tarafında 168 sınama vardır, biri tutmaz: $\tau = 1$ s'de kapalı formül. Hata formülün üstel terimi atmasındandır (Bölüm 2).
- Her $\alpha$ için ilk 10 iniş Simulink'te de koşulmuştur; varış hızındaki en büyük fark $4.3 \times 10^{-9}$ m/s'dir.

Türetmelerin ve tabloların tamamı: [matlab/RAPOR.md](matlab/RAPOR.md)

## 7. Sınırlar

- Oranlar örnek dağılımlara bağlıdır, gerçek bir aracın başarı oranı değildir.
- Hareket yalnız düşeydir; hava direnci, rüzgar, yönelim ve motor arızası yoktur.
- Rastgele inişlerde en düşük itki sınırı yoktur, başlangıç yüksekliği, hızı ve kütle kesin bilinir, ölçümler süzülmez.
- Motor tek bir zaman sabitiyle anlatılır; itkinin artması ve azalması aynı hızda sayılır. İtki hatası yakıt debisini de aynı oranda değiştirir, egzoz hızı sabittir.
- Geri besleme yasası en basit seçenektir. İtki eksiğini ya da $\tau$'yu öğrenen bir denetleyici daha iyi sonuç verebilir.

## Çalıştırma

```
python solve.py                      # denetimler, bir dakikadan kısa
python solve.py --inis 24000         # rastgele iniş tablosu, birkaç dakika
python solve.py --etki 24000         # etki tablosu, yaklaşık 10 dakika
cd matlab
matlab -batch "hepsini_kos"          # MATLAB R2026b, Simulink
cd ..
python animation.py                  # animasyonlar; ffmpeg ve hepsini_kos çıktısı gerekir
```

Simulink modelleri (`.slx`) depoda değildir, betikler üretir.

---

**English.** This study extends the drag-free vertical landing with engine response time, decreasing mass, a minimum thrust and random errors (400 m, 60 m/s, maximum thrust acceleration 2g). At full thrust, a short first-order engine lag $\tau$ acts almost like an ignition delay of the same length: $\tau = 0.1$ s gives a 17.23 m/s arrival. With the feedback law used here, the largest tolerable lag is shorter than the largest tolerable delay. With decreasing mass the correct ignition altitude drops from 291.74 m to 287.26 m. If thrust cannot go below 1.6g, igniting at 380 m stops the vehicle 40.86 m above the target. In 24000 random landings per case with example error distributions, 83% stay within 2 m/s when the burn is planned at 1.5g, 69% at 1.7g and 14% at 1.9g. These rates depend on the assumed distributions and do not describe any real vehicle.
