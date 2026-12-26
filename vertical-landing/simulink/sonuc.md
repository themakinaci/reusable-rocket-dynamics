# Düşey iniş: Simulink sonuçları

Beklenen değerlerin tümü tuttu. A ve C yerde duruyor; B yere 17.29 m/s ile çarpıyor.

Bu dosyayı `kos_ve_sina.m` üretir: `matlab -batch "kos_ve_sina"`

## Beklenen ve bulunan

Tuttu ölçütü: sapma, beklenen değerin son hanesinin yarısını aşmaz. Son hız ve son yükseklikte sınır 0.005.

| Durum | Büyüklük | Beklenen | Bulunan | Sonuç |
|---|---|---|---|---|
| A | Ateşleme anı (s) | 1.596 | 1.59604 | tuttu |
| A | Ateşleme yüksekliği (m) | 291.74 | 291.74312 | tuttu |
| A | Ateşleme hızı (m/s) | 75.66 | 75.65712 | tuttu |
| A | Duruş anı (s) | 9.308 | 9.30828 | tuttu |
| A | Son hız (m/s) | 0 | 1.7e-06 | tuttu |
| A | Son yükseklik (m) | 0 | -3.3e-19 | tuttu |
| B | Varış anı (s) | 7.746 | 7.74621 | tuttu |
| B | Varış hızı (m/s) | 17.29 | 17.28593 | tuttu |
| B | Son yükseklik (m) | 0 | -9.6e-13 | tuttu |
| C | Planlanan yükseklik h_alfa (m) | 343.23 | 343.22720 | tuttu |
| C | Duruş anı (s) | 10.641 | 10.64131 | tuttu |
| C | Ateşlemede itki (g) | 1.735 | 1.73495 | tuttu |
| C | Son hız (m/s) | 0 | 7.7e-05 | tuttu |
| C | Son yükseklik (m) | 0 | -8.0e-18 | tuttu |

Durum C itkisi, yükseklik 1 mm'nin üstündeyken 1.734953g ile 1.734960g arasında kaldı. Bütün fren boyunca, son an da içinde, aralık 1.302203g ile 1.820539g. Bu sapma son 1 mm'de, yaklaşık 17 ms içinde görülür ve sayısaldır: v^2/(2y) orada 0/0'a gider.

## ode45 ile fark

`coz_ode45.m` modeli kullanmaz; hareketi serbest düşüş, gecikme ve fren evrelerine bölüp çözer. Tablo Simulink eksi ode45 farkıdır. Yol farkı, bütün kayıt anlarındaki en büyük mutlak farktır.

| Durum | Bitiş anı (s) | Bitiş hızı (m/s) | Bitiş yüksekliği (m) | Yol farkı y (m) | Yol farkı v (m/s) | Kapalı çözümle bitiş anı farkı (s) |
|---|---|---|---|---|---|---|
| A | 2.0e-08 | -2.0e-07 | 3.6e-15 | 3.4e-13 | 8.4e-14 | -1.8e-07 |
| B | -6.4e-14 | 8.8e-13 | -3.0e-13 | 1.4e-12 | 3.2e-13 | -4.4e-14 |
| C | -1.3e-06 | 4.2e-06 | -6.8e-18 | 9.2e-07 | 8.1e-06 | -7.2e-06 |

## Tolerans sınaması

RelTol 1e-08 -> 1e-09, AbsTol 1e-10 -> 1e-11. Tablo, sıkı koşu eksi ilk koşu farkıdır.

| Durum | Simulink bitiş anı (s) | Simulink bitiş hızı (m/s) | ode45 bitiş anı (s) | ode45 bitiş hızı (m/s) |
|---|---|---|---|---|
| A | 9.8e-11 | -9.6e-10 | 2.0e-07 | -1.9e-06 |
| B | -8.9e-16 | -3.6e-15 | -2.0e-14 | 1.6e-13 |
| C | 1.3e-06 | -3.9e-06 | 2.7e-08 | -3.1e-10 |

A ve B'de farkın çok küçük olması beklenir: her evrede ivme sabit olduğundan çözüm ikinci derece polinomdur ve ode45 yörüngeyi yuvarlama hatası düzeyinde çözer. A'nın bitiş anı buna rağmen daha duyarlıdır: y = g(t_f-t)^2/2 eğrisi y = 0'a teğettir, yükseklikteki e kadar hata bitiş anını sqrt(2e/g) kadar kaydırır. C'de yere değerken v^2/(2y) 0/0'a gider; bu yüzden bitiş anı toleransa daha duyarlıdır. İlk denemede (RelTol 1e-6, AbsTol 1e-8) C'nin bitiş anı 10.64105 s çıktı ve sıkı toleransla 2.3e-4 s oynadı; beklenen değer o zaman da tutuyordu. Bu duyarlılığı azaltmak için ana tolerans sıkılaştırıldı. Simulink de ode45 çözücüsünü kullanır; bağımsız olan, denklemlerin ve evrelerin kuruluşudur.

## Varsayımlar

- Hava direnci yok, g = 9.81 m/s^2 sabit, hareket yalnızca düşey.
- u bir ivmedir (itki / kütle); yakıt tüketimi ve kütle değişimi hesaba katılmaz.
- İtki anında açılır; motorun yükselme süresi yoktur.
- 0.1 s gecikme, yüksekliğin eşiği geçtiği andan başlar. Bu sürede u = 0.
- Durum C'de v^2/(2y), yerde 0/0 olur. Bölen için y en az 1e-9 m alınır.
- Durum A ve C'de v ile y kuramsal olarak aynı anda sıfırlanır. Hangisinin önce yakalandığını yuvarlama hatası belirler; tablodaki küçük artık bundan gelir.
- Çözücü: değişken adımlı ode45, en büyük adım 1 s. Olaylar Relational Operator bloklarının sıfır geçişi algılamasıyla bulunur.

## Grafikler ve model

![Yükseklik, hız ve itki](grafikler.png)

![Üst düzey](model.png)

![Ateşleme Mantığı](model_atesleme_mantigi.png)

![İtki Yasası](model_itki_yasasi.png)

![Durdurma](model_durdurma.png)

## Her bloğun işi

Açıklamalar modeldeki blokların Description alanından okunur.

### Üst düzey

| Blok | Tür | İşi |
|---|---|---|
| Ateşleme Mantığı | SubSystem | Yükseklik eşiğini ve gecikmeyi izler; ateşleme işaretini (0/1) üretir. |
| Aşağı Yön İşareti | Gain | y' = -v eşitliğindeki eksi işaretini verir. |
| Durdurma | SubSystem | v ya da y sıfırlanınca benzetimi durdurur. |
| Hız | Integrator | v' değerini v'ye integre eder; başlangıç değeri v0. |
| Yerçekimi g | Constant | Yerçekimi ivmesi, 9.81 m/s^2. |
| Yükseklik | Integrator | y' değerini y'ye integre eder; başlangıç değeri y0. |
| v Al 1 | From | İtki yasasına v verir. |
| v Al 2 | From | Durdurmaya v verir. |
| v Gönder | Goto | v işaretini From bloklarına taşır. |
| y Al 1 | From | Ateşleme mantığına y verir. |
| y Al 2 | From | İtki yasasına y verir. |
| y Al 3 | From | Durdurmaya y verir. |
| y Gönder | Goto | y işaretini From bloklarına taşır. |
| İtki Yasası | SubSystem | Seçilen kipe göre itki ivmesi u değerini hesaplar. |
| İvme Toplamı | Sum | v' = g - u işlemini yapar. |
| y Çıkışı | Outport | Yükseklik kaydı (m). |
| v Çıkışı | Outport | Hız kaydı (m/s). |
| u Çıkışı | Outport | İtki ivmesi kaydı (m/s^2). |
| Ateş Çıkışı | Outport | Ateşleme işareti kaydı (0/1). |

### Ateşleme Mantığı

| Blok | Tür | İşi |
|---|---|---|
| y | Inport | Yükseklik girişi. |
| Ateşleme Kararı | Logic | Eşik geçildi VE süre doldu ise ateşler. |
| Ateşleme Yüksekliği | Constant | Ateşleme eşiği h_b ya da h_alfa (m). |
| Eşik Altında mı | RelationalOperator | y <= h_ates koşulunu sınar; geçiş anı olay algılamayla bulunur. |
| Gecikme Sayacı | Integrator | Eşik geçildikten sonra geçen süreyi ölçer (s). |
| Gecikme Süresi | Constant | Ateşleme gecikmesi (s). |
| Sayıya Çevir | DataTypeConversion | Mantıksal işareti sayaç için 0/1 sayısına çevirir. |
| Süre Doldu mu | RelationalOperator | Sayaç >= gecikme koşulunu sınar; geçiş anı olay algılamayla bulunur. |
| Ateş | Outport | Ateşleme işareti çıkışı. |

### İtki Yasası

| Blok | Tür | İşi |
|---|---|---|
| Ateş | Inport | Ateşleme işareti girişi. |
| v | Inport | Hız girişi. |
| y | Inport | Yükseklik girişi. |
| Ağırlık Karşılığı | Constant | Yerçekimini dengeleyen g terimi. |
| En Büyük İtki | Constant | Tam itki ivmesi A = 2g. |
| Gereken Yavaşlama | Product | v^2/(2y): kalan yolda durmak için gereken net yavaşlama. |
| Geri Besleme İtkisi | Sum | v^2/(2y) + g toplamını verir. |
| Hız Karesi | Math | v^2 hesaplar. |
| Kip Seçici | Switch | Kip 2 ise geri besleme itkisini, değilse tam itkiyi geçirir. |
| Kontrol Kipi | Constant | 1: tam itki (Durum A, B); 2: geri besleme (Durum C). |
| Sıfıra Bölme Koruması | MinMax | max(y, y_alt) alır; yalnızca yere değme anında etkilidir. |
| Yükseklik Alt Sınırı | Constant | Sıfıra bölmeyi önleyen alt sınır, 1e-9 m. |
| İki Kat | Gain | 2y hesaplar. |
| İtki Anahtarı | Switch | Ateşleme varsa seçilen itkiyi, yoksa sıfırı geçirir. |
| İtki Sınırı | MinMax | min(v^2/(2y) + g, A): itkiyi A ile sınırlar. |
| İtki Yok | Constant | Serbest düşüşte u = 0. |
| u | Outport | İtki ivmesi çıkışı. |

### Durdurma

| Blok | Tür | İşi |
|---|---|---|
| v | Inport | Hız girişi. |
| y | Inport | Yükseklik girişi. |
| Benzetimi Durdur | Stop | Girişi 1 olunca benzetimi bitirir. |
| Biri Yeter | Logic | İki koşuldan biri sağlanınca 1 verir. |
| Hız Sıfırlandı mı | RelationalOperator | v <= 0 anını olay algılamayla bulur. |
| Sıfır | Constant | Karşılaştırma değeri 0. |
| Yere Değdi mi | RelationalOperator | y <= 0 anını olay algılamayla bulur. |
