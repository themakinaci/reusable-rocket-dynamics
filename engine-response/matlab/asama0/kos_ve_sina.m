function kos_ve_sina()
%KOS_VE_SINA  Modeli kurar, A, B, C durumlarını koşar, sınar, çizer, raporlar.
%   Çalıştırma: matlab -batch "kos_ve_sina"
%   Bir değer tutmazsa rapor "TUTMADI" yazar ve betik hata ile biter.
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();
kur_model();
m = 'dusey_inis';

g = 9.81;
p0 = struct('g', g, 'A', 2*g, 'y0', 400, 'v0', 60, 'y_alt', 1e-9, 'adim', 0.02);
h = @(a) (p0.v0^2 + 2*g*p0.y0)/(2*a);   % ateşleme yüksekliği
P = {ekle(p0, h(p0.A), 0,   1)          % Durum A
     ekle(p0, h(p0.A), 0.1, 1)          % Durum B
     ekle(p0, h(1.7*g), 0.1, 2)};       % Durum C
ad = 'ABC';
tol = [1e-8 1e-10; 1e-9 1e-11];           % [RelTol AbsTol]; ikinci satır 10 kat sıkı

for i = 1:3
    for k = 1:2
        S(i,k) = kos(m, P{i}, tol(k,1), tol(k,2));      %#ok<AGROW>
        O(i,k) = coz_ode45(P{i}, tol(k,1), tol(k,2));   %#ok<AGROW>
    end
    [fy(i), fv(i)] = yol_farki(S(i,1), O(i,1));         %#ok<AGROW>
end

% Beklenen değerler: durum, ad, beklenen, bulunan, izin verilen sapma (son hanenin yarısı)
B = {'A', 'Ateşleme anı (s)',            1.596,  S(1,1).t_ates,   0.0005
     'A', 'Ateşleme yüksekliği (m)',     291.74, S(1,1).y_ates,   0.005
     'A', 'Ateşleme hızı (m/s)',         75.66,  S(1,1).v_ates,   0.005
     'A', 'Duruş anı (s)',               9.308,  S(1,1).t_son,    0.0005
     'A', 'Son hız (m/s)',               0,      S(1,1).v_son,    0.005
     'A', 'Son yükseklik (m)',           0,      S(1,1).y_son,    0.005
     'B', 'Varış anı (s)',               7.746,  S(2,1).t_son,    0.0005
     'B', 'Varış hızı (m/s)',            17.29,  S(2,1).v_son,    0.005
     'B', 'Son yükseklik (m)',           0,      S(2,1).y_son,    0.005
     'C', 'Planlanan yükseklik h_alfa (m)', 343.23, P{3}.h_ates,     0.005
     'C', 'Ateşleme anı (s)',            0.983,  S(3,1).t_ates,   0.0005
     'C', 'Ateşleme yüksekliği (m)',     336.31, S(3,1).y_ates,   0.005
     'C', 'Duruş anı (s)',               10.641, S(3,1).t_son,    0.0005
     'C', 'Ateşlemede itki (g)',         1.735,  S(3,1).u_ates/g, 0.0005
     'C', 'Son hız (m/s)',               0,      S(3,1).v_son,    0.005
     'C', 'Son yükseklik (m)',           0,      S(3,1).y_son,    0.005};
tuttu = cellfun(@(b, x, s) abs(x - b) <= s, B(:,3), B(:,4), B(:,5));

% Durum C itkisi frenleme boyunca sabit kalmalı
f = S(3,1).t >= S(3,1).t_ates;
uC = S(3,1).u(f)/g;  yC = S(3,1).y(f);  tC = S(3,1).t(f);
itkiC = struct('sapma', max(abs(uC(yC > 1e-3) - uC(1))), 'enaz', min(uC(yC > 1e-3)), 'encok', max(uC(yC > 1e-3)), ...
               'sure', S(3,1).t_son - max(tC(yC > 1e-3)), ...
               'enaz_tum', min(uC), 'encok_tum', max(uC));

% Kapalı çözümle bitiş anları (Durum C'de net yavaşlama sabittir: v^2/(2y))
for i = 1:3
    v = sqrt(p0.v0^2 + 2*g*(p0.y0 - P{i}.h_ates)) + g*P{i}.gecikme;
    t = (v - p0.v0)/g;
    y = p0.y0 - p0.v0*t - g*t^2/2;
    % A ve C'de bitiş hızı kuramda sıfırdır. v^2 - 2*a*y yuvarlama yüzünden
    % 1e-12 kadar kalsa karekökü 1e-7 s'lik sahte kayma üretir; o yüzden hesaba katılmaz.
    if i == 3, a = v^2/(2*y); else, a = p0.A - g; end
    if i == 2, v_son = sqrt(v^2 - 2*a*y); else, v_son = 0; end
    tam(i) = t + (v - v_son)/a; %#ok<AGROW>
    fprintf('%s kapalı çözüm bitiş anı %.8f s, Simulink farkı %+.2e s\n', ad(i), tam(i), S(i,1).t_son - tam(i));
end
for i = 1:size(B,1)
    fprintf('%s  %-30s beklenen %9.3f  bulunan %14.8f  %s\n', B{i,1}, B{i,2}, ...
        B{i,3}, B{i,4}, sonuc(tuttu(i)));
end
fprintf('C itki/g: y>1 mm iken [%.8f %.8f], tüm fren [%.8f %.8f]\n', ...
    itkiC.enaz, itkiC.encok, itkiC.enaz_tum, itkiC.encok_tum);
fprintf('C itkisinin ateşleme değerinden en büyük sapması (y > 1 mm): %.2e g\n', itkiC.sapma);
alan = {'t_ates','y_ates','v_ates','t_son','v_son','y_son','u_ates'};
for i = 1:3
    for a = alan
        fprintf('%s %-7s Simulink %.10g | -ode45 %+.2e | sıkı tol: Simulink %+.2e, ode45 %+.2e\n', ...
            ad(i), a{1}, S(i,1).(a{1}), S(i,1).(a{1})-O(i,1).(a{1}), ...
            S(i,2).(a{1})-S(i,1).(a{1}), O(i,2).(a{1})-O(i,1).(a{1}));
    end
    fprintf('%s bitiş nedeni %s, y = %.2e m, v = %.6f m/s\n', ad(i), S(i,1).bitis, S(i,1).y_son, S(i,1).v_son);
    fprintf('%s ortak zaman aralığındaki kayıt anlarında en büyük fark: y %.2e m, v %.2e m/s; kayıt noktası %d -> %d\n', ...
        ad(i), fy(i), fv(i), S(i,1).nokta, S(i,2).nokta);
end

ciz(S(:,1), g, fullfile(kok, 'grafikler.png'));
rapor_yaz(fullfile(kok, 'sonuc.md'), B, tuttu, S, O, fy, fv, itkiC, tol, g, tam, P);
model_goruntusu();

% Sayısal çıktılar ve 60 Hz yörüngeler
sonuc_d = repmat({'tuttu'}, size(tuttu));  sonuc_d(~tuttu) = {'TUTMADI'};
K = [repmat({'0'}, size(B,1), 1), strcat(B(:,1), {': '}, B(:,2)), B(:,3:5), sonuc_d];
K = cell2table(K, 'VariableNames', {'asama','sinama','beklenen','bulunan','sinir','sonuc'});
K = sina(K, '0', 'C: itkinin ateşleme değerinden en büyük sapması, y > 1 mm (g)', itkiC.sapma, 0, 1e-4);
writetable(K, fullfile(kok, 'sonuc.csv'));
for i = 1:3
    r = S(i,1);  r.m = 126*ones(size(r.t));
    yorunge_yaz(fullfile(fileparts(kok), 'yorunge', sprintf('asama0_%s.csv', ad(i))), r, g);
end
ozet = rmfield(S(:,1), {'t','y','v','u'});  ozet_ode = rmfield(O(:,1), 'evre');
save(fullfile(kok, 'sonuc.mat'), 'K', 'ozet', 'ozet_ode', 'fy', 'fv', 'tam', 'itkiC');

% Tolerans ve ode45 farkı, beklenen değerlerin son hanesini oynatmamalı
for i = 1:3
    for a = {'t_ates','y_ates','v_ates','t_son','v_son','y_son','u_ates'}
        d = [S(i,1).(a{1})-O(i,1).(a{1}), S(i,2).(a{1})-S(i,1).(a{1}), ...
             O(i,2).(a{1})-O(i,1).(a{1})];
        sinir = 0.005;  if a{1}(1) == 't', sinir = 0.0005; end
        if a{1}(1) == 'u', sinir = 0.0005*g; end
        assert(all(abs(d) < sinir), 'Durum %s, %s: fark sınırı aştı.', ad(i), a{1});
    end
end
assert(itkiC.sapma <= 1e-4, 'Durum C itkisi frenleme boyunca sabit kalmadı.');
assert(all(tuttu), 'Beklenen değerlerden %d tanesi tutmadı.', nnz(~tuttu));
fprintf('Tüm sınamalar geçti.\n');
end

function p = ekle(p, h, gecikme, kip)
p.h_ates = h;  p.gecikme = gecikme;  p.kip = kip;
end

function s = sonuc(b)
if b, s = 'tuttu'; else, s = 'TUTMADI'; end
end

function r = kos(m, p, rt, at)
si = Simulink.SimulationInput(m);
for a = fieldnames(p)'
    si = si.setVariable(a{1}, p.(a{1}), 'Workspace', m);
end
si = si.setModelParameter('RelTol', num2str(rt), 'AbsTol', num2str(at));
o = sim(si);
al = @(k) double(squeeze(o.yout{k}.Values.Data));
r.t = o.tout;  r.y = al(1);  r.v = al(2);  r.u = al(3);
% Ateş mantıksal işarettir: Refine ara noktaları ona eklenmez, kendi zaman ekseni vardır
t_kayit = o.yout{4}.Values.Time;  ates = al(4);
fprintf('  kayıt uzunluğu: y %d, Ateş %d\n', numel(r.t), numel(t_kayit));
assert(numel(r.y) == numel(r.t) && numel(r.u) == numel(r.t) && numel(ates) == numel(t_kayit));
i = find(r.t >= t_kayit(find(ates > 0.5, 1)), 1);
r.t_ates = r.t(i);  r.y_ates = r.y(i);  r.v_ates = r.v(i);  r.u_ates = r.u(i);
r.t_son = r.t(end);  r.y_son = r.y(end);  r.v_son = r.v(end);
if r.y_son < -1e-6, r.bitis = 'ATLAMA';
elseif r.y_son <= 1e-6 && r.v_son > 1e-3, r.bitis = 'y=0';
elseif r.y_son > 1e-6, r.bitis = 'v=0';
else, r.bitis = 'y=0 ve v=0'; end
r.nokta = numel(r.t);   % Refine ara noktaları dahil, çözücü adımı değildir
r.neden = char(o.SimulationMetadata.ExecutionInfo.StopEvent);
if ~strcmp(r.neden, 'ModelStop'), error('Olay yerine %s ile durdu.', r.neden); end
end

function [fy, fv] = yol_farki(s, o)
% Simulink zaman noktalarında ode45 çözümü ile en büyük mutlak fark
fy = 0;  fv = 0;
for i = 1:numel(o.evre)
    e = o.evre{i};
    k = s.t >= e.x(1) & s.t <= e.x(end);
    x = deval(e, s.t(k));
    fy = max(fy, max(abs(x(1,:)' - s.y(k))));
    fv = max(fv, max(abs(x(2,:)' - s.v(k))));
end
end

function ciz(S, g, dosya)
renk = {'#257de0', '#f47230', '#00b894'};
bicim = {'-', '--', '-.'};
isim = {'A: h_b''de tam itki', 'B: 0.1 s geç tam itki', 'C: h_\alpha, 0.1 s geç, geri besleme'};
f = figure('Visible', 'off', 'Color', 'w', 'Units', 'pixels', 'Position', [50 50 1000 1050]);
try, theme(f, 'light'); catch, end
tl = tiledlayout(f, 3, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
baslik = {'Yükseklik y (m)', 'Aşağı yönlü hız v (m/s)', 'İtki ivmesi u / g'};
for j = 1:3
    ax = nexttile(tl);  hold(ax, 'on');
    for i = 1:3
        d = {S(i).y, S(i).v, S(i).u/g};
        c(i) = plot(ax, S(i).t, d{j}, bicim{i}, 'Color', renk{i}, 'LineWidth', 2); %#ok<AGROW>
        plot(ax, S(i).t(end), d{j}(end), 'o', 'MarkerSize', 8, 'Color', 'w', ...
            'MarkerFaceColor', renk{i});
    end
    title(ax, baslik{j}, 'FontWeight', 'bold', 'Color', '#191919');
    ax.TitleHorizontalAlignment = 'left';
    set(ax, 'Box', 'off', 'YGrid', 'on', 'GridColor', '#e7e7e7', 'GridAlpha', 1, ...
        'XColor', '#666666', 'YColor', '#666666', 'FontSize', 11, 'XLim', [0 11.5]);
    if j == 1
        ylim(ax, [0 410]);
        lg = legend(ax, c, isim, 'Orientation', 'horizontal', 'Box', 'off', 'FontSize', 11);
        lg.Layout.Tile = 'north';
    elseif j == 2
        text(ax, 5, 12, sprintf('B: %.2f m/s ile çarpma', S(2).v(end)), ...
            'Color', '#191919', 'FontSize', 11);
        ylim(ax, [0 85]);
    else
        ylim(ax, [0 2.3]);
        text(ax, 9.45, 1.87, sprintf('C: %.3fg', S(3).u_ates/g), 'Color', '#191919', 'FontSize', 11);
        text(ax, S(3).t(end)-0.15, 1.3, 'C, son 1 mm: v^2/(2y) 0/0''a gider (sayısal)', ...
            'Color', '#191919', 'FontSize', 11, 'HorizontalAlignment', 'right');
        text(ax, 2, 2.13, 'A ve B: 2g', 'Color', '#191919', 'FontSize', 11);
        xlabel(ax, 'Zaman (s)');
    end
end
exportgraphics(f, dosya, 'Resolution', 150);
close(f);
end
