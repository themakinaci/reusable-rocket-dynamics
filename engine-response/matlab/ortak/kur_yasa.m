function kur_yasa(s, tur)
%KUR_YASA  İtki Yasası alt sisteminin içi.
%   'ivme' : u = min(v^2/(2y)+g, A) ya da A            (Aşama 1)
%   'itki' : T = min(m(v^2/(2y)+g), T_enb) ya da T_enb (Aşama 2)
%   'enaz' : u = max(min(v^2/(2y)+g, A), u_enaz)       (Aşama 3)
%   'olcum': T = m(v^2/(2y)+g), 0 ile T_enb arasında   (Aşama 4)
kutle = any(strcmp(tur, {'itki', 'olcum'}));
kipli = any(strcmp(tur, {'ivme', 'itki'}));
ekle(s, 'Inport', 'Ateş', [830 163 860 177], 'Ateşleme işareti.');
ekle(s, 'Inport', 'v', [30 193 60 207], 'Hız girişi (m/s).');
ekle(s, 'Inport', 'y', [30 263 60 277], 'Yükseklik girişi (m).');
ekle(s, 'Math', 'Hız Karesi', [130 185 170 215], 'v^2 hesaplar.', 'Operator', 'square');
ekle(s, 'Constant', 'Yükseklik Alt Sınırı', [30 310 70 340], 'Bölende y için alt sınır (m).', 'Value', 'y_alt');
ekle(s, 'MinMax', 'Sıfıra Bölme Koruması', [130 262 170 308], 'max(y, y_alt).', 'Function', 'max', 'Inputs', '2');
ekle(s, 'Gain', 'İki Kat', [220 270 260 300], '2y hesaplar.', 'Gain', '2');
ekle(s, 'Product', 'Gereken Yavaşlama', [310 190 350 240], 'v^2/(2y).', 'Inputs', '*/');
ekle(s, 'Constant', 'Ağırlık Karşılığı', [310 280 350 310], 'g terimi.', 'Value', 'g');
ekle(s, 'Sum', 'Geri Besleme', [400 205 420 265], 'v^2/(2y) + g.', 'Inputs', '++', 'IconShape', 'rectangular');
bagla(s, {'v/1','Hız Karesi/1'; 'y/1','Sıfıra Bölme Koruması/1'
    'Yükseklik Alt Sınırı/1','Sıfıra Bölme Koruması/2'; 'Sıfıra Bölme Koruması/1','İki Kat/1'
    'Hız Karesi/1','Gereken Yavaşlama/1'; 'İki Kat/1','Gereken Yavaşlama/2'
    'Gereken Yavaşlama/1','Geri Besleme/1'; 'Ağırlık Karşılığı/1','Geri Besleme/2'});
son = 'Geri Besleme/1';
if kutle
    ekle(s, 'Inport', 'm', [400 313 430 327], 'Kütle girişi (t).');
    ekle(s, 'Product', 'Kütle ile Çarp', [470 215 510 265], 'İvmeyi itkiye çevirir: m u.', 'Inputs', '**');
    bagla(s, {son,'Kütle ile Çarp/1'; 'm/1','Kütle ile Çarp/2'});
    son = 'Kütle ile Çarp/1';
end
if strcmp(tur, 'olcum')
    ekle(s, 'Saturate', 'İtki Sınırı', [580 225 620 255], 'Komutu 0 ile T_enb arasında tutar.', ...
        'UpperLimit', 'T_enb', 'LowerLimit', '0');
    bagla(s, {son,'İtki Sınırı/1'});  son = 'İtki Sınırı/1';
else
    ust = 'A';  if kutle, ust = 'T_enb'; end
    ekle(s, 'Constant', 'En Büyük İtki', [470 125 510 155], 'Tam itki değeri.', 'Value', ust);
    ekle(s, 'MinMax', 'İtki Sınırı', [580 192 620 238], 'Komutu tam itki ile sınırlar.', 'Function', 'min', 'Inputs', '2');
    bagla(s, {'En Büyük İtki/1','İtki Sınırı/1'; son,'İtki Sınırı/2'});  son = 'İtki Sınırı/1';
end
if strcmp(tur, 'enaz')
    ekle(s, 'Constant', 'En Düşük İtki', [580 290 620 320], 'Yanan motorun en düşük itkisi.', 'Value', 'u_enaz');
    ekle(s, 'MinMax', 'Alt Sınır', [690 197 730 243], 'max(komut, u_enaz).', 'Function', 'max', 'Inputs', '2');
    bagla(s, {son,'Alt Sınır/1'; 'En Düşük İtki/1','Alt Sınır/2'});  son = 'Alt Sınır/1';
end
if kipli
    ekle(s, 'Constant', 'Kontrol Kipi', [580 60 620 90], '1: tam itki, 2: geri besleme.', 'Value', 'kip');
    ekle(s, 'Switch', 'Kip Seçici', [710 80 750 145], 'Kip 2 ise geri besleme, değilse tam itki.', ...
        'Criteria', 'u2 >= Threshold', 'Threshold', '1.5');
    bagla(s, {son,'Kip Seçici/1'; 'Kontrol Kipi/1','Kip Seçici/2'; 'En Büyük İtki/1','Kip Seçici/3'});
    son = 'Kip Seçici/1';
end
ekle(s, 'Constant', 'İtki Yok', [830 205 870 235], 'Ateşlemeden önce komut 0.', 'Value', '0');
ekle(s, 'Switch', 'İtki Anahtarı', [940 100 980 240], 'Ateşleme varsa komutu, yoksa sıfırı geçirir.', 'Criteria', 'u2 ~= 0');
ekle(s, 'Outport', 'Komut', [1040 163 1070 177], 'İtki komutu.');
bagla(s, {son,'İtki Anahtarı/1'; 'Ateş/1','İtki Anahtarı/2'; 'İtki Yok/1','İtki Anahtarı/3'
    'İtki Anahtarı/1','Komut/1'});
end
