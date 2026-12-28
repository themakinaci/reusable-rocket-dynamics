# reusable-rocket-dynamics

Yeniden kullanılabilir roketlerin iniş dinamiği: analitik çözüm ve ispat, yayımlanmış görüntü kayıtlarından ölçüm, sayısal modeller. Her çalışma kendi klasöründedir; türetmeler, varsayımlar, ölçüm hataları ve sonuçların geçerlilik sınırları o klasörün `README.md` dosyasındadır.

Bağımsız bir çalışmadır, SpaceX ile bağı yoktur. Hakem denetiminden geçmemiştir.

[![Kule kollarıyla yakalama](tower-catch/output/tower-catch.png)](tower-catch)

## Çalışmalar

| Çalışma | Konu | Araçlar |
|---|---|---|
| [Starship üst kademesinin kule kollarıyla yakalanması: iniş dinamiği ve kol yükü](tower-catch) | En az yakıtlı iniş, dönüş, motor arızası, kollarla temas; Flight 16 görüntü kaydından ölçüm | Python, Lean 4 |
| [Düşey iniş: ateşleme gecikmesi ve geri beslemeli fren](vertical-landing) | Geç ateşlemenin bedeli, geri beslemenin düzeltebildiği en büyük gecikme | Simulink, Python |
| [Motorun tepki süresi, hafifleyen gemi ve rastgele inişler](engine-response) | Tepki süresi, azalan kütle, en düşük itki; örnek hata dağılımlarıyla iniş başarısı | Simulink, MATLAB, Python |
| [İnişte motor arızası ve yörünge izleme](engine-failure) | Tek motor sönerse gereken itki payı ve yedek motorun süresi; yatay sapma, rastgele inişler | Simulink, MATLAB, Python |
| [Gövde etrafında akış: silindirden gemi ölçeğine](body-aerodynamics) | Fluent hesabının bağımsız çözücü ve yayımlanmış değerlerle sınanması; gemi ölçeğinde sürükleme ve sınırları | Ansys Fluent, C, Python |

## Kule kollarıyla yakalama

Flight 16'da (Aralık 2026) Starship'in üst kademesi Ship 43, iniş ayağı üzerine değil, kalkış kulesinin iki koluna indi. Çalışma şu sorulara cevap arar: Harcanan yakıt neye bağlıdır? En az yakıtlı iniş hangisidir ve hatalara ne kadar dayanır? Gövde dönüşte neden dikeyi aşar? Kollara ne kadar yük biner?

![Dönüş ve iniş](tower-catch/output/tower-catch.gif)

*Yörünge, ölçümle uyumlu model çözümüdür; üst bölümü ölçülmedi.*

### Yöntem

1. **Analitik çözüm.** Hava direnci ihmal edilen düşey iniş elle çözülür ve ispatlanır. 23 teorem Lean 4 ile biçimsel olarak da ispatlıdır.
2. **Ölçüm.** SpaceX'in yayımladığı 27 saniyelik kayıttan kamera hareketi ayıklanır; geminin yüksekliği, hızı, yavaşlaması ve eğimi bulunur. Ölçeği geminin bilinen boyutları verir.
3. **Sayısal modeller.** Analitik çözümün varsayımları üç modelde sırayla kaldırılır.
4. **Karşılaştırma.** Her karşılaştırma girdi, sınama ya da uydurma diye etiketlenir; modele zaten verilmiş bir ölçümle uyuşma, doğrulama sayılmaz.

| Model | Kapsam | Yanıtladığı soru |
|---|---|---|
| [M1](tower-catch/sim/M1.md) | Düşey iniş: azalan kütle, hava direnci, motor kademeleri, geri beslemeli denetim | Bir motor sönerse ne olur? |
| [M2](tower-catch/sim/M2.md) | Düşey düzlemde rijit gövde: itki yönlendirmesi, hava kuvveti ve momenti | Dönüşün yakıt ve yükseklik bedeli nedir? |
| [M3](tower-catch/sim/M3.md) | Kollara oturma: yay, sönüm, iki pim, kademeli motor kapanışı | Kolların özellikleri hareketten ne ölçüde kestirilebilir? |

### Yakıt ve en kısa iniş

Düşey inişte roket denkleminin integrali

```math
c \ln\frac{m_0}{m_f} = v_0 + g t_f
```

verir: Başlangıç koşulları aynıysa yakıt yalnız iniş süresine bağlıdır. En kısa, dolayısıyla en az yakıtlı iniş, serbest düşüş ve ardından tam itkidir; kütle azalırken de geçerlidir. Bu iniş hata payı içermez. 60.3 m/s hızda ve 2g itki ivmesinde 0.1 s ateşleme gecikmesi, 15.4 m/s varış hızı demektir.

### Ölçülen fren ve motor arızası

![Son 77 metre](tower-catch/output/landing-burn.png)

İki motorlu fren evresinde ölçülen kuvvet/ağırlık oranı 1.28'dir [1.23–1.34]. M1'de iki motordan biri sönerse, kollara 3 m/s'den hızlı varma oranı ölçülen fren ivmesinde %2, 8 m/s²'lik frende %50'dir (en düşük itki %25 alınırsa; %35'te sert frenin oranı %13'e iner). Yumuşak fren, motorların en düşük itkisiyle de açıklanabilir; ölçüm iki nedeni ayıramaz.

### Dönüş

![Dikeyin aşılması](tower-catch/output/flip.png)

Hava kuvveti yokken ve dönüş yeterince yavaşken, yatay hızın sıfırlanması gövdenin dikeyi aşmasını gerektirir (Teorem 5). M2'ye göre yatay süzülmeden iniş, dik inişe göre yaklaşık 1.8 t [1.5–2.2] daha çok yakıt ve 315 m [240–380] daha çok yükseklik ister.

### Kollara oturma

![Yükün motordan kollara geçişi](tower-catch/output/catch.png)

Motorlar kapandıktan sonra ölçülen en büyük kol kuvveti/ağırlık oranı, yaklaşık 0.3 s'lik pencerede 1.23'tür [1.17–1.33]. İtki temas anında birden kesilseydi, sönümsüz kolda bu oran en az 2 olurdu.

### Ne kadar güvenilir?

| Düzey | Sonuç |
|---|---|
| İspatlı (ideal modelde) | Yakıt bağıntısı, en kısa iniş, hata formülleri, dikeyin aşılması |
| Ölçülen | 1.28 ve 1.23 oranları, son 77 metredeki yükseklik ve hız |
| Modele bağlı | Dönüşün bedeli, ters yatmanın büyüklüğü, temas anı, kolların yük payı |
| Belirlenemeyen | Geminin kütlesi, harcadığı yakıt, kolların sertliği, 0.3 s'den kısa darbeler |

**Açık kalan:** M3 son motor için 1.32–1.35 itki/ağırlık oranı ister, alevdeki şok aralığı 0.95–1.21 verir. Bu fark kapanmadı.

Türetmelerin ve ispatların tamamı, araç verileri, belirsizlikler ve kaynaklar: [tower-catch/README.md](tower-catch/README.md)

## Düşey iniş: gecikme ve geri besleme

![Yükseklik, hız ve itki](vertical-landing/simulink/grafikler.png)

En az yakıtlı inişte motor 0.1 s geç ateşlenirse gemi düzeye 17.29 m/s ile varır (400 m, 60 m/s, 2g) ve hiçbir denetleyici bunu düzeltemez, çünkü motor zaten tam güçtedir. Fren 1.7g'ye göre planlanırsa geri besleme 0.713 s'ye kadar gecikmeyi giderir; bedeli 1.57 s ve 126 t'lik örnek kütlede 0.58 t yakıttır. Elle çözüm ve Simulink modeli aynı sonucu verir: [vertical-landing/README.md](vertical-landing/README.md)

## Motorun tepki süresi ve rastgele inişler

![200 rastgele iniş](engine-response/output/rastgele_inisler.gif)

Motorun kısa bir tepki süresi, tam itkili inişte neredeyse aynı süreli bir ateşleme gecikmesi gibi davranır: 0.1 s, 17.23 m/s varış hızı demektir. Gecikme, tepki süresi, itki ve ölçüm hatası rastgele seçildiğinde 2 m/s'yi aşmayan inişlerin oranı, fren 1.5g'ye göre planlanırsa %83, 1.9g'ye göre planlanırsa %14'tür. Dağılımlar örnektir, oranlar gerçek bir araca ait değildir: [engine-response/README.md](engine-response/README.md)

## Motor arızası ve yörünge izleme

![Üç motordan biri 6. saniyede sönerse](engine-failure/output/motor_arizasi.gif)

Fren 1.5g'ye göre planlanırsa üç motorlu gemi, motorlardan biri hangi yükseklikte sönerse sönsün durabilmek için, motorlar anında tepki verse bile en az 2.25g'lik itki ivmesi taşımalıdır; 50 m yandan gelirken ve tepki süresi 0.1 s iken, yere 2 m/s'yi aşmadan inmek için bile 2.31g gerekir. 2.5g'de, örnek hata dağılımlarıyla ve rastgele bir motor arızasıyla koşulan 2000 inişin %46.9'u dört iniş ölçütünü birlikte sağlar. Yatay plan ölçülen konuma ve hıza göre çizilirse oran %76.0 olur; kalan kaybın en büyük kaynağı rüzgarı temsil eden yatay ivmedir: [engine-failure/README.md](engine-failure/README.md)

## Gövde etrafında akış

![Re = 100, bir kopma dönemi](body-aerodynamics/output/girdap_re100.gif)

Yan yatarak süzülen geminin çevresindeki akış, en basit biçimden, dairesel silindirden başlanarak hesaplanır. Re = 40 ve Re = 100'de Fluent'in sürükleme katsayısı (1.504 ve 1.321), bu çalışma için yazılan ayrı bir çözücünün ağ düzeltmeli sonucuyla %0.1 içinde aynıdır. Gemi ölçeğinde ise iki boyutlu hesap 0.31 verir, deneylerdeki 0.52–0.70'in altında kalır ve tasarım değeri olarak kullanılamaz: [body-aerodynamics/README.md](body-aerodynamics/README.md)

## Planlanan

- Dönüş, iniş ve temasın altı serbestlik dereceli tek modelde birleştirilmesi, bağımsız ikinci bir çözücüyle sınanması.
- Ölçekli deneyler.

## Kurulum

```
pip install -r requirements.txt
cd tower-catch        # ya da vertical-landing, engine-response, engine-failure, body-aerodynamics
python solve.py
```

`tower-catch/solve.py` kayıtlı sonuçları çizer ve formülleri denetler, uzun hesaplar `sim/` altındadır; `vertical-landing/solve.py` elle çözümü sayısal çözüm ve Simulink sonucuyla karşılaştırır; `engine-response/solve.py` buna rastgele inişleri ekler; `engine-failure/solve.py` motor arızası formüllerini ve MATLAB'daki inişleri ayrı bir çözücüyle denetler; `body-aerodynamics/solve.py` Fluent serilerini bağımsız çözücü ve yayımlanmış değerlerle karşılaştırır. Her commit'te GitHub Actions `solve.py` dosyalarını çalıştırır; Lean klasörü değiştiğinde ispatlar derlenir ve `sorry` bulunmadığı denetlenir.

```
common/              ortak çizim düzeni
tower-catch/
  README.md          türetmeler, ispatlar, ölçüm, karşılaştırma
  solve.py           şekiller ve hızlı denetimler
  sim/               ölçüm betikleri, M1–M3 modelleri, kayıtlı sonuçlar
  lean/              biçimsel ispatlar
  output/            şekiller ve animasyon
vertical-landing/
  README.md          elle çözüm, karşılaştırma, sınırlar
  solve.py           kapalı çözüm ve sayısal denetim
  simulink/          modeli kuran ve sınayan betikler, sonuçlar, görüntüler
engine-response/
  README.md          tepki süresi, azalan kütle, en düşük itki, rastgele inişler
  solve.py           kapalı çözüm, sayısal çözüm ve rastgele inişlerle denetim
  animation.py       animasyonlar
  matlab/            Simulink ve MATLAB betikleri, sonuçlar, ayrıntılı rapor
  output/            animasyonlar
engine-failure/
  README.md          motor arızası, yedek motor, yatay sapma, rastgele inişler
  model.py           bağımsız çözücü
  solve.py           formüllerin ve MATLAB sonuçlarının denetimi
  animation.py       animasyonlar
  matlab/            Simulink ve MATLAB betikleri, sonuçlar, ayrıntılı raporlar
  output/            animasyonlar
body-aerodynamics/
  README.md          silindir, gemi ölçeği, karşılaştırma, sınırlar
  solve.py           katsayılar ve denetimler
  figures.py         karşılaştırma şekilleri
  solver/            bağımsız çözücü (C) ve sonuçları
  fluent/            Fluent betikleri ve kuvvet serileri
  output/            şekiller ve animasyon
```

## Lisans

Kod [MIT](LICENSE), metinler, görseller, animasyonlar ve veriler [CC BY 4.0](LICENSE-CONTENT.md) lisanslıdır. Koşul atıftır: *themakinaci, reusable-rocket-dynamics, github.com/themakinaci/reusable-rocket-dynamics*. Görüntü kayıtları sahiplerine aittir ve depoda yoktur.

---

**English.** Landing dynamics of reusable rockets: analytical solutions and proofs, measurements from published footage, and numerical models. The first study covers the tower catch of the Starship upper stage on Flight 16.

For a drag-free vertical landing from a given initial state, propellant use depends only on landing time; the minimum-propellant landing is free fall followed by full thrust and has no margin for error. Three numerical models then add engine failure, the planar flip and arm contact. From the footage, the force-to-weight ratio is 1.28 [1.23–1.34] during the two-engine burn, and the peak arm force-to-weight ratio after engine shutdown is 1.23 [1.17–1.33] over a window of about 0.3 s. Vehicle mass, propellant use and arm stiffness cannot be determined from this footage. A second study treats late ignition and feedback braking in Simulink: a burn planned at 1.7g absorbs delays up to 0.713 s. A third adds engine response time, decreasing mass, a minimum thrust and random landings with example error distributions. A fourth covers engine failure with trajectory tracking: with three engines and a burn planned at 1.5g, surviving one failure at any altitude requires a maximum thrust acceleration of at least 2.25g even with instantly responding engines. A fifth computes the flow past a cylinder in Fluent, checks it against an independent solver and published values at Re = 40 and 100, and shows that the full-scale result falls below experiments. 23 theorems are proved in Lean 4.

Documentation is in Turkish with English summaries. Independent work, not affiliated with SpaceX and not peer reviewed. License: code MIT, other content CC BY 4.0 (attribution: themakinaci, reusable-rocket-dynamics).
