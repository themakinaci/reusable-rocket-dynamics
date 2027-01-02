# Gövde etrafında akış: silindirden gemi ölçeğine

![Re = 100, bir kopma dönemi](output/girdap_re100.gif)

*Re = 100'de silindirin arkasından sırayla kopan girdaplar (Fluent, vortisite büyüklüğü, bir tam dönem). Çap ve hız 1 alındığı için renk çubuğundaki s⁻¹ burada U/D demektir; ölçek 0–3 aralığındadır, daha büyük değerler kesilmiştir.*

Starship'in üst kademesi atmosferde yan yatarak süzülür; düşüşünü yavaşlatan, gövdeye yandan çarpan havadır. Bu çalışma o akışın hesabına en basit biçimden, dairesel silindirden başlar. Önce yöntem, sonucu iyi bilinen iki akışta ($\mathrm{Re} = 40$ ve $\mathrm{Re} = 100$) sınanır. Sonra aynı yöntem 9 m çapa ve 94 m/s hıza uygulanır ve orada nerede yetersiz kaldığı gösterilir.

**Sonuçlar**

- **İki boyutlu laminer akışta sayısal kurulum doğrulandı.** Sürükleme katsayısı $\mathrm{Re} = 40$'ta 1.504, $\mathrm{Re} = 100$'de 1.321'dir. Ayrı bir yöntemle yazılmış ikinci çözücünün ağ düzeltmeli sonucu bu iki toplam değerle %0.1 içinde aynıdır; basınç ve sürtünme paylarında fark %0.9'a çıkar. Aşağıdaki karşılaştırma tablolarında yer alan yayımlanmış hesaplarla $C_d$ farkı en çok %0.7 dolayındadır.
- **Gemi ölçeğinde hesap tasarım değeri vermez.** İki boyutlu silindirde $C_d = 0.31$ çıkar; deneylerde bu değer $\mathrm{Re}$ = 3–10 milyon aralığında 0.52–0.70'tir (pürüzsüz yüzeyde 0.52–0.54, kumlanmış yüzeyde 0.70). Ağdan bağımsızlık da gösterilememiştir.
- **Üç boyutlu örnek gövde süzülme hızıyla uyuşmaz.** Hesap $C_{d}A = 147$ m² verir; süzülme hızından bulunan aralık 224–295 m²'dir. Farkın nedeni bu çalışmada ayrılamamıştır. Hesapta, simetrik akışta beklenmeyen kalıcı bir yanal kuvvet de vardır (bölüm 6).

## 1. Tanımlar

```math
\mathrm{Re} = \frac{U D}{\nu}
```

```math
C_d = \frac{F_d}{\frac{1}{2} \rho U^2 D}, \qquad C_l = \frac{F_l}{\frac{1}{2} \rho U^2 D} \qquad \text{(birim uzunluk başına kuvvet)}
```

```math
\mathrm{St} = \frac{f D}{U} \qquad \text{(} f \text{: girdap kopma frekansı)}
```

$L/D$: silindirin arka yüzünden, eksen hızının işaret değiştirdiği noktaya uzaklığın çapa oranı.

Üç boyutlu gövdede $D$ yerine referans alanı $A$ = boy × çap = 52.1 m × 9 m = 468.9 m² kullanılır. Burun sivrildiği ve kuyruk köşesi yuvarlak olduğu için gövdenin gerçek izdüşüm alanı 431 m²'dir, yani referans alanından %8 küçüktür. $C_{d}A$ bu seçimden etkilenmez.

## 2. Yöntem

**Fluent.** Ansys Fluent 2026 R1 (öğrenci sürümü); sıkıştırılamaz, basınç tabanlı, çift duyarlıklı. Uzayda (türbülanslı koşularda $k$ ve $\omega$ denklemleri dahil) ve zamanda ikinci mertebe, basınç-hız bağlaşımı "Coupled", gradyan en küçük kareler. İki boyutlu ağlar [oag.py](fluent/betik/oag.py) ile üretilen dairesel O-ağıdır; dış sınırın $x \lt 0$ yarısı hız girişi, $x \gt 0$ yarısı basınç çıkışıdır.

| | $\mathrm{Re} = 40$ | $\mathrm{Re} = 100$ | Gemi çapı, 2 boyutlu | Örnek gövde, 3 boyutlu |
|---|---|---|---|---|
| $D$, $U$, $\rho$, $\mu$ | 1, 1, 1, 1/40 | 1, 1, 1, 1/100 | 9 m, 94 m/s, 1.15 kg/m³, $1.8 \times 10^{-5}$ Pa·s | aynı |
| Akış modeli | laminer, kararlı | laminer, zamana bağlı | $k\text{-}\omega$ SST, zamana bağlı | $k\text{-}\omega$ SST, zamana bağlı |
| Dış sınırın yarıçapı | $100 D$ | $100 D$ | $100 D$ | 400 m |
| Girişte türbülans | – | – | şiddet %1, $\mu_t /\mu = 5$ | aynı |
| $\mu_t /\mu$ üst sınırı | – | – | $10^{12}$ (kaldırılmış) | $10^{12}$ (kaldırılmış) |
| Kalıntı ölçütü: süreklilik; hız; $k$ ve $\omega$ | $10^{-9}$; $10^{-9}$; – | $2 \times 10^{-3}$; $10^{-7}$; – | $10^{-4}$; $10^{-8}$; $10^{-5}$ | $10^{-4}$; $10^{-7}$; $10^{-5}$ |
| Zaman adımı başına en çok iterasyon | – | 12 ($dt/2$ koşusunda 20) | 60 | 25 |
| Süre | – | $180 D/U$ ($dt/2$ koşusu $90 D/U$) | ortalama için 3.3 s ($dt/2$ koşusu 2.45 s) | 9.8 s |

İki boyutlu ağlar `python oag.py çıktı.msh D R_dış açı yarıçap ilk_hücre` komutuyla, şu değerlerle yeniden üretilir:

| Ağ | Hücre (açı × yarıçap) | $D$ | $R_{\text{dış}}$ | İlk hücre |
|---|---|---|---|---|
| $\mathrm{Re} = 40$ ve 100 | 15360 (160 × 96) | 1 | 100 | 0.014 |
| $\mathrm{Re} = 40$ ve 100 | 31008 (228 × 136) | 1 | 100 | 0.0099 |
| $\mathrm{Re} = 40$ ve 100 | 61440 (320 × 192) | 1 | 100 | 0.007 |
| yalnız $\mathrm{Re} = 40$ | 122944 (452 × 272) | 1 | 100 | 0.00495 |
| gemi çapı | 31680 (240 × 132) | 9 m | 900 m | $1.5 \times 10^{-5}$ m |
| gemi çapı | 63580 (340 × 187) | 9 m | 900 m | $1.5 \times 10^{-5}$ m |

Simetriyi bozmak için silindir yüzeyi $\mathrm{Re} = 100$'de ve gemi çapında yalnız ilk $2 D/U$ boyunca $U/D$ açısal hızıyla döndürülür. Ortalamalar, aksi yazılmadıkça son 10 tam dönemden alınır; dönem, $C_l$'nin yükselen sıfır geçişleri arasıdır. Zamana bağlı koşularda kalıntı ölçütüne, $\mathrm{Re} = 100$'de ve üç boyutlu gövdede bütün adımlarda, gemi çapında tablodaki koşuların adımlarının %99'undan fazlasında ulaşılmıştır. $\mathrm{Re} = 100$'deki $dt/2$ koşusu, aynı ağın yerleşmiş çözümünden sürdürülmüştür.

Ağ belirsizliği, ağ yakınsama indeksi (GCI) ile verilir: üç ağ varsa görünen mertebe ve güvenlik katsayısı 1.25; iki ağ varsa mertebe 2 varsayımı ve güvenlik katsayısı 3.

**Bağımsız çözücü.** [cylinder.c](solver/cylinder.c) aynı akışı başka bir yoldan çözer: hız ve basınç yerine vortisite ve akım fonksiyonu, hücre yerine açı yönünde Fourier serisi, dış sınırda serbest akım yerine potansiyel akışla birleşme. Fluent'ten hiçbir veri almaz. Dış bölgenin yarısında ($r \gt R_{\text{dış}}/2$) vortisite yumuşakça söndürülür. Tablolarda verilen değerler tek bir koşu değildir: yarıçap yönündeki ağ hatası, ikinci mertebe varsayılarak en ince iki ağdan bulunup çıkarılmıştır. Üçüncü ağdan görünen mertebe 1.6–2.2 arasındadır. Açı yönünde 256 yerine 512 nokta kullanmak $C_d$'yi %0.07'den az değiştirir. Dış sınır $100 D$ alınmıştır.

## 3. Re = 40, kararlı akış

| Hücre | $C_d$ | Basınç payı | Sürtünme payı | $L/D$ |
|---|---|---|---|---|
| 15360 | 1.5053 | 0.9754 | 0.5299 | 2.211 |
| 31008 | 1.5041 | 0.9774 | 0.5267 | 2.230 |
| 61440 | 1.5037 | 0.9793 | 0.5244 | 2.239 |
| 122944 | 1.5037 | 0.9809 | 0.5228 | 2.243 |

Toplam $C_d$ ağla neredeyse hiç değişmez, çünkü payların hataları ters işaretlidir ve birbirini götürür. Belirsizlik için payların GCI değeri daha uygun bir ölçüdür: basınçta %0.8, sürtünmede %0.9. Basınç payının görünen mertebesi 0.6'dır; bu pay henüz ikinci mertebeyle yakınsamamaktadır.

| | Fluent | Bağımsız çözücü | Fornberg 1980 | Li ve ark. 2022 |
|---|---|---|---|---|
| $C_d$ | 1.504 | 1.502 | 1.498 | 1.502 |
| Basınç payı | 0.981 | 0.984 | – | 0.981 |
| Sürtünme payı | 0.523 | 0.518 | – | 0.521 |
| $L/D$ | 2.243 | 2.242 | 2.24 † | 2.191 |

† Li ve ark. tablosundan alınmıştır.

Dış sınırın yeri $C_d$'yi biraz değiştirir: bağımsız çözücüde $100 D$ yerine $200 D$ alınınca (vortisitenin söndürüldüğü bölge de $50 D$'den $100 D$'ye uzaklaşır) 1.502'den 1.500'e iner. Bu, Fornberg'in daha uzak sınırla (yaklaşık $300 D$) bulduğu 1.498'e yaklaşan yöndedir. Yayınlarda daha büyük değerler de vardır: arXiv:1806.01721'deki Tablo 1, Tritton'un 1959 deneyi için 1.57, üç hesap için 1.53–1.57 verir. Dış sınırın yakın olması $C_d$'yi büyütür, ama bu farkların nedeni burada incelenmemiştir.

## 4. Re = 100, girdap kopması

| Hücre | Zaman adımı ($D/U$) | $C_d$ | $C_l$ genliği | $C_l$ rms | $\mathrm{St}$ |
|---|---|---|---|---|---|
| 15360 | 0.05 | 1.3174 | 0.3250 | 0.2297 | 0.1625 |
| 31008 | 0.05 | 1.3193 | 0.3221 | 0.2276 | 0.1634 |
| 61440 | 0.05 | 1.3207 | 0.3208 | 0.2267 | 0.1637 |
| 31008 | 0.025 | 1.3189 | 0.3218 | 0.2275 | 0.1624 |

Üç ağdan GCI: $C_d$ %0.3, $C_l$ genliği %0.4, $\mathrm{St}$ %0.2.

| | Fluent | Bağımsız çözücü | Qu ve ark. 2013 † | Park ve ark. 1998 † | Williamson 1989, deney † |
|---|---|---|---|---|---|
| $C_d$ | 1.321 | 1.321 | 1.319 | 1.33 | – |
| $C_l$ rms | 0.227 | 0.226 | 0.225 | 0.23 | – |
| $\mathrm{St}$ | 0.164 | 0.164 | 0.165 | 0.165 | 0.164–0.165 |

† Asıl makaleden değil, onu alıntılayan makalelerin tablolarından alınmıştır.

![İki çözücünün karşılaştırması](output/iki_cozucu.png)

*Alttaki grafiğin düşey ekseni çok dardır (yaklaşık 1.306–1.331). Bağımsız çözücünün eğrisi ağ düzeltmesi yapılmamış tek bir koşudur; bu yüzden tablodaki değerden %0.4 aşağıdadır.*

**Zaman adımı.** Fluent'te adım yarıya inince $\mathrm{St}$ %0.6 küçülür (0.1634 → 0.1624) ve bağımsız çözücünün 0.1640'ından uzaklaşır. Bağımsız çözücüde aynı sınama $\mathrm{St}$'yi %0.002'den az değiştirir. Bu yüzden değişim akışın değil, Fluent koşusunun özelliği olarak yorumlanmıştır. Nedeni ayrılmamıştır: zaman adımının kendisi ya da gevşek tutulan süreklilik ölçütü olabilir. Ölçüt en kaba ağda 0.05 adımla sıkılaştırıldığında $\mathrm{St}$ %0.06 değişmiştir; küçük adımla sıkı ölçüt birlikte koşulmamıştır. İnce adımın bağımsız çözücüden farkı %1 olduğu için $\mathrm{St}$'nin belirsizliği %1 alınmıştır.

## 5. Gemi ölçeği: iki boyutlu silindir

$D = 9$ m, $U = 94$ m/s, $\rho = 1.15$ kg/m³, $\mathrm{Re} = 54$ milyon; $k\text{-}\omega$ SST türbülans modeli. İnce ağda $y^+$ ortalama 1.5, en çok 2.8'dir.

| Hücre | Zaman adımı (s) | $C_d$ | $C_l$ genliği | $\mathrm{St}$ |
|---|---|---|---|---|
| 31680 | 0.0025 | 0.303 | 0.189 | 0.355 |
| 63580 | 0.0025 | 0.311 | 0.208 | 0.366 |
| 31680 | 0.00125 | 0.300 | 0.177 | 0.356 |

Son satır 10 yerine 5 dönemin ortalamasıdır. İnce ağdaki koşu, kaba ağın çözümünden başlatılmıştır ve $C_l$ genliği son 10 dönemde hâlâ %6 değişmektedir. İki ağdan GCI: $C_d$ %8, $C_l$ genliği %28, $\mathrm{St}$ %9. Bu yüzdeler kesin bir belirsizlik sınırı değil, büyüklük göstergesidir: ince ağdaki çözüm tam yerleşmemiştir ve duvardaki ilk hücre iki ağda aynı tutulduğu için ağ her yönde aynı oranda sıklaşmaz.

![Yüksek Reynolds sayısında karşılaştırma](output/yuksek_re.png)

*Üç boyutlu gövde ve süzülme aralığı, boy × çap referans alanıyla (468.9 m²) çizilmiştir; gerçek izdüşüm alanıyla ikisi de %9 yukarı kayar.*

| Kaynak | $\mathrm{Re}$ (milyon) | $C_d$ | $\mathrm{St}$ |
|---|---|---|---|
| Bu çalışma, 2 boyutlu hesap | 54 | 0.31 | 0.37 |
| Viré ve ark. 2020, aynı türbülans modeliyle 2 boyutlu hesap § | 3.6 | 0.42 | 0.32 |
| Jones ve ark. 1969, deney, pürüzsüz yüzey, Mach ≤ 0.2 | 3 | 0.54 | – |
| Jones ve ark. 1969, deney, pürüzsüz yüzey, Mach ≤ 0.2 | 10 | 0.52 | yaklaşık 0.3 |
| Roshko 1961, deney, kumlanmış yüzey ‡ | 3.5–10 | 0.7 | 0.27 |

§ Sayılar makalenin ön baskısından okunmuştur. ‡ Katsayılar makalenin özetinden, yüzey bilgisi Jones ve ark. raporundan alınmıştır; rapor iki deney arasındaki farkı büyük olasılıkla yüzey pürüzlülüğüne bağlar.

Jones ve ark. $\mathrm{St}$ değerini 8–17 milyon aralığı için verir, bu aralığın üst bölümünde Mach sayısı büyüyebilir. Mach 0.3'ün altında 10.9 milyona çıkan bir deney daha vardır (James ve ark. 1980), ama tam metnine ulaşılamadığı için değeri kullanılmamıştır. 54 milyonda, laboratuvarda ve düz silindirle yapılmış bir deney bulunamadı, bu yüzden karşılaştırma dolaylıdır. Yayımlanmış benzer hesap da deneylerin altında kalır.

Hesapta akış yüzeyden 120.5 derecede, yani silindirin oldukça arkasında ayrılır. Geç ayrılma izi daraltır ve sürüklemeyi küçültür. Türbülans modelinin ayrılmayı geciktirmesi, düşük $C_d$ için akla yatkın bir açıklamadır; burada sınanmamıştır.

**Bir ayar uyarısı.** Fluent, türbülans viskozitesinin moleküler viskoziteye oranını varsayılan olarak $10^5$ ile sınırlar. İlk koşularda bu sınır yüzlerce hücrede devreye girdi. Sınır kalktığında 31680 hücreli ağda $C_d$ 0.452'den 0.303'e, $C_l$ genliği 0.747'den 0.189'a indi. Tablodaki sonuçlar sınır kaldırılarak alınmıştır ([gemi_capi_devam.py](fluent/betik/gemi_capi_devam.py)); sınırlı koşunun serisi karşılaştırma için [veri klasöründedir](fluent/veri/gemi_capi_d1_sinirli.csv). Bu koşuda ölçüt daha sıkıdır ($10^{-5}$; $10^{-9}$; $10^{-6}$), ancak adımların %8.5'inde 60 iterasyonda sağlanamamıştır. Tablodaki ölçütle yapılan [bir başka sınırlı koşuda](fluent/veri/gemi_capi_d1_sinirli_ayni_olcut.csv) ise ölçüt bütün adımlarda sağlanmış, $C_d = 0.458$ çıkmıştır. Ölçüt farkı $C_d$'yi %1 dolayında, sınır ise üçte bir oranında değiştirir; düşüşün ana kaynağı sınırdır. Sınırlı koşunun 0.45'i deneylere daha yakındır, ama bir kırpmanın sonucudur.

## 6. Üç boyutlu örnek gövde

![Simetri düzleminde hız](output/govde_hiz.png)

*Simetri düzleminde anlık hız büyüklüğü (m/s), t = 9.8 s. Hava aşağıdan yukarı akar. Biçim örnektir, aracın gerçek geometrisi değildir.*

52.1 m boyunda, 9 m çapında gövde; burun 13 m uzunlukta teğet ojiv, kuyruk köşesi 1 m yarıçaplıdır, kanatçık ve motor yoktur. Akış gövdeye diktir. Ağ 345600 hücrelidir: yarım çevrede 36, boyda 80, dışa doğru 60 hücre, ilk hücre 1.2 mm ([govde3b.py](fluent/betik/govde3b.py)). Koşu, yakınsamamış bir kararlı çözümden (400 iterasyon) başlatılmıştır; zaman adımı 0.005 s'dir. İlk 4.4 s atılmış, kalan 5.4 s'nin ortalaması alınmıştır: $C_d = 0.314$, $C_{d}A = 147$ m². Gerçek izdüşüm alanıyla $C_d$ 0.341 olur.

Gövde ve akış simetrik olduğu halde yanal kuvvet katsayısının ortalaması sıfır değil, −0.136'dır; büyüklüğü $C_d$'nin %43'üdür ve işareti 4.4 s'den sonra hiç değişmez. Bunun kalıcı bir asimetri mi, başlangıç çözümünden kalan bir etki mi, yoksa ağ etkisi mi olduğu ayırt edilememiştir. Bu durum $C_d = 0.314$ değerini de belirsiz kılar.

Araç sabit hızla düşey iniyor ve gövdesi akışa dik duruyorsa sürükleme ağırlığı dengeler:

```math
m g = \tfrac{1}{2} \rho U^2 C_d A
```

$m$ = 126–140 t ve $U$ = 90–98 m/s için $C_{d}A$ = 224–295 m², yani $C_d$ = 0.48–0.63 bulunur ($g = 9.81$ m/s²; gerçek izdüşüm alanıyla 0.52–0.68). Kütle ve hız aralığı ile sabit yoğunluk (1.15 kg/m³) varsayımdır. Hesap bu aralığın altındadır. Olası nedenler:

- Türbülans modeli: iki boyutlu hesap da deneylerin altındadır.
- Eksik geometri: kanatçıklar ve motor eteği yoktur.
- Tek ağ: ağın etkisi ölçülmemiştir. Duvarda $y^+$ 12–358 arasındadır; sınır tabaka çözülmez, duvar bağıntısıyla hesaplanır.
- Sıkıştırılabilirlik: yerel hızlar yüksektir (bölüm 8), hesap bunu içermez.
- Yüzey: karolar ve pürüzlülük yoktur.
- Süzülme dengesi: gerçek süzülmede hücum açısı 90 dereceden farklı, hız ve yoğunluk değişken olabilir.

Hangisinin ne kadar pay taşıdığı bilinmemektedir.

## 7. Doğrulama

`solve.py` zaman serilerinden bütün katsayıları yeniden hesaplar ve 136 denetim yapar: bağımsız çözücü ve yayımlanmış değerlerle karşılaştırma, payların toplamı, yüzey basıncı ve sürtünmesinin integrali (gemi ölçeğinde 0.311, zaman serisiyle aynı), çözücünün mertebesi, zaman adımına ve açı çözünürlüğüne duyarlılığı, bu sayfadaki başlıca sayıların hesapla aynı olması.

Düşük Reynolds sayısındaki uyum, ağın, sınır koşullarının ve kuvvet hesabının doğru kurulduğunu gösterir. Türbülans modelini sınamaz, çünkü bu akışlarda türbülans yoktur.

## 8. Sınırlar

- $\mathrm{Re} = 40$ ve $\mathrm{Re} = 100$ iki boyutlu ve laminerdir.
- Gemi ölçeğinde iz gerçekte üç boyutludur; iki boyutlu hesap kopmayı silindir boyunca eşzamanlı sayar. Sınır tabaka baştan türbülanslı kabul edilir, yüzey pürüzlülüğü yoktur.
- Sıkıştırılabilirlik hesaba katılmaz. Serbest akımda Mach 0.28'dir. İki boyutlu silindirin yanlarında ortalama basınçtan bulunan hız 175 m/s'dir (Mach 0.52); üç boyutlu gövdede $t = 9.8$ s'deki anlık alanda hız, burnun sivri ucundaki hücrelerde 279 m/s'ye (Mach yaklaşık 0.8; bölüm 6'daki görüntünün ölçeğinde 263), yanlarda ve kuyruk köşesinde yaklaşık 170 m/s'ye (Mach 0.5) ulaşır. Bu bölgelerde kabul geçerli değildir.
- Üç boyutlu hesapta yalnız 90 derecelik hücum açısı, tek ağ, tek zaman adımı ve yanal kuvvetin 8 dönemi vardır. Yanal kuvvetin sıfır olmayan ortalamasının nedeni bilinmemektedir (bölüm 6).

## Çalıştırma

```
python solve.py            # denetimler, birkaç saniye
python solve.py --coz      # çözücünün 12 koşusunu yineler (gcc, 20 dakika)
python figures.py          # karşılaştırma şekilleri (matplotlib 3.7 ya da üstü)
```

`fluent/betik` klasöründeki betikler Fluent'in Python arayüzünde çalışır ve koşuların nasıl kurulduğunu gösterir; koşu adı, ağ ve süre gibi değişkenler dışarıdan verilir. Ağ ve çözüm dosyaları büyük oldukları için depoda değildir. `fluent/veri` klasöründe kuvvetlerin zaman serileri vardır.

## Kaynaklar

- Fornberg, B. (1980). *J. Fluid Mech.* 98, 819–855. [doi:10.1017/s0022112080000419](https://doi.org/10.1017/s0022112080000419)
- Li, Y., Peng, S., Kouser, T. (2022). Effect of wall slip on laminar flow past a circular cylinder. *Acta Mech.* 233, 3957–3975. [doi:10.1007/s00707-022-03297-1](https://doi.org/10.1007/s00707-022-03297-1), arXiv:2205.15886
- Tritton, D. J. (1959). *J. Fluid Mech.* 6, 547–567. [doi:10.1017/s0022112059000829](https://doi.org/10.1017/s0022112059000829) (değeri, aşağıdaki Gokhale ve ark.'dan)
- Gokhale, N., Nikiforakis, N., Klein, R. (2018). A dimensionally split Cartesian cut cell method for the compressible Navier–Stokes equations. [arXiv:1806.01721](https://arxiv.org/abs/1806.01721)
- Qu, L. ve ark. (2013). *J. Fluids Struct.* 39, 347–370. [doi:10.1016/j.jfluidstructs.2013.02.007](https://doi.org/10.1016/j.jfluidstructs.2013.02.007)
- Park, J., Kwon, K., Choi, H. (1998). *KSME Int. J.* 12, 1200–1205. [doi:10.1007/bf02942594](https://doi.org/10.1007/bf02942594)
- Williamson, C. H. K. (1989). *J. Fluid Mech.* 206, 579–627. [doi:10.1017/s0022112089002429](https://doi.org/10.1017/s0022112089002429)
- Son üç kaynağın değerlerini alıntılayanlar: Papadakis, G., Riziotis, V. A., Voutsinas, S. G. (2022). *J. Fluids Struct.* 113, 103686. [doi:10.1016/j.jfluidstructs.2022.103686](https://doi.org/10.1016/j.jfluidstructs.2022.103686); Parvar, S. ve ark. (2023). Elastoviscoplastic fluid flow past a circular cylinder. arXiv:2303.09262
- Viré, A., Derksen, A., Folkersma, M., Sarwar, K. (2020). *Wind Energ. Sci.* 5, 793–806. [doi:10.5194/wes-5-793-2020](https://doi.org/10.5194/wes-5-793-2020); ön baskı [doi:10.5194/wes-2019-83](https://doi.org/10.5194/wes-2019-83)
- Jones, G. W., Cincotta, J. J., Walker, R. W. (1969). NASA TR R-300. [ntrs.nasa.gov/citations/19690007972](https://ntrs.nasa.gov/citations/19690007972)
- Roshko, A. (1961). *J. Fluid Mech.* 10, 345–356. [doi:10.1017/s0022112061000950](https://doi.org/10.1017/s0022112061000950)
- James, W. D., Paris, S. W., Malcolm, G. N. (1980). *AIAA J.* 18, 1066–1072. [doi:10.2514/3.50855](https://doi.org/10.2514/3.50855) (tam metin okunmadı)

---

**English.** Flow past a circular cylinder as a first step towards the belly-flop aerodynamics of the Starship upper stage. In two-dimensional laminar flow, Fluent gives a drag coefficient of 1.504 for the steady flow at $\mathrm{Re} = 40$ and a mean of 1.321 at $\mathrm{Re} = 100$. Grid-corrected results of an independent vorticity–streamfunction solver written for this study agree with both totals within 0.1%, and the published computations tabulated here agree in $C_d$ within about 0.7%. At full scale ($D = 9$ m, 94 m/s, $\mathrm{Re} = 5.4 \times 10^7$) a two-dimensional unsteady RANS computation with the $k\text{-}\omega$ SST model gives 0.31, below the values measured at $\mathrm{Re}$ = 3–10 × 10⁶ (0.52–0.54 for smooth and 0.70 for sand-blasted cylinders). It is not mesh independent and should not be used as a design value. A three-dimensional example body without flaps or engines gives $C_{d}A = 147$ m², below the 224–295 m² implied by the glide speed. The cause of this gap is not resolved here, and the computed flow has an unexplained mean side force of 43% of the drag.
