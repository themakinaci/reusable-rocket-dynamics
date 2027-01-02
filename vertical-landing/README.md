# Düşey iniş: ateşleme gecikmesi ve geri beslemeli fren

![Yükseklik, hız ve itki](simulink/grafikler.png)

En az yakıtlı düşey iniş, motorun bütün gücünü kullanır ve hataya yer bırakmaz. Bu çalışma iki soruya cevap arar: Motor geç ateşlenirse ne olur, geri besleme bunu ne zaman düzeltebilir? Problem elle çözülür, Simulink'te blok şeması olarak kurulur ve iki sonuç karşılaştırılır.

**Sonuçlar** ($h = 400$ m, $v_0 = 60$ m/s, $g = 9.81$ m/s², en büyük itki ivmesi 2g)
- 0.1 s geç ateşleme, yakalama düzeyine 17.29 m/s ile varmak demektir. Gereken itki 2.054g'dir; hiçbir denetleyici bunu 2g sınırıyla veremez.
- Fren 1.7g'ye göre planlanıp itki geri beslemeyle ayarlanırsa 0.713 s'ye kadar gecikme giderilir.
- Bu payın bedeli, gecikme olmadığında, 1.57 s daha uzun iniş ve 126 t'lik örnek kütlede 0.58 t yakıttır; gecikme arttıkça azalır.

## 1. Model

$y$: yakalama düzeyinden yükseklik, $v$: aşağı yönlü hız, $u$: itki ivmesi (itki / kütle).

```math
v' = g - u, \qquad y' = -v, \qquad 0 \le u \le A, \qquad A = 2g
```

```math
y(0) = h, \qquad v(0) = v_0, \qquad E_0 = v_0^2 + 2gh
```

Hareket düşeydir, hava direnci yoktur, itki komutu gecikmesiz uygulanır, hız ve yükseklik hatasız bilinir. En kısa inişin serbest düşüş ve ardından tam itki olduğu [tower-catch](../tower-catch) çalışmasında ispatlıdır.

| Durum | Ateşleme | İtki |
|---|---|---|
| A | $h_b$ yüksekliğinde | $A$ |
| B | A'dan 0.1 s geç | $A$ |
| C | 1.7g'ye göre planlanır, 0.1 s geç | $\min \lbrace v^2/(2y) + g, A\rbrace$ |

## 2. Elle çözüm

**Ateşleme yüksekliği.** Serbest düşüşte $v^2 + 2gy = E_0$, frende $v^2 = 2(A - g)y$. İkisinden

```math
h_b = \frac{E_0}{2A}
```

$A \gt g$ ve $h_b \le h$ için geçerlidir. Sonuç: 291.74 m, duruş 9.308 s.

**Gecikme.** Ateşleme $\delta$ kadar gecikirse, gemi motor açılmadan düzeye varmadıkça,

```math
v_c = \sqrt{A\delta (2v_i + g\delta)}
```

$v_i$, planlanan ateşleme anındaki hızdır (75.66 m/s). $\delta = 0.1$ s için $v_c = 17.29$ m/s.

**Geri besleme.** Kalan yolda durmak için gereken net yavaşlama $a = v^2/(2y)$'dir. $y \gt 0$ iken ve $a + g \le A$ ise yasa $v' = -a$ verir ve

```math
a' = \frac{2vv'}{2y} - \frac{v^2y'}{2y^2} = -\frac{av}{y} + \frac{av}{y} = 0
```

olur: İtki, gecikmeden sonra bulduğu değerde sabit kalır. Durum C'de bu değer 1.735g, duruş 10.641 s'dir.

**Payın sınırı.** Tam itki $h_b$'nin üstünde yeter, altında yetmez. $\alpha g$'ye göre planlanan ateşleme yüksekliği $h_\alpha = E_0/(2\alpha g)$'dir. Oradan $h_b$'ye düşüş süresi, giderilebilen en büyük gecikmedir:

```math
\delta_{max} = \frac{v_i(A) - v_i(\alpha g)}{g}
```

$h_\alpha \le h$ koşulu $\alpha \ge 1.459$ verir. $\alpha = 1.7$ için $\delta_{max} = 0.713$ s.

**Payın bedeli.** Yakıt $c \ln(m_0/m_f) = v_0 + g t_f$ bağıntısına uyar, yani yalnız süreye bağlıdır. $c = 3210$ m/s ve $m_0 = 126$ t örnek değerlerdir, araç verisi değildir.

| Gecikme (s) | Gereken itki (g) | Süre (s) | A'ya göre süre (s) | A'ya göre yakıt (t) |
|---|---|---|---|---|
| 0 | 1.700 | 10.881 | 1.572 | 0.58 |
| 0.1 | 1.735 | 10.641 | 1.333 | 0.49 |
| 0.3 | 1.811 | 10.182 | 0.874 | 0.32 |
| 0.5 | 1.896 | 9.747 | 0.439 | 0.16 |
| 0.713 | 2.000 | 9.308 | 0 | 0 |

Gecikme arttıkça fark azalır, çünkü geri besleme itkiyi yükseltir ve iniş kısalır. $\delta_{max}$'ta iniş Durum A'nın kendisidir; pay da o anda biter.

**Planlanan itkinin seçimi.** $\alpha$ küçüldükçe hem giderilebilen gecikme hem bedel büyür. Bedel gecikme yokken, A'ya göredir:

| $\alpha$ | En büyük gecikme (s) | Ek süre (s) | Ek yakıt (t) |
|---|---|---|---|
| 1.459 | 1.596 | 4.025 | 1.47 |
| 1.5 | 1.415 | 3.467 | 1.27 |
| 1.6 | 1.033 | 2.386 | 0.87 |
| 1.7 | 0.713 | 1.572 | 0.58 |
| 1.8 | 0.441 | 0.936 | 0.34 |
| 1.9 | 0.206 | 0.423 | 0.15 |
| 2 | 0 | 0 | 0 |

Tablo tek başına bir en iyi değer vermez; seçim, beklenen gecikmenin dağılımına bağlıdır.

## 3. Simulink modeli

![Blok şeması](simulink/model.png)

Model `kur_model.m` ile sıfırdan kurulur; `dusey_inis.slx` dosyası depoda değildir, betik üretir. `kos_ve_sina.m` üç durumu koşar, elle çözümle ve blok şeması kullanmayan ayrı bir `ode45` çözümüyle karşılaştırır, toleransı on kat sıkılaştırıp yineler.

| Durum | Büyüklük | Elle | Simulink |
|---|---|---|---|
| A | duruş anı (s) | 9.308 | 9.30828 |
| B | varış anı (s) | 7.746 | 7.74621 |
| B | varış hızı (m/s) | 17.29 | 17.28593 |
| C | duruş anı (s) | 10.641 | 10.64131 |
| C | itki (g) | 1.735 | 1.73495 |

Durum C'nin son 1 mm'sinde $v^2/(2y)$ oranı 0/0'a yaklaşır ve itki sayısal olarak oynar; hız o anda en çok 0.12 m/s dolayındadır, sonuç değişmez. Ayrıntılı tablolar: [simulink/sonuc.md](simulink/sonuc.md)

## 4. Sınırlar

- Uyuşma, denklemlerin doğru çözüldüğünü gösterir; gerçek aracı anlattıklarını göstermez.
- 1.7g örnek bir seçimdir. Geri besleme yasası en basit seçenektir, herhangi bir aracın kullandığı yöntem olduğu söylenmez.
- En büyük itki ivmesi $A$ sabit alınmıştır. En büyük itki sabitse yakıt harcandıkça $A$ artar (bu örnekte iniş sonunda yaklaşık %5); bu etki harekete katılmamıştır; [engine-response](../engine-response) çalışmasında incelenir.
- Motor komuta anında uyar sayılmıştır, gerçek motorun tepki süresi vardır. Yanan motorun itkisi bu çözümlerde 1.7g'nin altına inmez; tepki süresi ve en düşük itki sınırı da aynı çalışmadadır.
- Yalnız ateşleme gecikmesi incelendi; rüzgar yoktur. İtki eksiği ve ölçüm hatası [engine-response](../engine-response) çalışmasındadır.

## Çalıştırma

```
python solve.py                      # kapalı çözümü ayrı sayısal çözümle ve sonuc.md ile karşılaştırır
cd simulink
matlab -batch "kos_ve_sina"          # MATLAB R2026b, Simulink
```

---

**English.** A drag-free vertical landing with maximum thrust acceleration 2g, solved by hand and in Simulink, from 400 m at 60 m/s with $g = 9.81$ m/s². Igniting 0.1 s late in the minimum-propellant landing gives a 17.29 m/s arrival, and no controller can recover it because the engine is already at full thrust. Planning the burn at 1.7g with the feedback law $u = \min(v^2/(2y) + g, 2g)$ absorbs delays up to 0.713 s, at a cost of at most 1.57 s and 0.58 t of propellant for an example mass of 126 t and exhaust velocity of 3210 m/s.
