# İnişte motor arızası ve yörünge izleme

**Türkçe** | [English](README.en.md)

![Üç motordan biri 6. saniyede sönerse](output/motor_arizasi.gif)

*İki gemi de aynı planı izler ve 50 m yandan gelir. 6. saniyede üç motordan biri söner. En büyük itki ivmesi 2g olan gemi yere 19.3 m/s ile çarpar, 2.5g olan 0.6 m/s ile iner.*

[Düşey iniş](../vertical-landing) ve [tepki süresi](../engine-response) çalışmalarında bütün motorlar inişin sonuna kadar çalışır, gemi de yalnız düşeyde hareket eder. Burada motorlardan biri söner, gemi yatay sapmayla gelir ve önceden çizilen bir yörüngeyi izler. Sorular: Gemi ne kadar itki payı taşımalıdır? Yedek motor en geç ne zaman açılmalıdır? Hatalar birlikteyken iniş neden başarısız olur?

**Sonuçlar** (400 m, 60 m/s, $g = 9.81$ m/s², üç motor, fren 1.5g'ye göre planlı)

- **Üç motor ve 2g yetmez.** Motorlardan biri hangi yükseklikte sönerse sönsün planı izleyebilmek için gereken en büyük itki ivmesi, motorlar anında tepki verirse düşey inişte 2.25g, 50 m yandan gelirken 2.27g'dir. Tepki süresi 0.1 s olunca bu sınırlar yetmez; benzetimde yalnız 2 m/s'yi aşmadan inmek için bile, yukarı yuvarlanınca 2.30g ve 2.31g gerekir. 2g'de fren başında arızalanan gemi düşey inişte, anında tepki veren motorlarla bile yere 35.7 m/s ile çarpar.
- **Yedek motorun süresi kısadır.** 2g'de ve anında tepki veren motorlarla, geminin tam durabilmesi için yedek, arıza fren başında olursa en geç 5.5 s, 7.8 m yükseklikte olursa 0.78 s sonra açılmalıdır. Tepki süresi bu payı kısaltır (bölüm 2).
- **Rastgele inişlerde kaybın çoğu plandan gelir.** 2.5g'de arızalı inişlerin %46.9'u dört ölçütü birlikte sağlar. Yatay plan her inişte 50 m yerine ölçülen konuma ve hıza göre çizilirse oran %76.0 olur.
- **2.5g her arızayı kurtarmaz.** Motor ilk saniyede sönerse 151 inişin 35'i yere 2 m/s'den hızlı iner.

Oranlar örnek hata dağılımlarına bağlıdır, gerçek bir araca ait değildir.

## 1. Model

$x$ yatay, $y$ yukarı, $\theta$ geminin düşeyden eğimi, $u = T/m$ itki ivmesidir. Hava direnci yoktur, kütle sabittir.

```math
\ddot x = k\,u\sin\theta + a_r,\qquad \ddot y = k\,u\cos\theta - g,\qquad \tau_\theta\dot\theta + \theta = \theta_{komut}
```

$k$ itki çarpanı, $a_r$ rüzgarın kaba karşılığı olan sabit yatay ivmedir. Eğim komutu 15 dereceyle sınırlıdır, $\tau_\theta = 0.5$ s alınır. $N$ özdeş motor birlikte en çok $A$, her biri $A/N$ verir ve komuta $\tau$ zaman sabitiyle yaklaşır. Arızada bir motorun itkisi bir anda sıfırlanır, komut kalan motorlara eşit bölünür.

Fren $\alpha g$'ye göre planlanır. $E_0 = 60^2 + 2g\cdot 400 = 11448$ m²/s² ise fren $h_a = E_0/(2\alpha g)$ yüksekliğinde başlar; $\alpha = 1.5$ için 388.99 m. Zaman bu andan ölçülür: $t = 0$'da gemi $h_a$'dadır, aşağı hızı $v_a = \sqrt{60^2 + 2g(400 - h_a)} = 61.77$ m/s'dir, dik durur ve motorları kapalıdır. Başlangıç konumu $x_0$ ve yatay hız da bu ana aittir.

**Plan.** Düşeyde sabit yavaşlamayla 0.5 m yükseklikte 0.5 m/s'ye inilir, sonra bu hızla yere varılır. Yavaşlama $a_d = (v_a^2 - 0.5^2)/(2(h_a - 0.5)) = 4.911$ m/s²'dir ve $t_p = (v_a - 0.5)/a_d = 12.48$ s sürer. Yatayda, $s = t/t_p$ olmak üzere, başta ölçülen konum $x_b$ ve hız $v_b$'yi alan, sonda konumu, hızı ve ivmesi sıfır olan beşinci derece polinom kullanılır:

```math
x_{plan} = x_b(1-10s^3+15s^4-6s^5) + v_b t_p(s-6s^3+8s^4-3s^5)
```

**Denetleyici.** Sapma $e = r_{\text{ölçülen}} - r_{plan}$ ise istenen ivme iki eksende aynı kazançlarla bulunur:

```math
a = \ddot r_{plan} - K_p e - K_d \dot e - K_i\!\int\! e\,dt,\qquad K_p = w^2,\quad K_d = \sqrt2\,w
```

Bu, planın ivmesi ileri besleme olarak eklenen bir PID yasasıdır; integral olmadan PD olur. $K_p$ ve $K_d$, çift integratör için LQR çözümüdür. Kodda ve MATLAB raporlarında bu iki yasa, integrale ve durum geri beslemesine göre PI ve P diye adlandırılmıştır. Aksi yazılmadıkça $w = 1.5$ 1/s, $K_i = 0.2$ 1/s³'tür. Önce eğim, sonra düşey isteği karşılayacak itki seçilir:

```math
\theta_{komut} = \mathrm{atan2}\big(a_x,\ \max(a_y+g,\,0)\big)\ \ (|\theta_{komut}|\le 15^\circ),\qquad u_{komut} = \frac{\max(a_y+g,\,0)}{\cos\theta_{komut}}
```

Sıra önemlidir. İstenen vektörün boyu, sınırlanmış eğimle uygulanırsa büyük yatay istek gemiyi yukarı iter ve rastgele inişlerin %1.6–4.5'i 40 saniyede yere varmaz.

**Ayrıntılar.** Ateşleme, ölçülen değil gerçek $h_a$'dan gecikme süresi kadar sonradır; o ana kadar itki ve eğim komutu sıfırdır. Aksi yazılmadıkça gecikme 0, $\tau = 0.1$ s, $k = 1$, $a_r = 0$'dır. İtki komutu çalışan motorların toplam sınırını aşmaz. İtki ya da eğim komutu sınırdayken, $a_y + g$ eksiyken ve ateşlemeden önce iki eksenin integrali birlikte durur; integraller sıfırdan başlar. Yatay planda $x_b = x_0 + b_x$, $v_b$ başlangıçtaki yatay hızdır. Denetleyici konumu sabit bir sapmayla $(b_x, b_y)$ ölçer, hızı hatasız bilir. Düşey plan 0.5 m/s'lik inişi, yatay plan $x = 0$'ı gemi yere varana dek sürdürür. $k$, komut sınırlandıktan sonra uygulanır. Yedek motor öbürlerinin eşidir ($A/N$, aynı $\tau$) ve sıfır itkiden açılır. 40 saniyede yere varmayan iniş, varmamış sayılır.

## 2. Motor arızası

Bu bölüm düşey iniş ve anında tepki veren motorlar ($\tau = 0$) içindir; bölüm 1'deki 0.5 m/s'lik son evre yoktur. Denetleyici, yerde tam duracak itkiyi her an yeniden hesaplar: $u = \min(v^2/(2y) + g, \text{sınır})$. Bu yörüngede $v^2 = 2(\alpha - 1)g\cdot y$ ve $u = \alpha g$'dir. $h_f$ yüksekliğindeki arızadan sonra en büyük itki $A' = A(N - 1)/N$ olur.

- $A' \ge \alpha g$ ise yörünge değişmez, gemi durur.
- $A' \lt \alpha g$ ise gemi en çok $A' - g$ ile yavaşlar ve yere

```math
v_{yer} = \sqrt{2(\alpha g - A')h_f}
```

hızıyla varır. Arıza ne kadar alçakta olursa olsun bu hız sıfır olmaz. Planlanabilen en küçük $\alpha$, frenin 400 m'de başladığı 1.4587'dir. Gereken en küçük $A$:

| Motor sayısı | $\alpha = 1.4587$ | $\alpha = 1.5$ |
|---|---|---|
| 2 | 2.917g | 3.000g |
| 3 | 2.188g | 2.250g |
| 4 | 1.945g | 2.000g |
| 6 | 1.750g | 1.800g |

![Gereken en küçük itki](matlab/asama2/gereken_A_2b.png)

$A = 2g$ ve üç motorla, yedek açılmazsa varış hızı ve geminin tam durabilmesi için yedeğin açılabileceği en geç süre:

| Arıza yüksekliği | Varış hızı, $\alpha = 1.5$ (m/s) | Varış hızı, $\alpha = 1.7$ (m/s) | Yedek için süre, $\alpha = 1.5$ (s) | Yedek için süre, $\alpha = 1.7$ (s) |
|---|---|---|---|---|
| $h_a$ | 35.67 | 49.69 | 5.53 | 2.39 |
| $0.5 h_a$ | 25.22 | 35.14 | 3.91 | 1.69 |
| $0.1 h_a$ | 11.28 | 15.71 | 1.75 | 0.75 |
| $0.02 h_a$ | 5.04 | 7.03 | 0.78 | 0.34 |

Erken ve yumuşak fren (küçük $\alpha$) hem çarpma hızını düşürür hem yedek motora süre kazandırır. 

Tepki süresi 0.2 s iken yerde tam durmak mümkün olmadığından süre, 2 m/s'yi aşmama ölçütüyle bulunur ($A = 2g$, üç motor, $\alpha = 1.5$; ilk iki sütun yedeksiz varış hızı, son iki sütun yedek için en geç süre):

| Arıza yüksekliği | Hız, $\tau = 0$ (m/s) | Hız, $\tau = 0.2$ s (m/s) | Süre, $\tau = 0$ (s) | Süre, $\tau = 0.2$ s (s) |
|---|---|---|---|---|
| $h_a$ | 35.67 | 39.98 | 5.54 | 4.51 |
| $0.75 h_a$ | 30.89 | 36.24 | 4.80 | 3.58 |
| $0.5 h_a$ | 25.22 | 29.76 | 3.92 | 2.86 |
| $0.25 h_a$ | 17.83 | 21.30 | 2.78 | 1.92 |
| $0.1 h_a$ | 11.28 | 13.79 | 1.77 | 1.09 |
| $0.02 h_a$ | 5.04 | 6.60 | 0.83 | 0.33 |

## 3. Yatay sapma

Eğim sınırı planlanabilen yatay sapmayı da sınırlar. $v_b = 0$ için planın en büyük yatay ivmesi $(10/\sqrt{3})x_0/t_p^2$'dir; bu 15 derecede karşılanabilen en büyük sapmayı verir:

```math
x_{0,enb} = \frac{\sqrt3}{10}\,t_p^2\,(a_d+g)\tan 15^\circ = 106.4\ \text{m}
```

$a_d$ planın düşey yavaşlamasıdır. Yönelimin gecikmesi yüzünden komut 76 m'den sonra sınıra değmeye başlar; 100 m'de gemi hedefe varır, 125 m'de 36 m kaçırır.

50 m'lik sapma gereken itkiyi yalnız %0.79 artırır, üç motor için 2.251g'den 2.269g'ye. Bu değerler, anında tepki veren motorların planı aynen izleyebilmesi içindir. Tepki süresi olan benzetimde (PID), arıza hangi anda olursa olsun yere 2 m/s'yi aşmadan inmek için daha büyük itki gerekir:

| Tepki süresi $\tau$ (s) | Sapmasız | 50 m sapmayla |
|---|---|---|
| 0, formül | 2.251g | 2.269g |
| 0.1 | 2.292g | 2.303g |
| 0.2 | 2.336g | 2.348g |

Eşikler 0.001g aralıkla ve yukarı yuvarlanarak bulundu; arıza anı ilk saniyede 0.01 s, sonra 0.1 s aralıkla tarandı. Formülün üstünde gereken payı yatay sapma değil, ağırlıkla motorun tepki süresi belirler. En kötü an tam fren başı değildir: $\tau = 0.1$ s iken 0.12., $\tau = 0.2$ s iken 10.5. saniye dolayındadır. İlk durumun nedeni şudur: fren başında sönen motorun yerine kalan ikisi hemen tam itkiye yönelir; 0.12. saniyede sönerse, komut o ana kadar üç motora bölündüğü için bu iki motor daha az itki kazanmıştır ve oradan hızlanmak zorunda kalır. $\tau = 0.2$ s'de öne çıkan geç arızada ise yavaş motorun, itki düşüşünü yere varmadan kapatacak zamanı azdır. Pay azken fark büyüktür: 2.300g'lik gemi, arıza fren başında olursa 0.7 m/s ile, 0.12. saniyede olursa 4.3 m/s ile iner.

## 4. Rastgele inişler

![Aynı 200 iniş, iki yatay plan](output/iki_plan.gif)

*A = 2.5g, her inişte bir motor rastgele bir anda söner. Solda plan her zaman 50 m'den başlar, sağda ölçülen konumdan ve hızdan.*

| Büyüklük | Dağılım |
|---|---|
| Ateşleme gecikmesi | 0–0.5 s, düzgün |
| $\tau$ ve $\tau_\theta$ | 0.05–0.3 s ve 0.3–0.7 s, düzgün |
| İtki çarpanı $k$ | normal, ortalama 1, standart sapma 0.02 |
| Yatay ivme $a_r$ | normal, ortalama 0, standart sapma 0.3 m/s² |
| Başlangıç konumu ve yatay hız | normal, 50 ± 10 m ve 0 ± 1 m/s |
| Konum ölçümünde sabit sapma, $x$ ve $y$ | normal, standart sapma 0.5 m ve 0.2 m |
| Arıza anı | 0–12.48 s, düzgün |

Dağılımlar örnektir. İniş, düşey hız 2 m/s'yi, hedefe uzaklık 5 m'yi, yatay hız 1 m/s'yi ve eğim 3 dereceyi aşmazsa **başarılı** sayılır. Her satır aynı 2000 girdiyle koşuldu (PID, % ve %95 güven aralığı):

| Durum | Plan 50 m'ye göre | Plan ölçülen duruma göre |
|---|---|---|
| 2g, arızasız | 48.6 [46.4, 50.8] | 78.3 [76.4, 80.1] |
| 2g, arızalı | 2.5 [1.9, 3.3] | 4.0 [3.2, 5.0] |
| 2g, arızalı, yedek 1 s sonra açılır | 38.2 [36.1, 40.4] | 60.9 [58.7, 63.0] |
| 2.5g, arızasız | 47.9 [45.7, 50.1] | 77.9 [76.0, 79.7] |
| 2.5g, arızalı | 46.9 [44.7, 49.1] | 76.0 [74.0, 77.8] |

Eski planda başarı, başlangıç konumu 50 m'den uzaklaştıkça düşer. Yeni planda bu bağımlılık kalmaz:

![Başlangıç konumunun hatasına göre başarı](matlab/asama5/x0_hatasi_5c.png)

**Kalan kayıp nereden geliyor?** 2.5g, arızasız, yeni plan; her seferinde bir etken kapatıldı:

| Kapatılan etken | Başarı (%) | Değişim (yüzde puan, %95) |
|---|---|---|
| Hiçbiri | 77.9 | |
| Yatay ivme $a_r$ | 96.0 | +18.1 ± 1.8 |
| Tepki süreleri en küçük ($\tau = 0.05$ s, $\tau_\theta = 0.3$ s) | 85.6 | +7.7 ± 1.5 |
| Ölçüm sapması | 82.2 | +4.3 ± 1.4 |
| İtki hatası | 78.1 | +0.2 ± 0.6 |
| Ateşleme gecikmesi | 77.0 | −1.0 ± 0.9 |
| Hepsi | 100.0 | +22.1 ± 1.8 |

Arızasız inişte kaybın neredeyse tamamı eğim ölçütündendir. Yatay ivmeyi dengelemek için gemi $\tan \theta = -a_r /g$ kadar eğik kalmalıdır; bu açı inişlerin %8.3'ünde tek başına 3 dereceyi aşar. Eğim ölçütünü kaçıran 441 inişin 302'sinde denge açısı 3 derecenin altındadır; sınırı, $a_r$ ile tepki sürelerinin ve ölçüm sapmasının yere değme anındaki birleşik etkisi aştırır.

**Arızanın bedeli** 2.5g'de 1.95 ± 0.94 puandır. 2 m/s'den hızlı inen 43 inişin 35'inde motor ilk 1 saniyede, 8'inde 10. saniyeden sonra söner; bu iki aralığın dışında hiç yoktur. İlk saniyede motorlar geç açılmış, gemi planın gerisindedir ve iki motorun payı açığı kapatmaya yetmez.

**Kazanç seçimi.** $w = 0.75$ ve onunla birlikte küçültülen $K_i = 0.2(w/1.5)^3 = 0.025$ 1/s³, seçimde kullanılmayan 2000 yeni girdide arızalı inişlerin başarısını %76.6'dan %80.1'e çıkarır. Ancak 2 m/s'den hızlı inişler %1.8'den %4.4'e yükselir. Sert iniş birkaç derecelik eğimden ağır bir kusur olduğu için ana sonuçlarda $w = 1.5$ bırakıldı. İntegral terimi (PID), PD yasasına göre başarı oranında pratikte bir fark yaratmaz (yeni planda eşli farklar en çok 0.4 puandır).

## 5. Doğrulama

- Aynı denklemler dört ayrı yolla çözüldü: MATLAB'da `ode45`, MATLAB'da toplu Runge–Kutta, Simulink ve bu klasördeki `model.py`.
- `model.py`, MATLAB'ın 40000 inişini (10 durum, iki plan, 2000 girdi) aynı girdilerle yineler. Başarı kararı hiçbir inişte değişmez; farklar `solve.py`'nin sınırları olan 0.02 m/s, 0.02 m ve 0.1 derecenin altındadır (görülen en büyükler 0.011 m/s, 0.009 m ve 0.06 derece).
- `solve.py` kapalı formülleri, MATLAB tablolarını ve rastgele inişleri denetler. `--tam` seçeneği 2000 girdinin tamamını ve kazanç taramasını da koşar.
- MATLAB tarafında 250 sınama vardır, hepsi tutar. İlk denemelerde tutmayanlar ve nedenleri raporlardadır.

Bu denetimler denklemlerin doğru çözüldüğünü gösterir, modelin kabullerini sınamaz.

Türetmelerin ve tabloların tamamı: [Aşama 1–4](matlab/RAPOR.md), [plan ve kalan kayıp](matlab/asama5/RAPOR-5.md), [yapılan seçimler](matlab/KARARLAR.md)

## 6. Sınırlar

- Oranlar örnek dağılımlara bağlıdır, gerçek bir aracın başarı oranı değildir.
- **Arıza dönme momenti doğurmaz.** Gerçekte merkezde olmayan bir motorun sönmesi gemiyi döndürür. Eksenin çevresine eşit aralıkla dizilmiş ve eksene paralel iten üç motorda bu moment, kalan iki motor kısılarak dengelenemez, çünkü eksen bu iki motoru birleştiren doğrunun üstünde değildir. Başka bir moment kaynağı yoksa motorların yönlendirilmesi gerekir. Bunun 2.25–2.35g sınırlarına etkisi burada hesaplanmadı. Arızalı başarı oranları bu yüzden iyimserdir.
- Denetleyici arızayı anında bilir ve yalnız bir motor sönebilir.
- Hareket tek bir düşey düzlemdedir; bu düzlemin dışına sapma ve geminin kendi ekseni çevresinde dönmesi yoktur. Eğim tek bir zaman sabitiyle anlatılır; açısal hız, hava direnci ve kütle azalması yoktur. Rüzgar sabit bir ivmedir.
- Hız ölçümü hatasızdır, konum ölçümünde gürültü yoktur, plan uçuşta yenilenmez. Başlangıç hızı hatalı ölçülürse yeni planın kazancı azalabilir. Gürültü, hız kazancıyla ($K_d$) büyür; hesaba katılırsa kazanç seçimi değişebilir.
- Sonuçlar bu boyut ve hızlar içindir. Küçük ölçekli bir araca olduğu gibi taşınamaz; tepki süresi, en düşük itki ve dönme momenti o araç için yeniden hesaplanmalıdır.
- **Motorların en düşük itki sınırı yoktur.** 2.5g'lik gemi 0.5 m/s ile inerken toplam 1g, yani motor başına en büyük itkinin %40'ını kullanır. Ateşlemeden sonra $5\tau$ geçtikten sonra bakıldığında, arızasız 2000 inişin %99.5'inde motor başına itki ($k$ hariç) bir an bunun altına iner; inişlerdeki en düşük değerin ortancası %35, en küçüğü %23.5'tir. Motorlar bu kadar kısılamıyorsa son evre bu biçimde uygulanamaz; motor kapatmak ya da planı değiştirmek gerekir. Yakıt harcandıkça gemi hafifler ve en düşük itki daha büyük bir ivme verir; kütlenin sabit alınması bu sorunu olduğundan küçük gösterir. İtki payını artırmak bu yüzden bedelsiz değildir.

## Çalıştırma

```
python solve.py                      # denetimler, iki üç dakika
python solve.py --tam                # 2000 girdinin tamamı ve kazanç taraması, yarım saatten kısa
python solve.py --inis 24000         # yeni rastgele girdilerle oranlar, uzun sürer
python animation.py                  # animasyonlar, ffmpeg gerekir
python animation.py --en             # aynı animasyonlar ve bir grafik, İngilizce yazılarla
cd matlab
matlab -batch "hepsini_kos"          # MATLAB R2026b, Simulink; yaklaşık 30 dakika
```

Simulink modelleri (`.slx`) ve saniyede 60 örnekli yörünge dosyaları depoda değildir, betikler üretir.

---

**English.** Engine-out landing with trajectory tracking (400 m, 60 m/s, three engines, burn planned at 1.5g, no drag, constant mass). With engines that respond instantly, a vertical landing survives one engine failure at every altitude only if $A(N-1)/N \ge \alpha g$: with three engines the maximum thrust acceleration must be at least 2.25g, or 2.27g when the vehicle starts 50 m to the side. With a 0.1 s engine time constant, even touching down at no more than 2 m/s for every failure time requires 2.292g and 2.303g in simulation. At 2g, a failure at the start of a vertical burn ends in a 35.7 m/s impact even with instant response; to come to a full stop, a standby engine must start within 5.5 s, or within 0.78 s if the failure occurs at 7.8 m. In 2000 random landings with example error distributions and a random engine failure, 46.9% meet all four touchdown criteria at 2.5g when the lateral plan always starts from 50 m, and 76.0% when it starts from the measured position and velocity. The largest source of the remaining loss is a constant lateral disturbance: combined with engine lag, attitude lag and measurement bias, it leaves the vehicle tilted by more than 3° at touchdown. Even at 2.5g, 35 of the 151 landings with a failure in the first second touch down faster than 2 m/s. An independent Python solver reproduces the outcome of all 40000 MATLAB landings. Failure-induced torque, rotational dynamics, minimum throttle and measurement noise are not modeled, and the rates do not describe any real vehicle.
