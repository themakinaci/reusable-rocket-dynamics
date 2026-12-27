function kur_atesleme(s, ornekli)
%KUR_ATESLEME  Ateşleme Mantığı alt sisteminin içi. ornekli = true ise karar
%   örnekleme anlarında verilir ve mandallanır (Aşama 4).
if nargin < 2, ornekli = false; end
ekle(s, 'Inport', 'y', [30 43 60 57], 'Yükseklik girişi (m).');
ekle(s, 'Constant', 'Ateşleme Yüksekliği', [30 90 80 120], 'Ateşleme eşiği (m).', 'Value', 'h_ates');
ekle(s, 'RelationalOperator', 'Eşik Altında mı', [150 40 190 90], ...
    'y <= h_ates koşulunu sınar.', 'Operator', '<=', 'ZeroCross', 'on');
bagla(s, {'y/1','Eşik Altında mı/1'; 'Ateşleme Yüksekliği/1','Eşik Altında mı/2'});
esik = 'Eşik Altında mı/1';  dx = 0;
if ornekli
    dx = 130;
    ekle(s, 'Logic', 'Mandal', [260 40 300 90], 'Eşik bir kez geçilince 1''de kalır.', 'Operator', 'OR');
    ekle(s, 'UnitDelay', 'Önceki Karar', [260 -20 300 10], 'Bir önceki örnekteki karar.', ...
        'InitialCondition', 'false', 'SampleTime', 'Ts', 'Orientation', 'left');
    bagla(s, {esik,'Mandal/2'; 'Mandal/1','Önceki Karar/1'; 'Önceki Karar/1','Mandal/1'});
    esik = 'Mandal/1';
end
ekle(s, 'DataTypeConversion', 'Sayıya Çevir', [250 102 300 128]+[dx 0 dx 0], ...
    'Mantıksal işareti 0/1 sayısına çevirir.', 'OutDataTypeStr', 'double');
ekle(s, 'Integrator', 'Gecikme Sayacı', [350 95 390 135]+[dx 0 dx 0], ...
    'Eşikten sonra geçen süre (s).', 'InitialCondition', '0');
ekle(s, 'Constant', 'Gecikme Süresi', [350 170 390 200]+[dx 0 dx 0], 'Ateşleme gecikmesi (s).', 'Value', 'gecikme');
ekle(s, 'RelationalOperator', 'Süre Doldu mu', [460 100 500 150]+[dx 0 dx 0], ...
    'Sayaç >= gecikme koşulunu sınar.', 'Operator', '>=', 'ZeroCross', 'on');
ekle(s, 'Logic', 'Ateşleme Kararı', [570 45 610 95]+[dx 0 dx 0], 'Eşik geçildi VE süre doldu.', 'Operator', 'AND');
ekle(s, 'Outport', 'Ateş', [670 63 700 77]+[dx 0 dx 0], 'Ateşleme işareti (0/1).');
bagla(s, {esik,'Ateşleme Kararı/1'; esik,'Sayıya Çevir/1'
    'Sayıya Çevir/1','Gecikme Sayacı/1'; 'Gecikme Sayacı/1','Süre Doldu mu/1'
    'Gecikme Süresi/1','Süre Doldu mu/2'; 'Süre Doldu mu/1','Ateşleme Kararı/2'
    'Ateşleme Kararı/1','Ateş/1'});
end
