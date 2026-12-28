function kur_duzlem5(kok, m, p)
%KUR_DUZLEM5  kur_duzlem.m'nin kopyası: plan bloğu xb, vb, t_x ile.
% Düzlemsel iniş modelini (Aşama 3 ve 4) kurar ve kok klasörüne kaydeder.
%   Konum ve hız iki bileşenli işarettir: [x; y], [vx; vy].
if bdIsLoaded(m), close_system(m, 0); end
u = warning('off', 'all');  new_system(m);  warning(u);
w = get_param(m, 'ModelWorkspace');
for a = fieldnames(p)', if isnumeric(p.(a{1})), assignin(w, a{1}, p.(a{1})); end, end
set_param(m, 'SolverType', 'Variable-step', 'Solver', 'ode45', 'StopTime', 'son', 'RelTol', '1e-9', 'AbsTol', '1e-11', ...
    'MaxStep', num2str(p.adim), 'Refine', '1', 'ZeroCrossControl', 'UseLocalSettings', 'ZeroCrossAlgorithm', 'Adaptive', ...
    'SaveTime', 'on', 'SaveOutput', 'on', 'SaveFormat', 'Dataset', 'ReturnWorkspaceOutputs', 'on', 'LimitDataPoints', 'off');
ekle(m, 'Clock', 'Zaman', [30 95 60 125], 'Benzetim zamanı; sıfırı h_a''ya varış anıdır (s).');
ekle(m, 'SubSystem', 'Plan', [130 40 250 180], 'Planlanan konum, hız ve ivme.');                         kur_plan([m '/Plan']);
ekle(m, 'SubSystem', 'Olay Mantığı', [130 250 250 390], 'Ateşleme, arıza ve yedek motor anları.');         kur_olay([m '/Olay Mantığı']);
ekle(m, 'SubSystem', 'Denetleyici', [400 40 540 390], 'İtki ve açı komutunu hesaplar.');                  kur_denet([m '/Denetleyici']);
ekle(m, 'SubSystem', 'Motorlar', [660 40 790 260], 'Çalışan motorların ve yedeğin itkisi.');               kur_motorlar([m '/Motorlar']);
ekle(m, 'SubSystem', 'Gövde', [900 100 1030 330], 'Yönelim ve öteleme hareketi.');                        kur_govde([m '/Gövde']);
ekle(m, 'SubSystem', 'Bitiş', [1180 380 1290 440], 'y sıfırlanınca benzetimi durdurur.');                  kur_bitis([m '/Bitiş']);
bagla(m, {'Zaman/1','Plan/1'; 'Zaman/1','Olay Mantığı/1'; 'Plan/1','Denetleyici/1'; 'Plan/2','Denetleyici/2'; 'Plan/3','Denetleyici/3'
    'Olay Mantığı/1','Denetleyici/4'; 'Olay Mantığı/2','Denetleyici/5'
    'Denetleyici/1','Motorlar/1'; 'Motorlar/1','Gövde/1'; 'Denetleyici/2','Gövde/2'});
et = {'konum','hiz'};
for i = 1:2
    al_blogu(m, [et{i} ' Al'], et{i}, 'Denetleyici', 5+i, 'Geri besleme işareti.');
end
al_blogu(m, 'n Al', 'n', 'Motorlar', 2, 'Çalışan motor sayısı.');
al_blogu(m, 'arıza Al', 'ariza', 'Motorlar', 3, 'Arıza işareti (0/1).');
al_blogu(m, 'yedek Al', 'yedek', 'Motorlar', 4, 'Yedek motor işareti (0/1).');
al_blogu(m, 'konum Al 2', 'konum', 'Bitiş', 1, 'Konum işareti.');
gt = {'Olay Mantığı/2','n'; 'Olay Mantığı/3','ariza'; 'Olay Mantığı/4','yedek'};
for i = 1:3
    ekle(m, 'Goto', [gt{i,2} ' Gönder'], [290 400+35*i 340 420+35*i], 'İşareti From bloklarına taşır.', 'GotoTag', gt{i,2});
    add_line(m, gt{i,1}, [gt{i,2} ' Gönder/1'], 'autorouting', 'smart');
end
for i = 1:2
    ekle(m, 'Goto', [et{i} ' Gönder'], [1180 60+110*i 1230 80+110*i], 'İşareti From bloklarına taşır.', 'GotoTag', et{i});
    add_line(m, sprintf('Gövde/%d', i), [et{i} ' Gönder/1'], 'autorouting', 'smart');
end
ck = {'Gövde/1','konum Çıkışı'; 'Gövde/2','hız Çıkışı'; 'Gövde/3','açı Çıkışı'; 'Motorlar/1','itki Çıkışı'; 'Olay Mantığı/2','n Çıkışı'};
kn = [1180 128 1210 142; 1180 218 1210 232; 1180 338 1210 352; 900 38 930 52; 290 393 320 407];
for i = 1:5
    ekle(m, 'Outport', ck{i,2}, kn(i,:), 'Kayıt.');  add_line(m, ck{i,1}, [ck{i,2} '/1'], 'autorouting', 'smart');
end
save_system(m, fullfile(kok, [m '.slx']));
end

function kur_plan(s)
ekle(s, 'Inport', 't', [30 143 60 157], 'Zaman (s).');
ekle(s, 'Gain', 'Boyutsuz Zaman', [110 60 160 90], 't/t_x.', 'Gain', '1/t_x');
ekle(s, 'Constant', 'Bir', [110 110 160 130], 'Üst sınır.', 'Value', '1');
ekle(s, 'MinMax', 'Planda Kal', [200 60 240 110], 's = min(t/t_p, 1).', 'Function', 'min', 'Inputs', '2');
bagla(s, {'t/1','Boyutsuz Zaman/1'; 'Boyutsuz Zaman/1','Planda Kal/1'; 'Bir/1','Planda Kal/2'});
f = {'x plan', 'xb*(1-10*u^3+15*u^4-6*u^5)+vb*t_x*(u-6*u^3+8*u^4-3*u^5)', 's'; 'vx plan', 'xb/t_x*(-30*u^2+60*u^3-30*u^4)+vb*(1-18*u^2+32*u^3-15*u^4)', 's'; 'ax plan', 'xb/t_x^2*(-60*u+180*u^2-120*u^3)+vb/t_x*(-36*u+96*u^2-60*u^3)', 's'
     'y yavaşlama', 'h_a-v_a*u+a_d*u^2/2', 't'; 'y son', '0.5-0.5*(u-t_p)', 't'; 'vy yavaşlama', '-v_a+a_d*u', 't'};
for i = 1:6
    ekle(s, 'Fcn', f{i,1}, [310 -10+50*i 500 20+50*i], 'Plan ifadesi.', 'Expr', f{i,2});
    if f{i,3} == 's', k = 'Planda Kal/1'; else, k = 't/1'; end
    bagla(s, {k, [f{i,1} '/1']});
end
ekle(s, 'Constant', 'vy son', [410 345 500 365], 'Son evrede düşey hız (m/s).', 'Value', '-0.5');
ekle(s, 'Constant', 'ay yavaşlama', [410 385 500 405], 'Yavaşlama (m/s^2).', 'Value', 'a_d');
ekle(s, 'Constant', 'ay son', [410 425 500 445], 'Son evrede ivme 0.', 'Value', '0');
sw = {'y Seç','y son','y yavaşlama','x plan','konum plan'; 'vy Seç','vy son','vy yavaşlama','vx plan','hız plan'; 'ay Seç','ay son','ay yavaşlama','ax plan','ivme plan'};
for i = 1:3
    y0 = 60 + 150*(i-1);
    ekle(s, 'Switch', sw{i,1}, [600 y0+30 640 y0+100], 't >= t_p ise son evre.', 'Criteria', 'u2 >= Threshold', 'Threshold', 't_p');
    ekle(s, 'Mux', ['Birleştir ' num2str(i)], [710 y0 715 y0+90], '[x; y] işareti.', 'Inputs', '2');
    ekle(s, 'Outport', sw{i,5}, [770 y0+38 800 y0+52], 'Plan işareti [x; y].');
    bagla(s, {[sw{i,2} '/1'],[sw{i,1} '/1']; 't/1',[sw{i,1} '/2']; [sw{i,3} '/1'],[sw{i,1} '/3']
        [sw{i,4} '/1'],['Birleştir ' num2str(i) '/1']; [sw{i,1} '/1'],['Birleştir ' num2str(i) '/2']; ['Birleştir ' num2str(i) '/1'],[sw{i,5} '/1']});
end
end

function kur_olay(s)
ekle(s, 'Inport', 't', [30 143 60 157], 'Zaman (s).');
a = {'Ateşleme Anı','gecikme','Ateşlendi mi'; 'Arıza Anı','t_a','Arızalandı mı'; 'Yedek Açılma Anı','t_a+d_y','Yedek Açıldı mı'};
for i = 1:3
    y = 40 + 100*(i-1);
    ekle(s, 'Constant', a{i,1}, [110 y+30 190 y+50], 'Olay anı (s).', 'Value', a{i,2});
    ekle(s, 'RelationalOperator', a{i,3}, [250 y 290 y+50], 'Olayı sıfır geçişiyle yakalar.', 'Operator', '>=', 'ZeroCross', 'on');
    ekle(s, 'DataTypeConversion', ['Sayıya Çevir ' num2str(i)], [350 y+10 400 y+40], '0/1 sayısına çevirir.', 'OutDataTypeStr', 'double');
    bagla(s, {'t/1',[a{i,3} '/1']; [a{i,1} '/1'],[a{i,3} '/2']; [a{i,3} '/1'],['Sayıya Çevir ' num2str(i) '/1']});
end
ekle(s, 'Constant', 'Motor Sayısı', [350 350 400 370], 'N.', 'Value', 'N');
ekle(s, 'Sum', 'Çalışan Sayısı', [480 170 500 250], 'N - arıza + yedek.', 'Inputs', '-++', 'IconShape', 'rectangular');
bagla(s, {'Sayıya Çevir 2/1','Çalışan Sayısı/1'; 'Sayıya Çevir 3/1','Çalışan Sayısı/2'; 'Motor Sayısı/1','Çalışan Sayısı/3'});
ck = {'ateş','Sayıya Çevir 1/1',58; 'n','Çalışan Sayısı/1',203; 'arıza','Sayıya Çevir 2/1',128; 'yedek','Sayıya Çevir 3/1',293};
for i = 1:4
    ekle(s, 'Outport', ck{i,1}, [580 ck{i,3} 610 ck{i,3}+14], 'Olay işareti.');  bagla(s, {ck{i,2}, [ck{i,1} '/1']});
end
end

function kur_denet(s)
g = {'konum plan','hız plan','ivme plan','ateş','n','konum','hız'};  y = [103 203 23 560 480 73 173];
for i = 1:7, ekle(s, 'Inport', g{i}, [30 y(i) 60 y(i)+14], 'Denetleyici girişi.'); end
ekle(s, 'Constant', 'Ölçüm Sapması', [20 130 80 150], 'Konum ölçümündeki sabit sapma (m).', 'Value', '[bx; by]');
ekle(s, 'Sum', 'Konum Hatası', [140 70 160 150], 'e = ölçülen konum - plan.', 'Inputs', '+-+', 'IconShape', 'rectangular');
ekle(s, 'Sum', 'Hız Hatası', [140 170 160 220], 'e'' = hız - plan.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(s, 'Gain', 'Kp Kazancı', [330 95 380 125], 'Konum kazancı.', 'Gain', 'Kp');
ekle(s, 'Gain', 'Kd Kazancı', [330 180 380 210], 'Hız kazancı.', 'Gain', 'Kd');
ekle(s, 'Product', 'Durdurma Çarpımı', [210 270 240 310], 'Komut sınırdayken integral durur.', 'Inputs', '**');
ekle(s, 'Integrator', 'Hata Tümlevi', [270 270 300 310], 'Konum hatasının integrali.', 'InitialCondition', '[0; 0]');
ekle(s, 'Gain', 'Ki Kazancı', [330 275 380 305], 'Tümlev kazancı.', 'Gain', 'Ki');
ekle(s, 'Constant', 'Ağırlık Karşılığı', [320 330 390 350], '[0; g].', 'Value', '[0; g]');
ekle(s, 'Sum', 'İstenen Vektör', [450 20 470 350], 'a_plan - Kp e - Kd e'' - Ki I + [0; g].', 'Inputs', '+---+', 'IconShape', 'rectangular');
bagla(s, {'konum/1','Konum Hatası/1'; 'konum plan/1','Konum Hatası/2'; 'Ölçüm Sapması/1','Konum Hatası/3'; 'hız/1','Hız Hatası/1'; 'hız plan/1','Hız Hatası/2'
    'Konum Hatası/1','Kp Kazancı/1'; 'Hız Hatası/1','Kd Kazancı/1'; 'Konum Hatası/1','Durdurma Çarpımı/1'; 'Durdurma Çarpımı/1','Hata Tümlevi/1'; 'Hata Tümlevi/1','Ki Kazancı/1'
    'ivme plan/1','İstenen Vektör/1'; 'Kp Kazancı/1','İstenen Vektör/2'; 'Kd Kazancı/1','İstenen Vektör/3'; 'Ki Kazancı/1','İstenen Vektör/4'; 'Ağırlık Karşılığı/1','İstenen Vektör/5'});
ekle(s, 'Demux', 'Bileşenler', [520 150 525 230], 'Yatay ve düşey bileşen.', 'Outputs', '2');
ekle(s, 'Constant', 'Sıfır', [560 250 590 270], '0.', 'Value', '0');
ekle(s, 'MinMax', 'Düşey Alt Sınır', [620 200 660 250], 'Düşey istek eksiyse 0.', 'Function', 'max', 'Inputs', '2');
ekle(s, 'Trigonometry', 'İstenen Açı', [720 140 760 190], 'atan2(yatay, düşey) (rad).', 'Operator', 'atan2');
ekle(s, 'Saturate', 'Açı Sınırı', [820 150 860 180], '±15 derece.', 'UpperLimit', 'th_enb', 'LowerLimit', '-th_enb');
ekle(s, 'Trigonometry', 'Kosinüs', [900 200 940 230], 'cos(th_komut).', 'Operator', 'cos');
ekle(s, 'Product', 'Düşeyi Karşıla', [990 190 1030 240], 'Düşey istek / cos(th_komut).', 'Inputs', '*/');
ekle(s, 'Mux', 'Vektör', [720 270 725 330], '[yatay; düşey].', 'Inputs', '2');
ekle(s, 'Fcn', 'Vektör Boyu', [780 285 900 315], 'Vektör kuralıın itki büyüklüğü.', 'Expr', 'sqrt(u(1)^2+u(2)^2)');
ekle(s, 'Constant', 'Kural', [990 262 1030 282], '2: düşeyi karşılayan, 1: vektör kuralı.', 'Value', 'kural');
ekle(s, 'Switch', 'Kural Seçici', [1090 200 1130 320], 'İtki büyüklüğü kuralı.', 'Criteria', 'u2 >= Threshold', 'Threshold', '1.5');
ekle(s, 'Gain', 'İtki Üst Sınırı', [820 470 880 504], 'n A / N.', 'Gain', 'A/N');
ekle(s, 'MinMax', 'İtki Sınırı', [1190 250 1230 300], 'min(istenen, sınır).', 'Function', 'min', 'Inputs', '2');
ekle(s, 'Product', 'Ateş ile Çarp', [1290 260 1330 310], 'Motor kapalıyken 0.', 'Inputs', '**');
ekle(s, 'Product', 'Ateş ile Çarp 2', [1290 150 1330 200], 'Motor kapalıyken açı komutu 0.', 'Inputs', '**');
ekle(s, 'Outport', 'itki komutu', [1390 278 1420 292], 'Toplam itki ivmesi komutu (m/s^2).');
ekle(s, 'Outport', 'açı komutu', [1390 168 1420 182], 'Açı komutu (rad).');
bagla(s, {'İstenen Vektör/1','Bileşenler/1'; 'Bileşenler/2','Düşey Alt Sınır/1'; 'Sıfır/1','Düşey Alt Sınır/2'; 'Bileşenler/1','İstenen Açı/1'; 'Düşey Alt Sınır/1','İstenen Açı/2'
    'İstenen Açı/1','Açı Sınırı/1'; 'Açı Sınırı/1','Kosinüs/1'; 'Düşey Alt Sınır/1','Düşeyi Karşıla/1'; 'Kosinüs/1','Düşeyi Karşıla/2'
    'Bileşenler/1','Vektör/1'; 'Düşey Alt Sınır/1','Vektör/2'; 'Vektör/1','Vektör Boyu/1'; 'Düşeyi Karşıla/1','Kural Seçici/1'; 'Kural/1','Kural Seçici/2'; 'Vektör Boyu/1','Kural Seçici/3'
    'n/1','İtki Üst Sınırı/1'; 'Kural Seçici/1','İtki Sınırı/1'; 'İtki Üst Sınırı/1','İtki Sınırı/2'; 'İtki Sınırı/1','Ateş ile Çarp/1'; 'ateş/1','Ateş ile Çarp/2'
    'Açı Sınırı/1','Ateş ile Çarp 2/1'; 'ateş/1','Ateş ile Çarp 2/2'; 'Ateş ile Çarp/1','itki komutu/1'; 'Ateş ile Çarp 2/1','açı komutu/1'});
% İntegralin durması: üç sınırın hiçbirine dayanılmamışsa 1, dayanılınca 0
ekle(s, 'Sum', 'İtki Payı', [1190 400 1210 450], 'Sınır - istenen itki.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(s, 'Abs', 'Mutlak Açı', [820 350 860 380], '|açı|.');
ekle(s, 'Constant', 'Açı Üst Sınırı', [810 400 870 420], '15 derece (rad).', 'Value', 'th_enb');
ekle(s, 'Sum', 'Açı Payı', [920 390 940 440], 'Sınır - |açı|.', 'Inputs', '-+', 'IconShape', 'rectangular');
ekle(s, 'Gain', 'Açı Ölçeği', [990 400 1030 430], 'Geçiş ölçeği.', 'Gain', '10');
ekle(s, 'MinMax', 'En Küçük Pay', [1190 480 1230 560], 'İtki, açı ve düşey istek payı.', 'Function', 'min', 'Inputs', '3');
ekle(s, 'Gain', 'Geçiş Ölçeği', [1270 505 1310 535], '1/geçiş genişliği.', 'Gain', '1/gecis');
ekle(s, 'Saturate', 'Sıfır Bir Arası', [1340 505 1380 535], '0 ile 1 arası.', 'UpperLimit', '1', 'LowerLimit', '0');
ekle(s, 'Product', 'İntegral İzni', [1410 530 1440 570], 'Motor açık VE sınırda değil.', 'Inputs', '**');
bagla(s, {'İtki Üst Sınırı/1','İtki Payı/1'; 'Kural Seçici/1','İtki Payı/2'; 'İstenen Açı/1','Mutlak Açı/1'; 'Mutlak Açı/1','Açı Payı/1'; 'Açı Üst Sınırı/1','Açı Payı/2'
    'Açı Payı/1','Açı Ölçeği/1'; 'İtki Payı/1','En Küçük Pay/1'; 'Açı Ölçeği/1','En Küçük Pay/2'; 'Bileşenler/2','En Küçük Pay/3'; 'En Küçük Pay/1','Geçiş Ölçeği/1'
    'Geçiş Ölçeği/1','Sıfır Bir Arası/1'; 'Sıfır Bir Arası/1','İntegral İzni/1'; 'ateş/1','İntegral İzni/2'; 'İntegral İzni/1','Durdurma Çarpımı/2'});
end

function kur_motorlar(s)
g = {'itki komutu','n','arıza','yedek'};  y = [73 153 253 353];
for i = 1:4, ekle(s, 'Inport', g{i}, [30 y(i) 60 y(i)+14], 'Motor girişi.'); end
ekle(s, 'Product', 'Motor Başına', [110 70 150 120], 'Komut / n.', 'Inputs', '*/');
ekle(s, 'Sum', 'Ana Fark', [200 75 220 125], 'Komut - gerçekleşen.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(s, 'Gain', 'Bir Bölü Tau', [260 85 300 115], '1/tau.', 'Gain', '1/tau');
ekle(s, 'Integrator', 'Ana Motor İtkisi', [340 80 380 120], 'Çalışan her ana motorun itki ivmesi.', 'InitialCondition', '0');
ekle(s, 'Constant', 'N', [340 200 380 220], 'Motor sayısı.', 'Value', 'N');
ekle(s, 'Sum', 'Çalışan Ana Motor', [430 200 450 270], 'N - arıza.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(s, 'Product', 'Ana Toplam', [500 90 540 140], 'Çalışan ana motorların toplamı.', 'Inputs', '**');
ekle(s, 'Sum', 'Yedek Fark', [200 300 220 350], 'Komut - gerçekleşen.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(s, 'Product', 'Yedek Açık mı', [260 310 300 360], 'Yedek açılana dek 0.', 'Inputs', '**');
ekle(s, 'Gain', 'Bir Bölü Tau 2', [340 320 380 350], '1/tau.', 'Gain', '1/tau');
ekle(s, 'Integrator', 'Yedek Motor İtkisi', [430 315 470 355], 'Yedek motorun itki ivmesi.', 'InitialCondition', '0');
ekle(s, 'Sum', 'Toplam İtki', [600 100 620 180], 'Bütün motorlar.', 'Inputs', '++', 'IconShape', 'rectangular');
ekle(s, 'Gain', 'İtki Çarpanı', [670 125 710 155], 'k.', 'Gain', 'k');
ekle(s, 'Outport', 'u', [760 133 790 147], 'Gerçekleşen itki ivmesi (m/s^2).');
bagla(s, {'itki komutu/1','Motor Başına/1'; 'n/1','Motor Başına/2'; 'Motor Başına/1','Ana Fark/1'; 'Ana Fark/1','Bir Bölü Tau/1'; 'Bir Bölü Tau/1','Ana Motor İtkisi/1'
    'Ana Motor İtkisi/1','Ana Fark/2'; 'Ana Motor İtkisi/1','Ana Toplam/1'; 'N/1','Çalışan Ana Motor/1'; 'arıza/1','Çalışan Ana Motor/2'; 'Çalışan Ana Motor/1','Ana Toplam/2'
    'Motor Başına/1','Yedek Fark/1'; 'Yedek Fark/1','Yedek Açık mı/1'; 'yedek/1','Yedek Açık mı/2'; 'Yedek Açık mı/1','Bir Bölü Tau 2/1'; 'Bir Bölü Tau 2/1','Yedek Motor İtkisi/1'
    'Yedek Motor İtkisi/1','Yedek Fark/2'; 'Ana Toplam/1','Toplam İtki/1'; 'Yedek Motor İtkisi/1','Toplam İtki/2'; 'Toplam İtki/1','İtki Çarpanı/1'; 'İtki Çarpanı/1','u/1'});
end

function kur_govde(s)
ekle(s, 'Inport', 'u', [30 63 60 77], 'İtki ivmesi (m/s^2).');
ekle(s, 'Inport', 'açı komutu', [30 203 60 217], 'Açı komutu (rad).');
ekle(s, 'Sum', 'Açı Farkı', [110 195 130 245], 'Komut - açı.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(s, 'Gain', 'Yönelim Hızı', [170 205 220 235], '1/tau_th.', 'Gain', '1/tau_th');
ekle(s, 'Integrator', 'Açı', [260 200 300 240], 'Düşeyden açı th (rad).', 'InitialCondition', '0');
ekle(s, 'Trigonometry', 'Sinüs', [350 110 390 140], 'sin(th).', 'Operator', 'sin');
ekle(s, 'Trigonometry', 'Kosinüs', [350 160 390 190], 'cos(th).', 'Operator', 'cos');
ekle(s, 'Mux', 'Yön', [430 105 435 195], '[sin; cos].', 'Inputs', '2');
ekle(s, 'Product', 'İtki Vektörü', [480 60 520 130], 'u [sin(th); cos(th)].', 'Inputs', '**');
ekle(s, 'Constant', 'Bozucu ve Yerçekimi', [470 160 540 190], '[a_r; -g] (m/s^2).', 'Value', '[ar; -g]');
ekle(s, 'Sum', 'İvme', [580 80 600 160], 'Toplam ivme.', 'Inputs', '++', 'IconShape', 'rectangular');
ekle(s, 'Integrator', 'Hız', [650 100 690 140], '[vx; vy] (m/s).', 'InitialCondition', '[vx0; -v_a]');
ekle(s, 'Integrator', 'Konum', [740 100 780 140], '[x; y] (m).', 'InitialCondition', '[x0; h_a]');
ekle(s, 'Outport', 'konum', [840 113 870 127], '[x; y] (m).');
ekle(s, 'Outport', 'hız', [840 173 870 187], '[vx; vy] (m/s).');
ekle(s, 'Outport', 'açı', [840 233 870 247], 'th (rad).');
bagla(s, {'açı komutu/1','Açı Farkı/1'; 'Açı Farkı/1','Yönelim Hızı/1'; 'Yönelim Hızı/1','Açı/1'; 'Açı/1','Açı Farkı/2'; 'Açı/1','Sinüs/1'; 'Açı/1','Kosinüs/1'
    'Sinüs/1','Yön/1'; 'Kosinüs/1','Yön/2'; 'u/1','İtki Vektörü/1'; 'Yön/1','İtki Vektörü/2'; 'İtki Vektörü/1','İvme/1'; 'Bozucu ve Yerçekimi/1','İvme/2'
    'İvme/1','Hız/1'; 'Hız/1','Konum/1'; 'Konum/1','konum/1'; 'Hız/1','hız/1'; 'Açı/1','açı/1'});
end

function kur_bitis(s)
ekle(s, 'Inport', 'konum', [30 63 60 77], '[x; y] (m).');
ekle(s, 'Demux', 'Bileşenler', [100 45 105 95], 'x ve y.', 'Outputs', '2');
ekle(s, 'Terminator', 'x Kullanılmaz', [150 40 170 60], 'x bitişi belirlemez.');
ekle(s, 'Constant', 'Sıfır', [150 110 180 130], 'Düzey (m).', 'Value', '0');
ekle(s, 'RelationalOperator', 'Yere Değdi mi', [230 70 270 120], 'y <= 0 anını sıfır geçişiyle yakalar.', 'Operator', '<=', 'ZeroCross', 'on');
ekle(s, 'Stop', 'Benzetimi Durdur', [330 77 366 113], 'Girişi 1 olunca benzetimi bitirir.');
bagla(s, {'konum/1','Bileşenler/1'; 'Bileşenler/1','x Kullanılmaz/1'; 'Bileşenler/2','Yere Değdi mi/1'; 'Sıfır/1','Yere Değdi mi/2'; 'Yere Değdi mi/1','Benzetimi Durdur/1'});
end
