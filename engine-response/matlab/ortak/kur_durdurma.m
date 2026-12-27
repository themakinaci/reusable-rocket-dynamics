function kur_durdurma(s)
%KUR_DURDURMA  v <= 0 ya da y <= 0 olunca benzetimi durduran alt sistemin içi.
ekle(s, 'Inport', 'v', [30 43 60 57], 'Hız girişi (m/s).');
ekle(s, 'Inport', 'y', [30 133 60 147], 'Yükseklik girişi (m).');
ekle(s, 'Constant', 'Sıfır', [30 85 60 115], 'Karşılaştırma değeri 0.', 'Value', '0');
ekle(s, 'RelationalOperator', 'Hız Sıfırlandı mı', [150 40 190 80], ...
    'v <= 0 anını olay algılamayla bulur.', 'Operator', '<=', 'ZeroCross', 'on');
ekle(s, 'RelationalOperator', 'Yere Değdi mi', [150 130 190 170], ...
    'y <= 0 anını olay algılamayla bulur.', 'Operator', '<=', 'ZeroCross', 'on');
ekle(s, 'Logic', 'Biri Yeter', [260 80 300 130], 'İki koşuldan biri yeter.', 'Operator', 'OR');
ekle(s, 'Stop', 'Benzetimi Durdur', [360 87 396 123], 'Girişi 1 olunca benzetimi bitirir.');
bagla(s, {'v/1','Hız Sıfırlandı mı/1'; 'Sıfır/1','Hız Sıfırlandı mı/2'
    'y/1','Yere Değdi mi/1'; 'Sıfır/1','Yere Değdi mi/2'
    'Hız Sıfırlandı mı/1','Biri Yeter/1'; 'Yere Değdi mi/1','Biri Yeter/2'
    'Biri Yeter/1','Benzetimi Durdur/1'});
end
