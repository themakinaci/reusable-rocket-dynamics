# Kararlar

Modelin kuruluşunda ve koşularda yapılan seçimler, nedenleriyle.

## Genel

- **Ortak klasörü.** Aşama 1-4 modelleri `ortak/kur_inis.m` ile kurulur. Dört ayrı kurucu yazılsaydı aynı blok zinciri dört kez yinelenirdi.
- **Aşama 0 ayrı kaldı.** Kopyalanan betikler yerinde düzeltildi, yeni kurucuya taşınmadı; önceki modelle karşılaştırma böyle korunur.
- **En büyük adım 0.02 s.** Yalnız fren evresinde değil, Simulink modelinin bütün uçuşunda geçerlidir. Tek ayar yeter, süre bedeli küçüktür. Aşama 0'a da uygulandı (önceki değer 1 s idi).
- **Tolerans.** Aşama 1-4'te RelTol 1e-9, AbsTol 1e-11. İkiye bölme ve taramada 1e-8 ve 1e-10; bulunan sınırlar sıkı toleransla yeniden koşuldu.
- **Bitiş nedeni.** Teğet varışta v ve y birlikte sıfırlanır. y <= 1e-6 m ve v <= 1e-3 m/s ise "y=0 ve v=0" yazılır. Bitişte y < -1e-6 m ise "ATLAMA" yazılır.
- **En büyük itki** y > 1 mm iken alınır. Son 1 mm'de v^2/(2y) 0/0'a gider.
- **Simulink ara dosyaları** geçici klasöre yazılır; proje klasöründe slprj ve .slxc oluşmaz, silme gerekmez.
- **Sınama tutmazsa** koşu kesilmez, "TUTMADI" yazılır. Aşama 0'da assert istendiği için assert kullanıldı.

## Aşama 0

- Eski rapordaki ilk denemeye ait elle yazılmış cümle çıkarıldı; bütün sayılar koşudan gelmelidir.
- Refine 20'den 4'e indirildi. En büyük adım küçüldüğü için ara nokta gereksizdir.
- u_ates farkı için sınır 0.0005g alındı (beklenen değerin son hanesinin yarısı).

## Aşama 1

- **"Bozulma" ölçütü.** Kapalı formülün varış hızı hatasının 0.01 m/s'yi aşması. Aynı sınır sınamada da kullanıldı, bu yüzden tau = 1 s bilerek TUTMADI görünür.
- **1c tablosu** gecikmeli ve gecikmesiz iki takımdır. Animasyon verisi gecikmeli (0.1 s) takımdandır, çünkü 1c'nin asıl tanımı budur.
- **1d yöntemi.** İkiye bölme ode45 koduyla yapıldı. Simulink sınırda ve 1 ms iki yanında koştu; her ikiye bölme adımını Simulink'te yinelemek bilgi eklemezdi.
- Yukarıda duran gemi için 1d'de varış hızı 0 sayıldı. Bu aşamadaki koşularda böyle bir durum görülmedi.

## Aşama 2

- **2d** ateşleme gecikmesi 0.1 s alındı; "Durum C" Aşama 0'da böyle tanımlıdır.
- **Sabit A karşılaştırmasında yakıt**, ivmenin 2g'de tutulduğu ve kütlenin buna göre azaldığı iniş için yazıldı. Kütlenin hiç azalmadığı varsayım yakıt vermez.

## Aşama 3

- Ateşleme gecikmesi 0 alındı; kapalı formül gecikmesiz ateşleme içindir.
- Gemi durunca koşu biter. Motor yeniden ateşlenmediği ve sönmediği için sonrası (yükselme) incelenmedi.

## Aşama 4

- **Ateşleme kararı** ölçülen yükseklik h_alfa'ya ilk indiği örnekte verilir ve mandallanır. h_alfa, bilinen E0'dan hesaplanır. Ölçülen v ve y'den E yeniden hesaplanmadı; en basit doğru seçenek budur.
- **Gecikme** karar örneğinden başlar ve örnekleme anına yuvarlanmaz. Motor, açıldığı anda son tutulan komutu uygular.
- **Kütle** de 20 Hz'de örneklenir. Komut bir bütün olarak tutulur.
- **Motor gecikmesi** T üzerindedir (tau T' + T = T_komut); k çarpanı gerçekleşen itkiye ve yakıt debisine uygulanır.
- **Gürültü** her örnekte bağımsız çekilir. Her iniş için 1200 örnek (60 s) hazırlanır; hiçbir iniş bu süreyi aşmaz.
- **Rastgele sayı sırası:** gecikme, tau, k, sapma, yükseklik gürültüsü, hız gürültüsü. Bütün alfalar aynı diziyi kullanır.
- **Çözüm yöntemi.** Komut parça parça sabit olduğundan itki, kütle ve hız kapalı ifadeyle, yükseklik en çok 1 ms adımlı Simpson ile bulundu. Genel bir çözücüden hem hızlı hem doğrudur; Simulink ile sınandı.
- **Güven aralığı** Wilson yöntemiyledir; oran 0 ya da 1'e yakınken de geçerlidir. Etki farklarında eşli farkın standart hatası kullanıldı.
- **1000-2000 karşılaştırması.** 1000 iniş, 2000 inişin ilk yarısıdır. Sınama sınırı üç standart sapmadır.
- **Etki kapatma.** Gecikme ve tau iki biçimde kapatıldı: sıfırlanarak ve ortalamaya sabitlenerek. İkincisi değişkenliğin payını ayırır. tau = 0 yerine 1e-9 s kullanıldı. Kütle etkisi c çok büyük alınarak kapatıldı.

## Yörünge dosyaları

- Saniyede 60 örnek; son satır tam bitiş anıdır, bu yüzden son aralık 1/60 s'den kısadır.
- Birimler: t s, y m, v m/s (aşağı yönlü), u m/s^2, m t. u gerçekleşen itki ivmesidir.
- Ara değerler y ve v için üçüncü derece Hermite, u ve m için doğrusaldır.
- Geri beslemeli inişlerin son bir iki satırında u, 0/0 yüzünden sapabilir; sayılar olduğu gibi bırakıldı.
- `asama4_ozet.csv` 10000 satırdır: beş alfa, her biri 2000 iniş.
