# reusable-rocket-dynamics

Yeniden kullanılabilir roketlerin iniş dinamiği: analitik çözüm ve ispat, yayımlanmış görüntü kayıtlarından ölçüm, sayısal modeller. Her çalışma kendi klasöründedir; türetmeler, varsayımlar, ölçüm hataları ve sonuçların geçerlilik sınırları o klasörün `README.md` dosyasındadır.

Bağımsız bir çalışmadır, SpaceX ile bağı yoktur. Hakem denetiminden geçmemiştir.

[![Kule kollarıyla yakalama](tower-catch/output/tower-catch.png)](tower-catch)

## Çalışmalar

| Çalışma | Konu | Araçlar |
|---|---|---|
| [Starship üst kademesinin kule kollarıyla yakalanması: iniş dinamiği ve kol yükü](tower-catch) | En az yakıtlı iniş, dönüş, motor arızası, kollarla temas; Flight 16 görüntü kaydından ölçüm | Python, Lean 4 |

**Başlıca sonuçlar**
- Hava direnci ihmal edilen düşey inişte, başlangıç koşulları aynıysa yakıt yalnız iniş süresine bağlıdır. En az yakıtlı çözüm serbest düşüş ve ardından tam itkidir; hata payı içermez.
- İki motorlu fren evresinde ölçülen kuvvet/ağırlık oranı 1.28'dir [1.23–1.34].
- Motorlar kapandıktan sonra ölçülen en büyük kol kuvveti/ağırlık oranı, yaklaşık 0.3 s'lik pencerede 1.23'tür [1.17–1.33].
- Geminin kütlesi, harcadığı yakıt ve kolların sertliği bu kayıttan belirlenemez.

## Planlanan

- Dönüş, iniş ve temasın altı serbestlik dereceli tek modelde birleştirilmesi, bağımsız ikinci bir çözücüyle sınanması.
- Ölçekli deneyler.

## Kurulum

```
pip install -r requirements.txt
cd tower-catch
python solve.py
```

`solve.py` kayıtlı sonuçları çizer ve formülleri denetler; uzun hesaplar `sim/` altındadır. Çizim düzeni ortaktır (`common/style.py`). Her commit'te GitHub Actions `solve.py` dosyalarını çalıştırır; Lean klasörü değiştiğinde ispatlar derlenir ve `sorry` bulunmadığı denetlenir.

## Lisans

Kod [MIT](LICENSE), metinler, görseller, animasyonlar ve veriler [CC BY 4.0](LICENSE-CONTENT.md) lisanslıdır. Koşul atıftır: *themakinaci, reusable-rocket-dynamics, github.com/themakinaci/reusable-rocket-dynamics*. Görüntü kayıtları sahiplerine aittir ve depoda yoktur.

---

**English.** Landing dynamics of reusable rockets: analytical solutions and proofs, measurements from published footage, and numerical models. The first study covers the tower catch of the Starship upper stage on Flight 16: the minimum-propellant landing, the flip, engine failure and arm contact, with 23 theorems proved in Lean 4. Documentation is in Turkish with English summaries. Independent work, not affiliated with SpaceX and not peer reviewed. License: code MIT, other content CC BY 4.0 (attribution: themakinaci, reusable-rocket-dynamics).
