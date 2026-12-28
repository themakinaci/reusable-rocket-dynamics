# Aşama 5: planın ölçülen başlangıç durumuna göre çizilmesi

## Özet

1. Yatay plan artık ölçülen konum ve hızdan çizilir; hiçbir girdide plan 15 dereceden çok açı istemez (en çok 13.3).
2. Dört ölçüt birlikte, PI, 2.5g: arızasız %47.9'den %77.9'a, arızalı %46.9'dan %76.0'a çıkar.
3. 2g'de arızasız %48.6'dan %78.3'e, yedekli %38.2'den %60.9'a çıkar; yedeksiz arızada %4.0'te kalır, çünkü itki yetmez.
4. Arızasız 2.5g'de kaybın yüzde 58 kadarı giderilir. Başarı artık x0 hatasına bağlı değildir; kalan kayıp hemen hep açı ölçütündendir.
5. Kalan kaybın en büyük kaynağı yatay bozucu ivme a_r'dir: kapatılınca oran %96.0 olur. Bütün etkenler kapatılınca %100.0.
6. 2.5g'de arızanın bedeli 1.95 yüzde puandır. Sert inen 43 inişte motor ya ilk 1 saniyede ya da inişin son anlarında durmuştur.
7. w = 0.75 yeni girdilerde arızalı oranı %76.6'dan %80.1'e çıkarır, ama sert iniş artar; yatay planı erken bitirmek w = 0.75 ve üstünde yarar sağlamadı.
8. Eski plan yeni kodda Aşama 4'ü iniş iniş aynen verdi; 84 sınamadan 0 tanesi tutmadı.

**Dağılımlar örnektir, araç verisi değildir; oranlar gerçek bir aracın başarı olasılığı sayılmaz.**

## Model ve yeni plan

Hareket denklemleri, düşey plan, denetleyici ve düşey öncelik kuralı Aşama 3-4'teki gibidir. alfa = 1.5, $t_p=$ 12.4769 s, $a_d+g=$ 14.7210 m/s². Ölçütler: düşey hız en çok 2 m/s, |x| en çok 5 m, |yatay hız| en çok 1 m/s, |açı| en çok 3 derece. Değişen tek şey yatay plandır: eski plan her inişte 50 m'den ve durgun başlar, yeni plan ölçülen $x_b=x_0+b_x$ konumundan ve $v_b=v_{x0}$ hızından.

## 5a. Yatay planın türetilmesi

**Soru.** Ölçülen konum ve hızdan başlayıp $t_p$ anında x = 0'da duran plan nedir, en çok ne kadar eğilme ister?

### Polinom

$s=t/t_p$, $V=v_bt_p$ ve $x=c_0+c_1s+c_2s^2+c_3s^3+c_4s^4+c_5s^5$ alınır.

1. $x(0)=x_b$, $\dot x(0)=v_b$, $\ddot x(0)=0$ koşullarından $c_0=x_b$, $c_1=V$, $c_2=0$.
2. s = 1'deki üç koşul:

```math
c_3+c_4+c_5=-x_b-V,\qquad 3c_3+4c_4+5c_5=-V,\qquad 6c_3+12c_4+20c_5=0
```

3. İkinciden birincinin 3 katı çıkarılır: $c_4+2c_5=3x_b+2V$. Üçüncüden birincinin 6 katı çıkarılır: $6c_4+14c_5=6x_b+6V$. Buradan $2c_5=-12x_b-6V$.

```math
c_3=-10x_b-6V,\qquad c_4=15x_b+8V,\qquad c_5=-6x_b-3V
```

Yani plan, eski biçim ile başlangıç hızının katkısının toplamıdır:

```math
x_{plan}=x_b(1-10s^3+15s^4-6s^5)+v_bt_p(s-6s^3+8s^4-3s^5)
```

$x_b=50$, $v_b=0$ verilince eski plan aynen geri gelir.

### En büyük yatay ivme

```math
t_p^2\,\ddot x_{plan}=6c_3s+12c_4s^2+20c_5s^3
```

Uçlarda sıfırdır. Türevinin kökleri $c_3+4c_4s+10c_5s^2=0$ denklemindendir:

```math
s_{1,2}=\frac{-2c_4\pm\sqrt{4c_4^2-10c_3c_5}}{10c_5}=\frac{30x_b+16V\mp\sqrt{300x_b^2+300x_bV+76V^2}}{60x_b+30V}
```

Kökün içi: $4(15x_b+8V)^2-10(10x_b+6V)(6x_b+3V)=300x_b^2+300x_bV+76V^2$. Ayırtacı $300^2-4\cdot300\cdot76=-1200\lt 0$ olduğundan bu ifade her zaman artıdır; iki kök hep gerçektir. $c_5=0$ (yani $V=-2x_b$) ise tek kök $s=-c_3/(4c_4)$ kalır. En büyük ivme:

```math
|\ddot x|_{enb}=\max_{s_i\in[0,1]}\frac{|6c_3s_i+12c_4s_i^2+20c_5s_i^3|}{t_p^2}
```

**v_b = 0 özel durumu.** $V=0$ iken $s_{1,2}=(30\mp10\sqrt3)/60=(3\mp\sqrt3)/6$ ve parantez $|x_b| |{-60}s+180s^2-120s^3|=(10/\sqrt3)|x_b|$ olur. Bu, Aşama 3a'daki $(10/\sqrt3) x_b/t_p^2$ sonucudur.

### Gereken açının dağılımı

$\theta=\arctan\bigl(|\ddot x|_{enb}/(a_d+g)\bigr)$, Aşama 4'ün 2000 girdisi:

| Dilim (0: en küçük, 1: en büyük) | Gereken açı (derece) |
|---|---|
| 0.00 | 2.238 |
| 0.05 | 4.783 |
| 0.25 | 6.377 |
| 0.50 | 7.526 |
| 0.75 | 8.613 |
| 0.95 | 10.271 |
| 0.99 | 11.509 |
| 1.00 | 13.286 |

15 dereceyi aşan iniş: **0**. Plan bakımından açı sınırı hiçbir inişte engel değildir; pay yönelim gecikmesine ve hataların düzeltilmesine kalır.

![Plan ve gereken açı](plan_5a.png)

### Sınama

| Sınama | Beklenen | Bulunan | Sınır | Sonuç |
|---|---|---|---|---|
| koşul x(0) = x_b (m), 7 örnekte en büyük hata | 0 | 0 | 1e-10 | tuttu |
| koşul x'(0) = v_b (m/s), 7 örnekte en büyük hata | 0 | 0 | 1e-10 | tuttu |
| koşul x''(0) = 0 (m/s^2), 7 örnekte en büyük hata | 0 | 0 | 1e-10 | tuttu |
| koşul x(t_p) = 0 (m), 7 örnekte en büyük hata | 0 | 1.13687e-13 | 1e-10 | tuttu |
| koşul x'(t_p) = 0 (m/s), 7 örnekte en büyük hata | 0 | 4.55591e-15 | 1e-10 | tuttu |
| koşul x''(t_p) = 0 (m/s^2), 7 örnekte en büyük hata | 0 | 0 | 1e-10 | tuttu |
| hız ile konumun sayısal türevi, en büyük fark (m/s) | 0 | 4.57257e-07 | 1e-05 | tuttu |
| ivme ile hızın sayısal türevi, en büyük fark (m/s^2) | 0 | 2.58219e-07 | 1e-05 | tuttu |
| en büyük ivme, formül ile 2 milyon noktalı ağ (m/s^2) | 0 | 3.15925e-12 | 1e-09 | tuttu |
| v_b = 0, x_b = 50: (10/sqrt(3)) x_b/t_p^2 (m/s^2) | 1.85438 | 1.85438 | 1e-12 | tuttu |

Örneklere $c_5=0$ durumu da katıldı.

**Sınırlar.** Açı, planın yatay ivmesi ile düşey planın sabit itkisinden hesaplanır; geri beslemenin ve gecikmenin istediği ek açı içinde değildir.

## 5b. Tek inişler

**Soru.** Bozucu yokken plan her başlangıçtan izlenebiliyor mu? (A = 2.5g, N = 3, PI, w = 1.5, Ki = 0.2, tau = 0.1 s, tau_th = 0.5 s, arızasız.)

| x0 (m) | vx0 (m/s) | Planın istediği açı (derece) | Varış hızı (m/s) | x (m) | Yatay hız (m/s) | Açı (derece) | Açı komutu sınırda (s) |
|---|---|---|---|---|---|---|---|
| 25 | -2 | 2.46 | 0.6359 | 0.0388 | -0.0907 | -0.184 | 0.00 |
| 25 | 0 | 3.60 | 0.6360 | 0.0689 | -0.1486 | -0.357 | 0.00 |
| 25 | 2 | 6.02 | 0.6361 | 0.0990 | -0.2065 | -0.531 | 0.00 |
| 50 | -2 | 6.03 | 0.6359 | 0.1075 | -0.2392 | -0.540 | 0.00 |
| 50 | 0 | 7.18 | 0.6360 | 0.1375 | -0.2969 | -0.714 | 0.00 |
| 50 | 2 | 9.56 | 0.6362 | 0.1674 | -0.3545 | -0.887 | 0.00 |
| 75 | -2 | 9.57 | 0.6360 | 0.1758 | -0.3872 | -0.895 | 0.00 |
| 75 | 0 | 10.70 | 0.6362 | 0.2055 | -0.4446 | -1.068 | 0.00 |
| 75 | 2 | 13.03 | 0.6361 | 0.2509 | -0.4817 | -1.415 | 2.06 |
| 100 | -2 | 13.03 | 0.6355 | 0.2597 | -0.5327 | -1.360 | 1.10 |
| 100 | 0 | 14.14 | 0.6464 | 0.2756 | -0.7502 | -1.055 | 5.33 |
| 100 | 2 | 16.40 | 0.6275 | -8.3527 | 4.1997 | 15.000 | 12.33 |

![Tek inişler](tek_inis_5b.png)

x0 = 25, 50 ve 75 m'de ve 100 m'nin 0 ve -2 m/s hızlı başlangıçlarında dört ölçüt de sağlanır. x0 = 100 m, vx0 = 2 m/s'de plan 15 dereceden çok açı ister; komut inişin büyük bölümünde sınırda kalır ve gemi hedefi kaçırır. Bu nokta 5a'daki formülün öngördüğü yerdedir. Planın istediği açı 12 dereceyi geçince komut, yönelim gecikmesini kapatmak için sınıra değmeye başlar.

ode45 ile RK4 (1.25 ms) arasında en büyük fark: düşey hız 1.3e-06 m/s, yatay hız 5.3e-05 m/s, x 6.3e-04 m, açı 6.6e-05 derece. Fark, komutun sınıra değdiği inişlerde büyür; integral orada ani açılıp kapanır.

**Sınırlar.** Gecikme, itki hatası, bozucu ve ölçüm sapması yoktur.

## 5c. 2000 rastgele iniş

**Soru.** Aynı girdilerle yeni plan ne kazandırır?

Girdiler `asama4/girdiler.csv` dosyasından okundu, yeniden üretilmedi. Adım 1.25 ms.

### Yeni kodun eski planla sınanması

$x_b=50$, $v_b=0$ verildi ve sonuçlar `asama4/inisler.csv` ile iniş iniş karşılaştırıldı:

| Durum | Düşey hız farkı (m/s) | x farkı (m) | Yatay hız farkı (m/s) | Açı farkı (derece) | Farklı karar |
|---|---|---|---|---|---|
| 2.0g, arızasız, P | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.0g, arızasız, PI | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.0g, arızalı, P | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.0g, arızalı, PI | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.5g, arızasız, P | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.5g, arızasız, PI | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.5g, arızalı, P | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.5g, arızalı, PI | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.0g, arızalı, P, yedekli | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |
| 2.0g, arızalı, PI, yedekli | 5.0e-07 | 5.0e-07 | 5.0e-07 | 5.0e-07 | 0 |

5e-07 düzeyindeki fark, eski dosyanın altı ondalığa yuvarlanmasındandır.

### Yeni planın sonucu

Yüzde ve %95 Wilson aralığı:

| Durum | Varmayan | Hepsi | Düşey hız | x | Yatay hız | Açı |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 0 | 78.3 [76.4, 80.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 99.8 [99.5, 99.9] | 78.4 [76.5, 80.1] |
| 2.0g, arızasız, PI | 0 | 78.3 [76.4, 80.1] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 99.7 [99.3, 99.9] | 78.5 [76.6, 80.2] |
| 2.0g, arızalı, P | 0 | 3.6 [2.9, 4.5] | 4.5 [3.7, 5.5] | 80.2 [78.4, 81.9] | 24.2 [22.3, 26.1] | 22.6 [20.8, 24.5] |
| 2.0g, arızalı, PI | 0 | 4.0 [3.2, 5.0] | 4.8 [3.9, 5.8] | 80.3 [78.4, 81.9] | 24.5 [22.7, 26.4] | 23.0 [21.2, 24.9] |
| 2.5g, arızasız, P | 0 | 78.3 [76.4, 80.0] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 99.9 [99.6, 100.0] | 78.3 [76.4, 80.0] |
| 2.5g, arızasız, PI | 0 | 77.9 [76.0, 79.7] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 99.8 [99.5, 99.9] | 78.0 [76.1, 79.7] |
| 2.5g, arızalı, P | 0 | 75.6 [73.6, 77.4] | 97.3 [96.5, 97.9] | 99.4 [99.0, 99.7] | 98.1 [97.3, 98.6] | 76.5 [74.6, 78.3] |
| 2.5g, arızalı, PI | 0 | 76.0 [74.0, 77.8] | 97.9 [97.1, 98.4] | 99.4 [99.0, 99.7] | 98.0 [97.3, 98.5] | 76.7 [74.7, 78.5] |
| 2.0g, arızalı, P, yedekli | 0 | 60.9 [58.7, 63.0] | 81.0 [79.2, 82.6] | 100.0 [99.7, 100.0] | 98.8 [98.2, 99.2] | 68.5 [66.4, 70.4] |
| 2.0g, arızalı, PI, yedekli | 0 | 60.9 [58.7, 63.0] | 81.5 [79.7, 83.1] | 99.9 [99.6, 100.0] | 98.6 [97.9, 99.0] | 68.7 [66.6, 70.7] |

Eski plan / **yeni plan**:

| Durum | Varmayan | Hepsi (%) | Düşey hız (%) | x (%) | Yatay hız (%) | Açı (%) |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 0 / **0** | 48.4 / **78.3** | 100.0 / **100.0** | 81.3 / **100.0** | 75.8 / **99.8** | 49.6 / **78.4** |
| 2.0g, arızasız, PI | 0 / **0** | 48.6 / **78.3** | 100.0 / **100.0** | 81.2 / **100.0** | 75.4 / **99.7** | 49.9 / **78.5** |
| 2.0g, arızalı, P | 0 / **0** | 2.5 / **3.6** | 4.4 / **4.5** | 63.9 / **80.2** | 19.5 / **24.2** | 21.1 / **22.6** |
| 2.0g, arızalı, PI | 0 / **0** | 2.5 / **4.0** | 4.6 / **4.8** | 64.1 / **80.3** | 19.6 / **24.5** | 21.2 / **23.0** |
| 2.5g, arızasız, P | 0 / **0** | 48.3 / **78.3** | 100.0 / **100.0** | 79.2 / **100.0** | 74.9 / **99.9** | 49.2 / **78.3** |
| 2.5g, arızasız, PI | 0 / **0** | 47.9 / **77.9** | 100.0 / **100.0** | 79.1 / **100.0** | 74.4 / **99.8** | 49.1 / **78.0** |
| 2.5g, arızalı, P | 0 / **0** | 46.9 / **75.6** | 96.1 / **97.3** | 78.4 / **99.4** | 73.6 / **98.1** | 48.6 / **76.5** |
| 2.5g, arızalı, PI | 0 / **0** | 46.9 / **76.0** | 96.4 / **97.9** | 78.4 / **99.4** | 73.2 / **98.0** | 48.6 / **76.7** |
| 2.0g, arızalı, P, yedekli | 0 / **0** | 38.6 / **60.9** | 80.0 / **81.0** | 80.7 / **100.0** | 74.6 / **98.8** | 44.7 / **68.5** |
| 2.0g, arızalı, PI, yedekli | 0 / **0** | 38.2 / **60.9** | 80.3 / **81.5** | 80.6 / **99.9** | 74.1 / **98.6** | 44.5 / **68.7** |

![Başarı oranları](basari_orani_5c.png)

Aynı girdiler üzerinde eşli fark, dört ölçüt birlikte (önce: eski plan, sonra: yeni plan):

| Karşılaştırma | Önce (%) | Sonra (%) | Fark (yüzde puan) | %95 yarı aralık | Kazanılan | Kaybedilen |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 48.35 | 78.25 | +29.90 | 2.27 | 656 | 58 |
| 2.0g, arızasız, PI | 48.60 | 78.30 | +29.70 | 2.30 | 661 | 67 |
| 2.0g, arızalı, P | 2.45 | 3.60 | +1.15 | 0.54 | 27 | 4 |
| 2.0g, arızalı, PI | 2.50 | 4.00 | +1.50 | 0.58 | 33 | 3 |
| 2.5g, arızasız, P | 48.30 | 78.25 | +29.95 | 2.27 | 657 | 58 |
| 2.5g, arızasız, PI | 47.90 | 77.90 | +30.00 | 2.31 | 667 | 67 |
| 2.5g, arızalı, P | 46.85 | 75.55 | +28.70 | 2.23 | 629 | 55 |
| 2.5g, arızalı, PI | 46.90 | 75.95 | +29.05 | 2.25 | 639 | 58 |
| 2.0g, arızalı, P, yedekli | 38.60 | 60.90 | +22.30 | 2.18 | 521 | 75 |
| 2.0g, arızalı, PI, yedekli | 38.20 | 60.85 | +22.65 | 2.19 | 528 | 75 |

Kazanç her durumda sıfırdan ayrıdır. Az sayıda iniş ise yeni planla kaybedilir; plan değişince yere değme anındaki açı da değişir ve sınıra yakın inişler iki yöne de geçebilir. A = 2g ve arızada kazanç küçüktür, çünkü orada belirleyici olan itki yetersizliğidir; plan bunu değiştirmez.

### Başarısızlık hangi ölçütten geliyor

Yeni plan, iniş sayısı:

| Durum | Başarısız | Düşey hız | x | Yatay hız | Açı | Yalnız düşey | Yalnız x | Yalnız yatay hız | Yalnız açı | Birden çok |
|---|---|---|---|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 435 | 0 | 0 | 4 | 433 | 0 | 0 | 2 | 431 | 2 |
| 2.0g, arızasız, PI | 434 | 0 | 0 | 6 | 431 | 0 | 0 | 3 | 428 | 3 |
| 2.0g, arızalı, P | 1928 | 1910 | 396 | 1517 | 1548 | 149 | 0 | 0 | 18 | 1761 |
| 2.0g, arızalı, PI | 1920 | 1904 | 395 | 1510 | 1540 | 150 | 0 | 0 | 16 | 1754 |
| 2.5g, arızasız, P | 435 | 0 | 1 | 2 | 435 | 0 | 0 | 0 | 433 | 2 |
| 2.5g, arızasız, PI | 442 | 0 | 1 | 4 | 441 | 0 | 0 | 1 | 438 | 3 |
| 2.5g, arızalı, P | 489 | 54 | 12 | 39 | 470 | 11 | 0 | 2 | 429 | 47 |
| 2.5g, arızalı, PI | 481 | 43 | 12 | 40 | 467 | 4 | 0 | 4 | 431 | 42 |
| 2.0g, arızalı, P, yedekli | 782 | 381 | 1 | 24 | 631 | 143 | 0 | 7 | 380 | 252 |
| 2.0g, arızalı, PI, yedekli | 783 | 370 | 2 | 29 | 626 | 145 | 0 | 11 | 385 | 242 |

Arızasız inişte x ve yatay hız sorunu neredeyse biter; kalan kaybın hemen hepsi yalnız açıdandır.

### Başlangıç x hatasına göre

Dört ölçüt birlikte, yüzde (PI):

| x0 hatası (m) | İniş | 2g arızasız, eski | yeni | 2.5g arızasız, eski | yeni | 2.5g arızalı, eski | yeni |
|---|---|---|---|---|---|---|---|
| 0 - 2 | 338 | 75.4 | 78.4 | 77.2 | 78.7 | 72.2 | 74.9 |
| 2 - 5 | 424 | 67.7 | 78.8 | 63.2 | 78.3 | 63.7 | 78.1 |
| 5 - 10 | 559 | 44.0 | 77.3 | 41.0 | 76.2 | 41.0 | 75.0 |
| 10 - 15 | 390 | 29.2 | 78.2 | 29.7 | 77.7 | 29.0 | 76.2 |
| 15 ve üstü | 289 | 24.2 | 79.6 | 29.1 | 79.9 | 28.4 | 75.8 |

![x0 hatasına göre başarı](x0_hatasi_5c.png)

Eski planda başarı x0 hatasıyla düşer; yeni planda bu bağımlılık kalmaz.

![Yörüngeler](yorunge_5c.png)

### Ölçüm sapması

Denetleyici x yerine $x+b_x$ görür ve bunu sıfıra götürür; gemi $x\approx-b_x$'e iner. A = 2.5g, arızasız, PI: x'in $b_x$'e göre eğimi -0.990 (ilinti -0.929). Yatay hız ve açı ölçütünü sağlayan inişlerde -0.995 (ilinti -0.987). x'in standart sapması 0.53 m, sapmanınki 0.50 m'dir. 5 m'lik ölçüt yanında bu küçüktür. Düzeltilmeye çalışılmadı.

### Arızanın bedeli (A = 2.5g)

Aynı girdilerde arızasız (önce) ve arızalı (sonra):

| Karşılaştırma | Önce (%) | Sonra (%) | Fark (yüzde puan) | %95 yarı aralık | Kazanılan | Kaybedilen |
|---|---|---|---|---|---|---|
| yeni plan, 2.5g, P: arızalı - arızasız | 78.25 | 75.55 | -2.70 | 0.96 | 22 | 76 |
| eski plan, 2.5g, P: arızalı - arızasız | 48.30 | 46.85 | -1.45 | 0.90 | 28 | 57 |
| yeni plan, 2.5g, PI: arızalı - arızasız | 77.90 | 75.95 | -1.95 | 0.94 | 27 | 66 |
| eski plan, 2.5g, PI: arızalı - arızasız | 47.90 | 46.90 | -1.00 | 0.92 | 34 | 54 |

Yeni planda 43 iniş (PI) 2 m/s'den hızlı iner; ortalamaları 12.1, en büyüğü 27.1 m/s. Ortak özellikleri:

| Büyüklük | Sert inenlerde ortalama | En küçük | En büyük | Öbürlerinde ortalama |
|---|---|---|---|---|
| gecikme (s) | 0.374 | 0.040 | 0.493 | 0.252 |
| tau (s) | 0.216 | 0.068 | 0.297 | 0.172 |
| gecikme + tau (s) | 0.590 | 0.232 | 0.774 | 0.424 |
| k | 0.984 | 0.932 | 1.014 | 1.000 |
| arıza anı (s) | 2.362 | 0.014 | 11.608 | 6.423 |
| x0 hatası (m) | 8.597 | 0.107 | 25.897 | 8.102 |
| tau_th (s) | 0.497 | 0.319 | 0.698 | 0.502 |
| b_y (m) | 0.060 | -0.458 | 0.460 | -0.001 |
| itki payı (g) | -0.024 | -0.112 | 0.103 | 0.051 |

**Neden.** Tepki süresi eşdeğer bir gecikme sayılırsa motor $d=$ gecikme + tau kadar geç devreye girer. O anda $v=v_a+gd$, $y=h_a-v_ad-gd^2/2$ ve durmak için gereken itki $v^2/(2y)+g$'dir. Arızadan sonraki sınır $k\cdot2.5g\cdot2/3$. İtki payı:

```math
\text{pay}=\tfrac{5}{3}k-\Bigl(\frac{v^2}{2gy}+1\Bigr)
```

Sert inenlerin 35/43'ünde pay eksidir, ama pay eksi olan 432 inişin çoğu yumuşak iner. Ayıran şey arıza anıdır:

| Arıza anı (s) | İniş | Sert inen | Payı eksi olan | Payı eksi ve sert |
|---|---|---|---|---|
| 0 - 1 | 151 | 35 | 35 | 30 |
| 1 - 2 | 167 | 0 | 39 | 0 |
| 2 - 4 | 316 | 0 | 77 | 0 |
| 4 - 6 | 292 | 0 | 59 | 0 |
| 6 - 10 | 664 | 0 | 138 | 0 |
| 10 ve sonrası | 410 | 8 | 84 | 5 |

- **Erken arıza (ilk 1 s).** Motorlar geç açılmış, açık henüz üç motorla kapatılmamıştır. İki motorun gücü yetmez; ortalama varış hızı 14.3 m/s'dir.
- **1 s ile 10 s arası.** Hiç sert iniş yoktur; üç motorun ilk saniyede yaptığı düzeltme yetmiştir.
- **Son anda arıza.** 8 inişte motor, 10.1 s'den sonra durur; itki açığını kapatacak süre kalmaz. Bu inişlerde hız en çok 2.9 m/s'dir.

Pay hesabı kaba bir açıklamadır, kesin bir ayraç değildir.

### Sınama

Adım iki katına çıkarılınca (2.5 ms), yeni plan:

| Durum | Düşey hız farkı (m/s) | x farkı (m) | Yatay hız farkı (m/s) | Açı farkı (derece) | Sonucu değişen iniş | Herhangi bir ölçütü değişen |
|---|---|---|---|---|---|---|
| 2.0g, arızasız, P | 4.1e-07 | 3.0e-06 | 1.1e-05 | 4.3e-05 | 0 | 0 |
| 2.0g, arızasız, PI | 2.0e-03 | 4.4e-04 | 1.0e-03 | 2.1e-02 | 0 | 0 |
| 2.0g, arızalı, P | 2.0e-05 | 1.4e-05 | 6.2e-06 | 6.8e-06 | 0 | 0 |
| 2.0g, arızalı, PI | 6.9e-04 | 4.2e-04 | 2.1e-04 | 2.5e-03 | 0 | 0 |
| 2.5g, arızasız, P | 2.6e-07 | 2.6e-05 | 1.5e-05 | 3.8e-05 | 0 | 0 |
| 2.5g, arızasız, PI | 6.0e-03 | 4.1e-04 | 9.1e-04 | 1.7e-02 | 0 | 0 |
| 2.5g, arızalı, P | 4.6e-05 | 8.1e-06 | 2.6e-05 | 3.5e-05 | 0 | 0 |
| 2.5g, arızalı, PI | 2.4e-03 | 8.9e-04 | 4.1e-04 | 3.9e-03 | 0 | 0 |
| 2.0g, arızalı, P, yedekli | 2.2e-05 | 1.1e-05 | 7.9e-06 | 1.4e-04 | 0 | 0 |
| 2.0g, arızalı, PI, yedekli | 1.1e-02 | 3.0e-03 | 2.2e-03 | 6.2e-02 | 0 | 0 |

Simulink (plan bloğu yeni polinomla), 20 iniş: en büyük fark düşey hızda 2.1e-04 m/s, x'te 1.7e-04 m, yatay hızda 9.2e-05 m/s, açıda 4.1e-04 derece.

![Model](../asama3/model.png)

![Plan bloğu](model_plan.png)

**Sınırlar.** Hız kusursuz ölçülür, ölçüm gürültüsü yoktur, plan yalnız bir kez çizilir. Gerçek ölçüm hatası başlangıç hızına da girerse kazanç azalabilir.

## 5d. Kalan kayıp nereden geliyor

**Soru.** Yeni planda A = 2.5g, arızasız, PI için kalan kaybı hangi etken doğuruyor?

| Kapatılan etken | Hepsi (%) | Düşey hız | x | Yatay hız | Açı | Fark (yüzde puan) | %95 yarı aralık | Kazanılan | Kaybedilen |
|---|---|---|---|---|---|---|---|---|---|
| Bütün etkenler açık | 77.9 [76.0, 79.7] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 99.8 [99.5, 99.9] | 78.0 [76.1, 79.7] | +0.00 | 0.00 | 0 | 0 |
| a_r = 0 | 96.0 [95.0, 96.8] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 99.9 [99.6, 99.9] | 96.1 [95.2, 96.9] | +18.10 | 1.84 | 389 | 27 |
| gecikme = 0 | 77.0 [75.1, 78.7] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 77.0 [75.1, 78.7] | -0.95 | 0.94 | 37 | 56 |
| k = 1 | 78.1 [76.2, 79.8] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 99.8 [99.5, 99.9] | 78.2 [76.3, 79.9] | +0.15 | 0.64 | 23 | 20 |
| b_x = b_y = 0 | 82.2 [80.4, 83.8] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 99.7 [99.3, 99.9] | 82.3 [80.6, 83.9] | +4.25 | 1.43 | 151 | 66 |
| tau = 0.05, tau_th = 0.3 | 85.6 [83.9, 87.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 85.6 [83.9, 87.0] | +7.65 | 1.54 | 205 | 52 |
| Hepsi birlikte kapalı | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | +22.10 | 1.82 | 442 | 0 |

![Etkenler](etkenler_5d.png)

En çok kazandıran etken **a_r = 0** (+18.10 yüzde puan), ardından tepki sürelerinin kısalması (+7.65) ve ölçüm sapmasının kalkması (+4.25) gelir. İtki hatasının kapatılmasının etkisi %95 aralığında sıfırdan ayrılmaz. Gecikmenin kapatılması oranı artırmaz, 0.95 puan düşürür; aralık sıfırı ancak kıl payı dışarıda bırakır, bu yüzden kesin bir etki sayılmamalıdır.

Tek tek etkilerin toplamı 29.2, birlikte etki 22.1 yüzde puandır; **eşit değildir**. Hepsi kapalıyken başarı 100.0'dir, daha fazla kazanacak yer yoktur; aynı iniş birden çok etkenin kapatılmasıyla kurtulabildiği için tekler toplanınca aynı iniş birden çok kez sayılır.

### Denge açısı ile gerçek açı

Yatay bozucuyu dengelemek için $\tan\theta=-a_r/g$ gerekir; |a_r| > 0.5141 m/s² ise 3 derece aşılır.

| | İniş |
|---|---|
| Denge açısı 3 dereceyi aşan (beklenen) | 165 |
| Açı ölçütünü gerçekte kaçıran | 441 |
| İkisi birden | 139 |
| Beklenen ama kaçırmayan | 26 |
| Beklenmeyen ama kaçıran | 302 |

Denge açısı kaybın yalnız bir bölümünü açıklar: kaçıran 441 inişin 139 tanesi bu yüzden beklenir. Öbür 302 inişte denge açısı 3 derecenin altındadır, ama gemi yere değdiğinde açı dengesine oturmamıştır: varış açısı ile denge açısının farkının standart sapması 1.56 derece, ilintisi 0.80'dir. Bu inişlerde de |a_r| öbürlerinden büyüktür (ortalama 0.32, ölçütü sağlayan ve denge açısı küçük olanlarda 0.18 m/s²) ve a_r = 0 yapılınca açıyı kaçıran iniş 441'den 78'e iner. Yani a_r hem dengeyi kaydırır hem de gecikme ve sapmanın doğurduğu salınımla birleşip sınırı aştırır.

**Sınırlar.** Etkenler yalnız bir çalışma noktasında ve tek tek kapatıldı; ikili etkileşimler ayrılmadı.

## 5e. Kazanç ve bitiş süresi

**Soru.** Daha yavaş ya da hızlı bir denetleyici veya yatay planın erken bitmesi kalan kaybı azaltır mı? (A = 2.5g, PI, yeni plan, dt = 2.5 ms.)

### Kararlılık

Aşama 1b'deki karakteristik denklem $\tau s^4+s^3+kK_ds^2+kK_ps+kK_i=0$ ve Routh koşulu $K_i\lt kK_p(K_d-\tau K_p)$'dir. $K_p=w^2$, $K_d=\sqrt2w$, $K_i=0.2(w/1.5)^3$. Yatay eksende $\tau$ yerine $\tau_\theta$ konur (küçük açı yaklaşımı). En elverişsiz değerlerle:

| w (1/s) | Ki | Ki sınırı, tau en büyük | En büyük kök (gerçek kısım) | Ki sınırı, tau_th en büyük | En büyük kök (gerçek kısım) |
|---|---|---|---|---|---|
| 0.50 | 0.0074 | 0.1466 | -0.0325 | 0.1331 | -0.0325 |
| 0.75 | 0.0250 | 0.4653 | -0.0487 | 0.3753 | -0.0487 |
| 1.00 | 0.0593 | 1.0333 | -0.0649 | 0.7149 | -0.0650 |
| 1.50 | 0.2000 | 3.0181 | -0.0974 | 1.2325 | -0.0975 |
| 2.00 | 0.4741 | 6.0413 | -0.1299 | 0.1242 | +0.0158 |

**w = 2'de yatay eksen, tau_th büyükken kararsızdır**: 2000 girdinin 107 tanesi koşulu sağlamaz (yatay eksende k = 1 alınarak ve motorun tau'su yok sayılarak; gerçek k ile 106). Öbür w değerlerinde bütün girdilerde pay vardır.

### Tarama (tohum 1)

$t_x=t_p-\Delta$. Varmayan iniş sayısı bütün birleşimlerde en çok 0.

| w (1/s) | Delta (s) | Arıza | Hepsi (%) | Düşey hız | x | Yatay hız | Açı |
|---|---|---|---|---|---|---|---|
| 0.50 | 0 | arızalı | 72.5 [70.5, 74.4] | 88.1 [86.6, 89.4] | 98.8 [98.2, 99.2] | 94.2 [93.1, 95.1] | 77.7 [75.8, 79.4] |
| 0.75 | 0 | arızalı | 80.3 [78.5, 82.0] | 96.4 [95.5, 97.1] | 99.2 [98.7, 99.5] | 98.2 [97.5, 98.7] | 81.7 [79.9, 83.3] |
| 1.00 | 0 | arızalı | 78.9 [77.1, 80.6] | 97.8 [97.1, 98.4] | 99.4 [98.9, 99.6] | 98.2 [97.5, 98.7] | 79.6 [77.7, 81.3] |
| 1.50 | 0 | arızalı | 76.0 [74.0, 77.8] | 97.9 [97.1, 98.4] | 99.4 [99.0, 99.7] | 98.0 [97.3, 98.5] | 76.7 [74.7, 78.5] |
| 2.00 | 0 | arızalı | 64.7 [62.5, 66.7] | 97.7 [96.9, 98.3] | 99.4 [98.9, 99.6] | 96.0 [95.0, 96.7] | 65.9 [63.8, 67.9] |
| 0.50 | 1 | arızalı | 71.5 [69.5, 73.4] | 87.5 [85.9, 88.8] | 99.4 [98.9, 99.6] | 88.3 [86.8, 89.6] | 83.9 [82.2, 85.4] |
| 0.75 | 1 | arızalı | 77.3 [75.4, 79.0] | 96.1 [95.1, 96.8] | 99.6 [99.1, 99.8] | 97.6 [96.8, 98.1] | 79.1 [77.2, 80.8] |
| 1.00 | 1 | arızalı | 73.2 [71.2, 75.1] | 97.6 [96.8, 98.2] | 99.6 [99.1, 99.8] | 97.8 [97.0, 98.3] | 73.8 [71.8, 75.6] |
| 1.50 | 1 | arızalı | 65.3 [63.1, 67.3] | 97.9 [97.1, 98.4] | 99.3 [98.8, 99.5] | 97.0 [96.1, 97.6] | 65.8 [63.6, 67.8] |
| 2.00 | 1 | arızalı | 55.8 [53.6, 57.9] | 97.5 [96.7, 98.1] | 98.7 [98.0, 99.1] | 93.5 [92.3, 94.5] | 56.4 [54.2, 58.6] |
| 0.50 | 2 | arızalı | 72.9 [70.9, 74.8] | 86.3 [84.7, 87.7] | 98.9 [98.3, 99.2] | 90.5 [89.1, 91.7] | 81.6 [79.8, 83.2] |
| 0.75 | 2 | arızalı | 72.8 [70.8, 74.7] | 95.5 [94.5, 96.3] | 99.2 [98.7, 99.5] | 96.4 [95.5, 97.1] | 74.2 [72.2, 76.1] |
| 1.00 | 2 | arızalı | 68.9 [66.8, 70.9] | 97.1 [96.3, 97.7] | 98.2 [97.5, 98.7] | 95.4 [94.4, 96.2] | 69.9 [67.8, 71.8] |
| 1.50 | 2 | arızalı | 69.1 [67.0, 71.0] | 97.4 [96.6, 98.0] | 95.4 [94.4, 96.2] | 91.7 [90.4, 92.8] | 70.2 [68.1, 72.1] |
| 2.00 | 2 | arızalı | 53.1 [50.9, 55.2] | 97.0 [96.2, 97.7] | 92.6 [91.4, 93.7] | 83.0 [81.2, 84.5] | 54.7 [52.5, 56.9] |
| 0.50 | 0 | arızasız | 79.4 [77.6, 81.1] | 95.4 [94.3, 96.2] | 100.0 [99.8, 100.0] | 98.3 [97.6, 98.8] | 81.9 [80.1, 83.5] |
| 0.75 | 0 | arızasız | 83.0 [81.3, 84.6] | 99.7 [99.3, 99.9] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 83.2 [81.4, 84.7] |
| 1.00 | 0 | arızasız | 81.3 [79.5, 82.9] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 81.3 [79.5, 82.9] |
| 1.50 | 0 | arızasız | 77.9 [76.0, 79.7] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 99.8 [99.5, 99.9] | 78.0 [76.1, 79.7] |
| 2.00 | 0 | arızasız | 66.7 [64.6, 68.7] | 100.0 [99.8, 100.0] | 99.9 [99.6, 100.0] | 98.0 [97.3, 98.5] | 67.3 [65.2, 69.3] |
| 0.50 | 1 | arızasız | 80.3 [78.4, 81.9] | 95.2 [94.1, 96.0] | 100.0 [99.8, 100.0] | 95.1 [94.1, 96.0] | 86.4 [84.8, 87.8] |
| 0.75 | 1 | arızasız | 80.8 [79.0, 82.4] | 99.7 [99.3, 99.9] | 100.0 [99.8, 100.0] | 99.7 [99.3, 99.8] | 81.3 [79.5, 82.9] |
| 1.00 | 1 | arızasız | 74.8 [72.9, 76.7] | 100.0 [99.8, 100.0] | 99.9 [99.6, 100.0] | 99.7 [99.3, 99.8] | 74.9 [72.9, 76.7] |
| 1.50 | 1 | arızasız | 66.8 [64.7, 68.8] | 100.0 [99.8, 100.0] | 99.8 [99.4, 99.9] | 99.1 [98.6, 99.4] | 67.0 [64.9, 69.0] |
| 2.00 | 1 | arızasız | 56.9 [54.7, 59.0] | 100.0 [99.8, 100.0] | 99.4 [99.0, 99.7] | 95.2 [94.1, 96.0] | 57.9 [55.7, 60.0] |
| 0.50 | 2 | arızasız | 80.8 [79.0, 82.4] | 94.6 [93.5, 95.5] | 99.6 [99.1, 99.8] | 95.7 [94.7, 96.5] | 85.6 [84.0, 87.1] |
| 0.75 | 2 | arızasız | 75.6 [73.6, 77.4] | 99.5 [99.0, 99.7] | 99.9 [99.6, 99.9] | 98.8 [98.2, 99.2] | 76.0 [74.0, 77.8] |
| 1.00 | 2 | arızasız | 70.6 [68.6, 72.6] | 100.0 [99.7, 100.0] | 99.1 [98.5, 99.4] | 97.5 [96.7, 98.1] | 71.0 [69.0, 72.9] |
| 1.50 | 2 | arızasız | 71.9 [69.8, 73.8] | 100.0 [99.8, 100.0] | 96.8 [95.9, 97.4] | 94.1 [92.9, 95.0] | 72.5 [70.5, 74.4] |
| 2.00 | 2 | arızasız | 54.4 [52.2, 56.5] | 100.0 [99.8, 100.0] | 94.5 [93.4, 95.4] | 85.7 [84.0, 87.1] | 55.7 [53.5, 57.8] |

![Tarama haritası](harita_5e.png)

Arızalı durumda en iyisi **w = 0.75, Delta = 0 s** (%80.3). Yatay planı erken bitirmek w = 0.75 ve üstünde yarar sağlamaz.

### İkinci küme (tohum 2)

Seçim ilk kümeye uydurulmuş olabileceğinden sonuç 2000 yeni girdiden verilir:

| w (1/s) | Delta (s) | Arıza | Hepsi (%) | Düşey hız | x | Yatay hız | Açı |
|---|---|---|---|---|---|---|---|
| 1.50 | 0 | arızalı | 76.6 [74.7, 78.4] | 98.2 [97.5, 98.7] | 99.6 [99.2, 99.8] | 98.6 [97.9, 99.0] | 77.7 [75.8, 79.4] |
| 0.75 | 0 | arızalı | 80.1 [78.2, 81.7] | 95.7 [94.7, 96.5] | 99.4 [99.0, 99.7] | 98.7 [98.1, 99.1] | 82.3 [80.5, 83.9] |
| 1.50 | 0 | arızasız | 78.2 [76.3, 80.0] | 100.0 [99.8, 100.0] | 100.0 [99.8, 100.0] | 99.8 [99.4, 99.9] | 78.4 [76.5, 80.1] |
| 0.75 | 0 | arızasız | 83.0 [81.3, 84.6] | 99.4 [98.9, 99.6] | 100.0 [99.8, 100.0] | 100.0 [99.7, 100.0] | 83.4 [81.7, 85.0] |

Eşli fark (önce: w = 1.5; sonra: seçilen):

| Karşılaştırma | Önce (%) | Sonra (%) | Fark (yüzde puan) | %95 yarı aralık | Kazanılan | Kaybedilen |
|---|---|---|---|---|---|---|
| arızalı, dört ölçüt | 76.60 | 80.05 | +3.45 | 1.73 | 192 | 123 |
| arızalı, düşey hız | 98.20 | 95.65 | -2.55 | 0.70 | 1 | 52 |
| arızalı, x | 99.60 | 99.40 | -0.20 | 0.20 | 0 | 4 |
| arızalı, yatay hız | 98.55 | 98.70 | +0.15 | 0.29 | 6 | 3 |
| arızalı, açı | 77.65 | 82.25 | +4.60 | 1.70 | 198 | 106 |
| arızasız, dört ölçüt | 78.20 | 83.00 | +4.80 | 1.55 | 175 | 79 |
| arızasız, düşey hız | 100.00 | 99.35 | -0.65 | 0.35 | 0 | 13 |
| arızasız, x | 100.00 | 100.00 | +0.00 | 0.00 | 0 | 0 |
| arızasız, yatay hız | 99.75 | 99.95 | +0.20 | 0.24 | 5 | 1 |
| arızasız, açı | 78.35 | 83.40 | +5.05 | 1.56 | 179 | 78 |

Kazanç ikinci kümede de sıfırdan ayrıdır: arızalıda 3.45, arızasızda 4.80 yüzde puan. **Bedeli vardır:** açı ölçütü düzelirken arızalı inişte düşey hız ölçütü 2.55 puan kötüleşir, yani sert iniş artar. Sert iniş açı aşımından ağır bir sonuç sayılırsa w = 1.5 yeğlenebilir.

### Sınama

Tohum 2'nin dört koşusu 1.25 ms ile yinelendi; sonucu değişen iniş: 0. Yatay planı erken biten koşular da ode45 ile karşılaştırıldı (60 iniş): en büyük fark düşey hızda 1.0e-03 m/s, x'te 1.2e-04 m, açıda 1.4e-03 derece.

**Sınırlar.** Izgara kabadır (5 w, 3 Delta), Kp, Kd ve Ki ayrı ayrı aranmadı; iki eksen aynı kazancı kullanır. Ölçüm gürültüsü olmadığından büyük w'nin gürültüye duyarlılığı görünmez.

## Tutmayan sınamalar

Son koşuda tutmayan sınama yoktur.

İlk denemelerde iki hata sınamalarla yakalandı ve düzeltildi: en büyük ivmenin kodunda karekök terimi iki kez 2 ile çarpılıyordu (5a), Simulink'te hızlı yeniden başlatma plan bloğundaki $x_b$ ve $v_b$ değişikliklerini yok sayıyordu (5c). Sınırlar değiştirilmedi. Bütün sınamalar `sinama.csv` dosyasındadır (84 sınama).

## Animasyon verisi

`yorunge/asama5_ariza_A2.0g_ilk200.csv` ve `asama5_ariza_A2.5g_ilk200.csv`: yeni plan, arızalı, PI, ilk 200 iniş, saniyede 60 örnek. x_plan inişin kendi planıdır.
