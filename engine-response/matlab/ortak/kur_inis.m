function kur_inis(kok, m, sec, p)
%KUR_INIS  Düşey iniş modelini kurar ve kok klasörüne kaydeder.
%   sec.yasa : kur_yasa türü, sec.motor: kur_motor türü ya da '' (motor anında tepki verir)
%   p        : model çalışma alanına yazılacak değişkenler
if bdIsLoaded(m), close_system(m, 0); end
u = warning('off', 'all');  new_system(m);  warning(u);
w = get_param(m, 'ModelWorkspace');
for a = fieldnames(p)'
    if ~isa(p.(a{1}), 'function_handle'), assignin(w, a{1}, p.(a{1})); end
end
set_param(m, 'SolverType', 'Variable-step', 'Solver', 'ode45', 'StopTime', '30', ...
    'RelTol', '1e-9', 'AbsTol', '1e-11', 'MaxStep', num2str(p.adim), 'Refine', '1', ...
    'ZeroCrossControl', 'UseLocalSettings', 'SaveTime', 'on', 'SaveOutput', 'on', ...
    'SaveFormat', 'Dataset', 'ReturnWorkspaceOutputs', 'on', 'LimitDataPoints', 'off');
kutle = any(strcmp(sec.motor, {'kutle', 'hepsi'}));
olcum = strcmp(sec.yasa, 'olcum');
yT = 'y';  vT = 'v';  mT = 'm';
if olcum, yT = 'y_olc';  vT = 'v_olc';  mT = 'm_olc'; end

% Alt sistemler
nk = 3 + kutle;                                   % itki yasasının giriş sayısı
ekle(m, 'SubSystem', 'Ateşleme Mantığı', [140 90 270 150], 'Yükseklik eşiğini ve gecikmeyi izler, ateşleme işaretini üretir.');
kur_atesleme([m '/Ateşleme Mantığı'], olcum);
ekle(m, 'SubSystem', 'İtki Yasası', [400 90 530 90+60*nk], 'İtki komutunu hesaplar.');
kur_yasa([m '/İtki Yasası'], sec.yasa);
xs = 620;  son = 'İtki Yasası/1';
if ~isempty(sec.motor)
    ekle(m, 'SubSystem', 'Motor', [620 90 750 90+60*nk], 'Komuttan gerçekleşen itki ivmesini üretir.');
    kur_motor([m '/Motor'], sec.motor);
    bagla(m, {son,'Motor/1'});  son = 'Motor/1';  xs = 840;
end
yu = kapi(m, son);                                % u kapısının düşey konumu
% İvme zinciri: Toplama bloğunun ikinci girişi u ile aynı hizada
ekle(m, 'Sum', 'İvme Toplamı', [xs yu-45 xs+20 yu+15], 'v'' = g - u.', 'Inputs', '+-', 'IconShape', 'rectangular');
ekle(m, 'Constant', 'Yerçekimi g', [xs-70 yu-80 xs-30 yu-50], 'Yerçekimi ivmesi (m/s^2).', 'Value', 'g');
yo = kapi(m, 'İvme Toplamı/1');
ekle(m, 'Integrator', 'Hız', [xs+80 yo-20 xs+120 yo+20], 'v (m/s); başlangıç değeri v0.', 'InitialCondition', 'v0');
ekle(m, 'Gain', 'Aşağı Yön İşareti', [xs+200 yo-20 xs+240 yo+20], 'y'' = -v.', 'Gain', '-1');
ekle(m, 'Integrator', 'Yükseklik', [xs+320 yo-20 xs+360 yo+20], 'y (m); başlangıç değeri y0.', 'InitialCondition', 'y0');
ekle(m, 'Goto', 'v Gönder', [xs+200 yo+50 xs+240 yo+70], 'v işaretini From bloklarına taşır.', 'GotoTag', 'v');
ekle(m, 'Goto', 'y Gönder', [xs+430 yo+50 xs+470 yo+70], 'y işaretini From bloklarına taşır.', 'GotoTag', 'y');
ekle(m, 'Outport', 'y Çıkışı', [xs+430 yo-7 xs+460 yo+7], 'Yükseklik kaydı (m).');
ekle(m, 'Outport', 'v Çıkışı', [xs+200 yo+103 xs+230 yo+117], 'Hız kaydı (m/s).');
ekle(m, 'Outport', 'u Çıkışı', [xs+80 yo+103 xs+110 yo+117], 'İtki ivmesi kaydı (m/s^2).');
ekle(m, 'Outport', 'Ateş Çıkışı', [400 38 430 52], 'Ateşleme işareti kaydı (0/1).');
bagla(m, {'Ateşleme Mantığı/1','İtki Yasası/1'; 'Ateşleme Mantığı/1','Ateş Çıkışı/1'
    'Yerçekimi g/1','İvme Toplamı/1'; son,'İvme Toplamı/2'; 'İvme Toplamı/1','Hız/1'
    'Hız/1','Aşağı Yön İşareti/1'; 'Aşağı Yön İşareti/1','Yükseklik/1'; 'Yükseklik/1','y Çıkışı/1'
    'Yükseklik/1','y Gönder/1'; 'Hız/1','v Gönder/1'; 'Hız/1','v Çıkışı/1'; son,'u Çıkışı/1'});
al_blogu(m, 'y Al 1', yT, 'Ateşleme Mantığı', 1, 'Ateşleme mantığına y verir.');
al_blogu(m, 'v Al 1', vT, 'İtki Yasası', 2, 'İtki yasasına v verir.');
al_blogu(m, 'y Al 2', yT, 'İtki Yasası', 3, 'İtki yasasına y verir.');
if kutle
    ym = kapi(m, 'Motor/2');
    ekle(m, 'Goto', 'm Gönder', [xs ym+5 xs+40 ym+25], 'm işaretini From bloklarına taşır.', 'GotoTag', 'm');
    ekle(m, 'Outport', 'm Çıkışı', [xs ym+53 xs+30 ym+67], 'Kütle kaydı (t).');
    bagla(m, {'Motor/2','m Gönder/1'; 'Motor/2','m Çıkışı/1'});
    al_blogu(m, 'm Al', mT, 'İtki Yasası', 4, 'İtki yasasına m verir.');
end
alt = 90 + 60*nk + 70;
ekle(m, 'SubSystem', 'Durdurma', [400 alt 530 alt+90], 'v ya da y sıfırlanınca benzetimi durdurur.');
kur_durdurma([m '/Durdurma']);
al_blogu(m, 'v Al 2', 'v', 'Durdurma', 1, 'Durdurmaya v verir.');
al_blogu(m, 'y Al 3', 'y', 'Durdurma', 2, 'Durdurmaya y verir.');
if olcum
    ekle(m, 'SubSystem', 'Ölçüm', [840 alt 970 alt+150], 'y, v ve m işaretlerini 20 Hz''de örnekler, hata ekler ve tutar.');
    kur_olcum([m '/Ölçüm']);
    al_blogu(m, 'y Al 4', 'y', 'Ölçüm', 1, 'Ölçüme y verir.');
    al_blogu(m, 'v Al 3', 'v', 'Ölçüm', 2, 'Ölçüme v verir.');
    al_blogu(m, 'm Al 2', 'm', 'Ölçüm', 3, 'Ölçüme m verir.');
    et = {'y_olc', 'v_olc', 'm_olc'};
    for i = 1:3
        yk = kapi(m, sprintf('Ölçüm/%d', i));
        ekle(m, 'Goto', [et{i} ' Gönder'], [1040 yk-10 1090 yk+10], 'Ölçülen işareti taşır.', 'GotoTag', et{i});
        add_line(m, sprintf('Ölçüm/%d', i), [et{i} ' Gönder/1']);
    end
end
save_system(m, fullfile(kok, [m '.slx']));
end

function y = kapi(m, ad)
i = find(ad == '/', 1, 'last');
ph = get_param([m '/' ad(1:i-1)], 'PortHandles');
k = get_param(ph.Outport(str2double(ad(i+1:end))), 'Position');  y = k(2);
end

function kur_olcum(s)
ad = {'y', 'v', 'm'};
for i = 1:3
    d = (i-1)*110;
    ekle(s, 'Inport', ad{i}, [30 43+d 60 57+d], 'Gerçek değer.');
    ekle(s, 'ZeroOrderHold', ['Örnekle ' ad{i}], [120 35+d 160 65+d], 'Örnekler ve tutar.', 'SampleTime', 'Ts');
    ekle(s, 'Outport', [ad{i} ' ölçülen'], [440 43+d 470 57+d], 'Denetleyiciye giden değer.');
    bagla(s, {[ad{i} '/1'], ['Örnekle ' ad{i} '/1']});
end
bagla(s, {'Örnekle m/1','m ölçülen/1'});
ekle(s, 'Sum', 'y Topla', [340 30 360 110], 'Değer + gürültü + sapma.', 'Inputs', '+++', 'IconShape', 'rectangular');
ekle(s, 'Sum', 'v Topla', [340 145 360 195], 'Değer + gürültü.', 'Inputs', '++', 'IconShape', 'rectangular');
ekle(s, 'FromWorkspace', 'y Gürültüsü', [200 60 280 80], 'Her örnekte yeni yükseklik gürültüsü (m).', ...
    'VariableName', 'gur_y', 'SampleTime', 'Ts', 'Interpolate', 'off', 'OutputAfterFinalValue', 'Holding final value');
ekle(s, 'Constant', 'y Sapması', [200 100 280 120], 'İniş boyunca sabit yükseklik sapması (m).', 'Value', 'sapma_y');
ekle(s, 'FromWorkspace', 'v Gürültüsü', [200 175 280 195], 'Her örnekte yeni hız gürültüsü (m/s).', ...
    'VariableName', 'gur_v', 'SampleTime', 'Ts', 'Interpolate', 'off', 'OutputAfterFinalValue', 'Holding final value');
bagla(s, {'Örnekle y/1','y Topla/1'; 'y Gürültüsü/1','y Topla/2'; 'y Sapması/1','y Topla/3'
    'y Topla/1','y ölçülen/1'; 'Örnekle v/1','v Topla/1'; 'v Gürültüsü/1','v Topla/2'; 'v Topla/1','v ölçülen/1'});
end
