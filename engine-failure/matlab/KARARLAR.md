# Kararlar

Modelde birden çok makul seçenek olan yerlerde yapılan seçimler ve nedenleri.

## Genel

- **İtki kuralı.** Eğim 15 dereceyle sınırlı olduğu için istenen itki vektörü her zaman uygulanamaz. *Vektör kuralı* istenen vektörün boyunu, sınırlanmış açıyla uygular; yatay istek büyükken gemiyi gereksiz yere yukarı iter ve bazı inişler yere varmaz. *Düşey öncelik kuralı* önce açıyı bulur, sonra düşey isteği karşılayacak itkiyi seçer. Ana sonuçlar düşey öncelik kuralıyladır, vektör kuralı aynı girdilerle karşılaştırma için koşuldu. Çıktı dosyalarında `kural` sütunu 2 (düşey öncelik) ve 1 (vektör) değerini alır.
- **Açı komutunda düşey istek eksiyse** 0 alınır ve atan2 ondan sonra hesaplanır. Eksi değer doğrudan verilirse yatay isteğin 0 olduğu durumda atan2 180 derece döndürür.
- **Planın sonu.** Plan 0.5 m/s inişi yer düzeyinin altına da sürdürür; gemi planın üstünde kalmışsa inmeyi bırakmaz. Öbür okuma (plan y = 0'da durur) Aşama 1d'de ayrıca koşuldu ve ayrı tabloda verildi; VARMADI orada görülür. Aşama 3, 4 ve 5 birinci okumayladır.
- **Süre** h_a'ya varıştan ölçülür. Aşama 1 çıktısında 400 m'den süre de vardır (`t_400_s`). 40 s sınırı da h_a'dan başlar.
- **Motor açılmadan önce** itki komutu ve açı komutu 0'dır. Açı komutunun ateşlemeden önce de verilmesi ayrı bir seçenektir; yalnız gecikmeli düzlemsel koşuları etkiler, denenmedi.
- **Sınırdayken duran integral.** "Sınır" itkinin alt ve üst sınırı ile 15 derece açı sınırıdır. Biri bile etkinse iki eksenin integrali birlikte durur; en basit seçenek budur.
- **İntegralin durma geçişi.** Kural ani uygulanınca komut sınırın tam üstünde kalabiliyor, integral sonsuz sık açılıp kapanıyor ve ode45 ilerleyemiyordu. ode45 ve Simulink'te geçiş 1e-4 m/s² (Aşama 1'de 2e-5) genişliğinde sürekli yapıldı. RK4 ani kuralı kullanır; iki çözücünün farkı bu yaklaştırmanın etkisini ölçer.
- **En büyük itki** y > 1 mm iken alınır; G yasasında v^2/(2y) yerde 0/0 olur.

## Aşama 1

- ode45-RK4 sınaması ilk ayarlarla (geçiş 1e-3, adım 2.5 ms) TUTMADI verdi. Sınır (1e-4) değiştirilmedi; geçiş 2e-5'e, adım 1 ms'ye, iki kararsız PI durumunda 0.1 ms'ye indirildi. Yakınsama tablosu rapordadır.
- G yasası w'den bağımsızdır; tabloda her w satırında aynı değer yinelenir.

## Aşama 2

- "Tam durur" ölçütü ikiye bölmede varış hızının 1e-3 m/s'yi aşmamasıdır.
- 2b'de her yükseklik için altı arıza yüksekliği denendi; A sınırın binde 1 altında ve üstünde sınandı.
- 2e'de tau varken gemi tam sıfırla durmadığı için yedek süresi 2 m/s ölçütüyle bulundu, formül aynı ölçüte genişletildi. Yedek motor da kendi tau'suyla açılır.

## Aşama 3

- "Kusursuz motor" formülü olan en büyük x0, tepki süreleri 0.02 s'ye indirilerek sınandı; sınır yüzde 2 alındı, çünkü geri besleme küçük de olsa ek açı ister.
- 3b'ye, gereken en küçük A'yı benzetimle bulmak için A taraması (2g-3g, 0.05g aralık) eklendi.
- Arıza dönme momenti doğurmaz.

## Aşama 4

- Yere varmayan iniş hiçbir ölçütü sağlamış sayılmaz.
- Ateşleme gerçek h_a'dadır; ölçüm sapması yalnız denetleyicinin gördüğü konuma eklenir. Hız kusursuz ölçülür.
- Rastgele sayı sırası: gecikme, tau, tau_th, k, a_r, x0, yatay hız, x sapması, y sapması, arıza anı. Bütün durumlar aynı diziyi kullanır.
- Adım, 5-2.5 ms karşılaştırmasında bir sınır iniş sonuç değiştirdiği için 1.25 ms'ye indirildi. "Sonucu değişen iniş 0 olmalı" sınırı değiştirilmedi.
- Simulink karşılaştırması arızalı PI durumundan, A = 2g ve 2.5g için ilk 10'ar iniştir.

## Animasyon verisi

- `calisan_motor` sağlam motor sayısıdır; ateşlemeden önce itki sütunu 0'dır.
- `u` gerçekleşen toplam itki ivmesidir (m/s², k dahil). `y_plan` yer düzeyinde 0'da tutulur.

## Aşama 5

- Ortak betikler değiştirilmedi. Kopyalar asama5 içindedir: plan5, coz5, toplu5, ornek605, kur_duzlem5, kos_duzlem5. toplu5 iniş başına x_b ve v_b alır.
- Eski plan sınamasında asama4/inisler.csv altı ondalığa yuvarlı olduğundan 5e-07'ye kadar fark beklenir; 1e-6 sınırı değiştirilmedi.
- "Planın gerektirdiği açı" atan(en büyük |x_plan''| / (a_d + g)) alındı; düşey plan sabit itkili olduğundan payda sabittir.
- Simulink'te plan sabitleri ifade bloğunun içinde olduğu için hızlı yeniden başlatma kapatıldı; açıkken ilk inişin planı bütün inişlerde kalıyordu ve karşılaştırma tutmuyordu.
- 5d'de b_x = 0 yapılınca plan da sapmasız konumdan çizilir (x_b = x0). tau ve tau_th tek etken sayıldı.
- 5e'de iki eksen aynı kazancı kullanır. Kararlılık hem tau hem tau_th için denetlendi; w = 2 büyük tau_th'de kararsızdır, sınırı göstermek için yine de koşuldu, seçilmedi.
- 5e'nin erken biten planı ortak sınamalarda yer almadığından 60 inişle ode45'e karşı ayrıca sınandı.
- Tohum 2 girdileri Aşama 4'teki üretim sırasıyla üretildi (girdiler_tohum2.csv).
- Sert inişler için "itki payı" ölçüsünde gecikme + tau eşdeğer gecikme sayıldı; yalnız açıklama içindir.
