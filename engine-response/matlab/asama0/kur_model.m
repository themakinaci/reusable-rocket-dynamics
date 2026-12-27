function kur_model()
%KUR_MODEL  Düşey iniş modelini sıfırdan kurar ve dusey_inis.slx olarak kaydeder.
%   Durumlar: y (yükseklik, m), v (aşağı yönlü hız, m/s)
%   Denklemler: v' = g - u,  y' = -v,  0 <= u <= A
%   Değişkenler model çalışma alanındadır; varsayılan değerler Durum A'dır.

m = 'dusey_inis';
if bdIsLoaded(m), close_system(m, 0); end
u = warning('off', 'all');   % eski dusey_inis.slx klasördeyken çıkan ad uyarısı
new_system(m);
warning(u);
load_system('simulink');

% --- Değişkenler (Durum A) ---
w = get_param(m, 'ModelWorkspace');
assignin(w, 'g', 9.81);
assignin(w, 'A', 2*9.81);
assignin(w, 'y0', 400);
assignin(w, 'v0', 60);
assignin(w, 'h_ates', (60^2 + 2*9.81*400)/(2*2*9.81));
assignin(w, 'gecikme', 0);
assignin(w, 'kip', 1);
assignin(w, 'y_alt', 1e-9);

% --- Çözücü ---
set_param(m, 'SolverType', 'Variable-step', 'Solver', 'ode45', ...
    'StopTime', '30', 'RelTol', '1e-8', 'AbsTol', '1e-10', 'MaxStep', '0.02', ...
    'Refine', '4', 'ZeroCrossControl', 'UseLocalSettings', ...
    'SaveTime', 'on', 'SaveOutput', 'on', 'SaveFormat', 'Dataset', ...
    'ReturnWorkspaceOutputs', 'on');

% --- Üst düzey: soldan sağa ateşleme -> itki -> ivme -> hız -> yükseklik ---
alt(m, 'Ateşleme Mantığı', [130 85 250 145], ...
    'Yükseklik eşiğini ve gecikmeyi izler; ateşleme işaretini (0/1) üretir.');
alt(m, 'İtki Yasası', [330 80 450 230], ...
    'Seçilen kipe göre itki ivmesi u değerini hesaplar.');
alt(m, 'Durdurma', [330 280 450 340], ...
    'v ya da y sıfırlanınca benzetimi durdurur.');

ekle(m, 'Constant', 'Yerçekimi g', [420 20 460 50], ...
    'Yerçekimi ivmesi, 9.81 m/s^2.', 'Value', 'g');
ekle(m, 'Sum', 'İvme Toplamı', [530 75 550 145], ...
    'v'' = g - u işlemini yapar.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(m, 'Integrator', 'Hız', [600 90 640 130], ...
    'v'' değerini v''ye integre eder; başlangıç değeri v0.', 'InitialCondition', 'v0');
ekle(m, 'Gain', 'Aşağı Yön İşareti', [710 90 750 130], ...
    'y'' = -v eşitliğindeki eksi işaretini verir.', 'Gain', '-1');
ekle(m, 'Integrator', 'Yükseklik', [820 90 860 130], ...
    'y'' değerini y''ye integre eder; başlangıç değeri y0.', 'InitialCondition', 'y0');

git(m, 'v Gönder', 'v', [710 165 750 185], 'v işaretini From bloklarına taşır.');
git(m, 'y Gönder', 'y', [930 165 970 185], 'y işaretini From bloklarına taşır.');
gel(m, 'y Al 1', 'y', [40 105 80 125], 'Ateşleme mantığına y verir.');
gel(m, 'v Al 1', 'v', [240 170 280 190], 'İtki yasasına v verir.');
gel(m, 'y Al 2', 'y', [240 205 280 225], 'İtki yasasına y verir.');
gel(m, 'v Al 2', 'v', [240 285 280 305], 'Durdurmaya v verir.');
gel(m, 'y Al 3', 'y', [240 320 280 340], 'Durdurmaya y verir.');

ekle(m, 'Outport', 'y Çıkışı', [930 103 960 117], 'Yükseklik kaydı (m).');
ekle(m, 'Outport', 'v Çıkışı', [820 208 850 222], 'Hız kaydı (m/s).');
ekle(m, 'Outport', 'u Çıkışı', [600 208 630 222], 'İtki ivmesi kaydı (m/s^2).');
ekle(m, 'Outport', 'Ateş Çıkışı', [330 28 360 42], 'Ateşleme işareti kaydı (0/1).');

% --- Alt sistem: Ateşleme Mantığı ---
s = [m '/Ateşleme Mantığı'];
ekle(s, 'Inport', 'y', [30 43 60 57], 'Yükseklik girişi.');
ekle(s, 'Constant', 'Ateşleme Yüksekliği', [30 90 80 120], ...
    'Ateşleme eşiği h_b ya da h_alfa (m).', 'Value', 'h_ates');
ekle(s, 'RelationalOperator', 'Eşik Altında mı', [150 40 190 90], ...
    'y <= h_ates koşulunu sınar; geçiş anı olay algılamayla bulunur.', ...
    'Operator', '<=', 'ZeroCross', 'on');
ekle(s, 'DataTypeConversion', 'Sayıya Çevir', [250 102 300 128], ...
    'Mantıksal işareti sayaç için 0/1 sayısına çevirir.', 'OutDataTypeStr', 'double');
ekle(s, 'Integrator', 'Gecikme Sayacı', [350 95 390 135], ...
    'Eşik geçildikten sonra geçen süreyi ölçer (s).', 'InitialCondition', '0');
ekle(s, 'Constant', 'Gecikme Süresi', [350 170 390 200], ...
    'Ateşleme gecikmesi (s).', 'Value', 'gecikme');
ekle(s, 'RelationalOperator', 'Süre Doldu mu', [460 100 500 150], ...
    'Sayaç >= gecikme koşulunu sınar; geçiş anı olay algılamayla bulunur.', ...
    'Operator', '>=', 'ZeroCross', 'on');
ekle(s, 'Logic', 'Ateşleme Kararı', [570 45 610 95], ...
    'Eşik geçildi VE süre doldu ise ateşler.', 'Operator', 'AND');
ekle(s, 'Outport', 'Ateş', [670 63 700 77], 'Ateşleme işareti çıkışı.');
bagla(s, {'y/1','Eşik Altında mı/1'; 'Ateşleme Yüksekliği/1','Eşik Altında mı/2'
    'Eşik Altında mı/1','Ateşleme Kararı/1'; 'Eşik Altında mı/1','Sayıya Çevir/1'
    'Sayıya Çevir/1','Gecikme Sayacı/1'; 'Gecikme Sayacı/1','Süre Doldu mu/1'
    'Gecikme Süresi/1','Süre Doldu mu/2'; 'Süre Doldu mu/1','Ateşleme Kararı/2'
    'Ateşleme Kararı/1','Ateş/1'});

% --- Alt sistem: İtki Yasası ---
s = [m '/İtki Yasası'];
ekle(s, 'Inport', 'Ateş', [600 163 630 177], 'Ateşleme işareti girişi.');
ekle(s, 'Inport', 'v', [30 193 60 207], 'Hız girişi.');
ekle(s, 'Inport', 'y', [30 263 60 277], 'Yükseklik girişi.');
ekle(s, 'Math', 'Hız Karesi', [130 185 170 215], 'v^2 hesaplar.', 'Operator', 'square');
ekle(s, 'Constant', 'Yükseklik Alt Sınırı', [30 310 70 340], ...
    'Sıfıra bölmeyi önleyen alt sınır, 1e-9 m.', 'Value', 'y_alt');
ekle(s, 'MinMax', 'Sıfıra Bölme Koruması', [130 262 170 308], ...
    'max(y, y_alt) alır; yalnızca yere değme anında etkilidir.', ...
    'Function', 'max', 'Inputs', '2');
ekle(s, 'Gain', 'İki Kat', [220 270 260 300], '2y hesaplar.', 'Gain', '2');
ekle(s, 'Product', 'Gereken Yavaşlama', [310 190 350 240], ...
    'v^2/(2y): kalan yolda durmak için gereken net yavaşlama.', 'Inputs', '*/');
ekle(s, 'Constant', 'Ağırlık Karşılığı', [310 280 350 310], ...
    'Yerçekimini dengeleyen g terimi.', 'Value', 'g');
ekle(s, 'Sum', 'Geri Besleme İtkisi', [400 205 420 265], ...
    'v^2/(2y) + g toplamını verir.', 'Inputs', '++', 'IconShape', 'rectangular');
ekle(s, 'Constant', 'En Büyük İtki', [310 80 350 110], ...
    'Tam itki ivmesi A = 2g.', 'Value', 'A');
ekle(s, 'MinMax', 'İtki Sınırı', [470 192 510 238], ...
    'min(v^2/(2y) + g, A): itkiyi A ile sınırlar.', 'Function', 'min', 'Inputs', '2');
ekle(s, 'Constant', 'Kontrol Kipi', [470 125 510 155], ...
    '1: tam itki (Durum A, B); 2: geri besleme (Durum C).', 'Value', 'kip');
ekle(s, 'Switch', 'Kip Seçici', [560 80 600 145], ...
    'Kip 2 ise geri besleme itkisini, değilse tam itkiyi geçirir.', ...
    'Criteria', 'u2 >= Threshold', 'Threshold', '1.5');
ekle(s, 'Constant', 'İtki Yok', [600 205 640 235], 'Serbest düşüşte u = 0.', 'Value', '0');
ekle(s, 'Switch', 'İtki Anahtarı', [710 100 750 240], ...
    'Ateşleme varsa seçilen itkiyi, yoksa sıfırı geçirir.', 'Criteria', 'u2 ~= 0');
ekle(s, 'Outport', 'u', [810 163 840 177], 'İtki ivmesi çıkışı.');
% Kip Seçici: 1. giriş geri besleme (üst), 3. giriş tam itki (alt)
yer(s, 'En Büyük İtki', [310 125 350 155]);
yer(s, 'Kontrol Kipi', [470 60 510 90]);
bagla(s, {'v/1','Hız Karesi/1'; 'y/1','Sıfıra Bölme Koruması/1'
    'Yükseklik Alt Sınırı/1','Sıfıra Bölme Koruması/2'
    'Sıfıra Bölme Koruması/1','İki Kat/1'
    'Hız Karesi/1','Gereken Yavaşlama/1'; 'İki Kat/1','Gereken Yavaşlama/2'
    'Gereken Yavaşlama/1','Geri Besleme İtkisi/1'
    'Ağırlık Karşılığı/1','Geri Besleme İtkisi/2'
    'Geri Besleme İtkisi/1','İtki Sınırı/2'; 'En Büyük İtki/1','İtki Sınırı/1'
    'İtki Sınırı/1','Kip Seçici/1'; 'Kontrol Kipi/1','Kip Seçici/2'
    'En Büyük İtki/1','Kip Seçici/3'
    'Kip Seçici/1','İtki Anahtarı/1'; 'Ateş/1','İtki Anahtarı/2'
    'İtki Yok/1','İtki Anahtarı/3'; 'İtki Anahtarı/1','u/1'});

% --- Alt sistem: Durdurma ---
s = [m '/Durdurma'];
ekle(s, 'Inport', 'v', [30 43 60 57], 'Hız girişi.');
ekle(s, 'Inport', 'y', [30 133 60 147], 'Yükseklik girişi.');
ekle(s, 'Constant', 'Sıfır', [30 85 60 115], 'Karşılaştırma değeri 0.', 'Value', '0');
ekle(s, 'RelationalOperator', 'Hız Sıfırlandı mı', [150 40 190 80], ...
    'v <= 0 anını olay algılamayla bulur.', 'Operator', '<=', 'ZeroCross', 'on');
ekle(s, 'RelationalOperator', 'Yere Değdi mi', [150 130 190 170], ...
    'y <= 0 anını olay algılamayla bulur.', 'Operator', '<=', 'ZeroCross', 'on');
ekle(s, 'Logic', 'Biri Yeter', [260 80 300 130], ...
    'İki koşuldan biri sağlanınca 1 verir.', 'Operator', 'OR');
ekle(s, 'Stop', 'Benzetimi Durdur', [360 87 396 123], 'Girişi 1 olunca benzetimi bitirir.');
bagla(s, {'v/1','Hız Sıfırlandı mı/1'; 'Sıfır/1','Hız Sıfırlandı mı/2'
    'y/1','Yere Değdi mi/1'; 'Sıfır/1','Yere Değdi mi/2'
    'Hız Sıfırlandı mı/1','Biri Yeter/1'; 'Yere Değdi mi/1','Biri Yeter/2'
    'Biri Yeter/1','Benzetimi Durdur/1'});

% --- Üst düzey bağlantılar ---
% İtki yasasını besleyen From blokları kapıların tam karşısına: çizgiler kesişmez
ph = get_param([m '/İtki Yasası'], 'PortHandles');
al = {'v Al 1', 'y Al 2'};
for i = 1:2
    k = get_param(ph.Inport(i+1), 'Position');
    yer(m, al{i}, [240 k(2)-10 280 k(2)+10]);
end
bagla(m, {'y Al 1/1','Ateşleme Mantığı/1'; 'Ateşleme Mantığı/1','İtki Yasası/1'
    'v Al 1/1','İtki Yasası/2'; 'y Al 2/1','İtki Yasası/3'
    'v Al 2/1','Durdurma/1'; 'y Al 3/1','Durdurma/2'
    'Yerçekimi g/1','İvme Toplamı/1'; 'İtki Yasası/1','İvme Toplamı/2'
    'İvme Toplamı/1','Hız/1'; 'Hız/1','Aşağı Yön İşareti/1'
    'Aşağı Yön İşareti/1','Yükseklik/1'; 'Yükseklik/1','y Çıkışı/1'
    'Yükseklik/1','y Gönder/1'; 'Hız/1','v Gönder/1'; 'Hız/1','v Çıkışı/1'
    'İtki Yasası/1','u Çıkışı/1'; 'Ateşleme Mantığı/1','Ateş Çıkışı/1'});

save_system(m, fullfile(fileparts(mfilename('fullpath')), [m '.slx']));
fprintf('Model kuruldu: %s.slx\n', m);
end

% ---------------- yardımcılar ----------------
function ekle(s, tur, ad, konum, aciklama, varargin)
add_block(['built-in/' tur], [s '/' ad], 'Position', konum, ...
    'Description', aciklama, 'ShowName', 'on', varargin{:});
end
function alt(s, ad, konum, aciklama)
ekle(s, 'SubSystem', ad, konum, aciklama);
end
function git(s, ad, etiket, konum, aciklama)
ekle(s, 'Goto', ad, konum, aciklama, 'GotoTag', etiket);
end
function gel(s, ad, etiket, konum, aciklama)
ekle(s, 'From', ad, konum, aciklama, 'GotoTag', etiket);
end
function yer(s, ad, konum)
set_param([s '/' ad], 'Position', konum);
end
function bagla(s, cift)
for i = 1:size(cift, 1)
    add_line(s, cift{i,1}, cift{i,2}, 'autorouting', 'smart');
end
end
