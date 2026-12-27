function asama1()
%ASAMA1  Motorun tepki süresi: tau u' + u = u_komut.
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();  yor = fullfile(fileparts(kok), 'yorunge');
p = veri();  g = p.g;  A = p.A;  a = A - g;
p.gecikme = 0;  p.kip = 1;  p.tau = 0.1;  p.h_ates = p.h_b;
m = 'inis_asama1';
kur_inis(kok, m, struct('yasa', 'ivme', 'motor', 'tau'), p);
taular = [0.05 0.1 0.2 0.3 0.5 1.0];  n = numel(taular);
K = table();

% ---- 1a: h_b'de tam itki ----
La = cell(1, n);
for i = 1:n, La{i} = p;  La{i}.tau = taular(i); end
% ---- 1b: telafili ateşleme yüksekliği ----
Lb = La;  hb = zeros(1,n);  tb = hb;  sb = hb;  hby = hb;
for i = 1:n
    [hb(i), tb(i), sb(i)] = telafi(taular(i), p);
    hby(i) = telafi_yaklasik(taular(i), p);
    Lb{i}.h_ates = hb(i);
end
% ---- 1c: h_1.7, geri besleme, 0.1 s gecikmeli ve gecikmesiz ----
Lc = {};
for d = [0.1 0]
    for i = 1:n
        q = p;  q.tau = taular(i);  q.kip = 2;  q.h_ates = p.h_alfa(1.7);  q.gecikme = d;
        Lc{end+1} = q; %#ok<AGROW>
    end
end
% ---- 1d: varış hızı 1 m/s'yi aşmayan en büyük tau (ikiye bölme, ode45) ----
durum = [1.7 0; 1.7 0.1; 1.7 0.3; 1.5 0.1; 1.6 0.1; 1.8 0.1; 1.9 0.1];
nd = size(durum, 1);  ts = zeros(nd,1);  dmax = ts;  monoton = false(nd,1);
tarama_tau = 0.02:0.02:1.5;  tarama_v = zeros(nd, numel(tarama_tau));
Ld = {};
for i = 1:nd
    q = p;  q.kip = 2;  q.h_ates = p.h_alfa(durum(i,1));  q.gecikme = durum(i,2);
    for k = 1:numel(tarama_tau), tarama_v(i,k) = varis(q, tarama_tau(k)); end
    monoton(i) = all(diff(tarama_v(i,:)) > -1e-3);
    k = find(tarama_v(i,:) > 1, 1);               % ilk aşılan nokta
    alt = tarama_tau(k-1);  ust = tarama_tau(k);
    while ust - alt > 1e-6
        o = (alt + ust)/2;
        if varis(q, o) <= 1, alt = o; else, ust = o; end
    end
    ts(i) = alt;
    dmax(i) = saf_gecikme_siniri(durum(i,1), p);
    for e = [0 -0.001 0.001]                      % Simulink: sınırda ve iki yanında
        q.tau = alt + e;  Ld{end+1} = q; %#ok<AGROW>
    end
end
L = [La Lb Lc Ld];
S = kos_sim(m, L);
for i = numel(L):-1:1, O(i) = coz_inis(L{i}); end

bolum = [repmat({'1a'},1,n) repmat({'1b'},1,n) repmat({'1c'},1,2*n) repmat({'1d'},1,3*nd)]';
al = @(f) cellfun(@(q) q.(f), L)';
T = table(bolum, al('kip'), p.E0./(2*g*al('h_ates')), al('gecikme'), al('tau'), al('h_ates'), ...
    [S.t_ates]', [S.t_son]', [S.y_son]', [S.v_son]', {S.neden}', [S.u_enb]'/g, ...
    [O.t_son]', [O.y_son]', [O.v_son]', {O.neden}', [O.u_enb]'/g, ...
    'VariableNames', {'bolum','kip','alfa','gecikme_s','tau_s','h_ates_m','t_ates_s','t_son_s','y_son_m','v_son_ms', ...
    'bitis','u_enb_g','ode_t_son_s','ode_y_son_m','ode_v_son_ms','ode_bitis','ode_u_enb_g'});

% ---- 1a kuramı ----
vb = S(1).v_ates;  tbas = S(1).t_ates;
yak = @(tau) sqrt(2*A*vb*tau + tau.^2*(g^2 - a^2));
v_yak = yak(taular)';  s_yak = (vb + A*taular' - v_yak)/a;
v_tam = zeros(n,1);  s_tam = v_tam;
for i = 1:n, [v_tam(i), s_tam(i)] = tam_varis(taular(i), vb, p); end
gec = sqrt(2*A*vb*taular' + taular'.^2*(g^2 + a*g));      % tau kadar saf gecikme
T1a = table(taular', v_yak, tbas+s_yak, v_tam, tbas+s_tam, [S(1:n).v_son]', [S(1:n).t_son]', gec, ...
    A*taular'.^2/2, exp(-s_tam./taular'), v_yak-[S(1:n).v_son]', 'VariableNames', ...
    {'tau_s','v_kapali','t_kapali','v_ustelli','t_ustelli','v_simulink','t_simulink','v_saf_gecikme','kalan_y_farki_m','ustel_terim','hata_kapali'});
fh = @(tau) abs(yak(tau) - tam_varis(tau, vb, p)) - 0.01;
tau_boz = fzero(fh, [0.3 1]);                              % hata 0.01 m/s'yi burada aşar
for i = 1:n
    K = sina(K, '1a', sprintf('tau=%.2f varış hızı, üstel terimli kuram (m/s)', taular(i)), S(i).v_son, v_tam(i), 1e-4);
    K = sina(K, '1a', sprintf('tau=%.2f varış anı, üstel terimli kuram (s)', taular(i)), S(i).t_son, tbas+s_tam(i), 1e-5);
    K = sina(K, '1a', sprintf('tau=%.2f varış hızı, kapalı formül (m/s)', taular(i)), S(i).v_son, v_yak(i), 0.01);
end
T1b = table(taular', hb', hby', hb'-p.h_b, tb', [S(n+1:2*n).t_son]', [S(n+1:2*n).y_son]', [S(n+1:2*n).v_son]', {S(n+1:2*n).neden}', ...
    'VariableNames', {'tau_s','h_b_tau','h_b_tau_ustelsiz','artis_m','sure_kuram','sure_simulink','y_son','v_son','bitis'});
for i = 1:n
    % Teğet varış: yükseklikteki küçük artık hıza sqrt(2 g y) ile yansır
    K = sina(K, '1b', sprintf('tau=%.2f eşdeğer varış hızı (m/s)', taular(i)), esdeger(S(n+i), g), 0, 0.01);
    K = sina(K, '1b', sprintf('tau=%.2f iniş süresi (s)', taular(i)), S(n+i).t_son, tb(i), 1e-3);
end
ix = 4*n + (1:3:3*nd);
% Aynı yükseklikten yasa yerine baştan tam itki komutu verilseydi durulabilen en büyük tau (gecikme 0)
tau_tam = fzero(@(x) telafi(x, p) - p.h_alfa(1.7), [0.3 1.2]);
T1d = table(durum(:,1), durum(:,2), ts, durum(:,2)+ts, dmax, durum(:,2)+ts-dmax, [S(ix).v_son]', [S(ix+1).v_son]', [S(ix+2).v_son]', monoton, ...
    'VariableNames', {'alfa','gecikme_s','tau_enb_s','toplam_s','saf_gecikme_siniri_s','fark_s','v_sinirda','v_eksi_1ms','v_arti_1ms','tarama_artan'});
K = sina(K, '1d', 'alfa=1.7 saf gecikme sınırı (s)', dmax(1), 0.713, 0.0005);
for i = 1:nd
    ad = sprintf('alfa=%.1f gecikme=%.1f', durum(i,1), durum(i,2));
    K = sina(K, '1d', [ad ' sınırda varış hızı, Simulink (m/s)'], S(ix(i)).v_son, 1, 0.01);
    K = sina(K, '1d', [ad ' sınırın 1 ms altında 1 m/s aşılmıyor (0: evet)'], double(S(ix(i)+1).v_son > 1), 0, 0);
    K = sina(K, '1d', [ad ' sınırın 1 ms üstünde 1 m/s aşılıyor (0: evet)'], double(S(ix(i)+2).v_son <= 1), 0, 0);
end
% ---- Simulink - ode45 ----
K = sina(K, '1', 'Simulink-ode45 en büyük bitiş hızı farkı (m/s)', max(abs([S.v_son]-[O.v_son])), 0, 1e-3);
K = sina(K, '1', 'Simulink-ode45 en büyük bitiş anı farkı (s)', max(abs([S.t_son]-[O.t_son])), 0, 1e-3);
K = sina(K, '1', 'Simulink-ode45 en büyük bitiş yüksekliği farkı (m)', max(abs([S.y_son]-[O.y_son])), 0, 1e-3);
K = sina(K, '1', 'Simulink-ode45 en büyük itki farkı (g)', max(abs([S.u_enb]-[O.u_enb]))/g, 0, 1e-3);
K = sina(K, '1', 'Kaçırılan yere değme sayısı', nnz(strcmp([{S.neden} {O.neden}], 'ATLAMA')), 0, 0);

writetable(T, fullfile(kok, 'sonuc.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));
writetable(T1a, fullfile(kok, 'kuram_1a.csv'));  writetable(T1b, fullfile(kok, 'kuram_1b.csv'));
writetable(T1d, fullfile(kok, 'sinir_1d.csv'));
tarama = array2table([tarama_tau; tarama_v]', 'VariableNames', [{'tau_s'}, ...
    arrayfun(@(i) sprintf('v_alfa%.1f_gecikme%.1f', durum(i,1), durum(i,2)), 1:nd, 'UniformOutput', false)]);
writetable(tarama, fullfile(kok, 'tarama_1d.csv'));
save(fullfile(kok, 'sonuc.mat'), 'T', 'K', 'T1a', 'T1b', 'T1d', 'tau_boz', 'tau_tam', 'taular', 'vb');
for i = find(ismember(taular, [0.1 0.3 0.5 1.0]))
    yorunge_yaz(fullfile(yor, sprintf('asama1_1a_tau%.1f.csv', taular(i))), S(i), g);
    yorunge_yaz(fullfile(yor, sprintf('asama1_1c_tau%.1f.csv', taular(i))), S(2*n+i), g);
end

% ---- Grafikler ----
ramp = {'#84b9f3','#519ced','#257de0','#1b64be','#0f4a96','#0a2a5a'};
isim = arrayfun(@(x) sprintf('\\tau = %.2f s', x), taular, 'UniformOutput', false);
ciz_yorunge(fullfile(kok, 'yorunge_1a.png'), S(1:n), isim, ramp, g);
ciz_yorunge(fullfile(kok, 'yorunge_1b.png'), S(n+1:2*n), isim, ramp, g);
ciz_yorunge(fullfile(kok, 'yorunge_1c.png'), S(2*n+1:3*n), isim, ramp, g);
f = sekil(900, 520);  ax = axes(f);  bicimle(ax, '1a: h_b''de ateşleme, varış hızı', 'Motor zaman sabiti \tau (s)', 'Varış hızı (m/s)');
x = linspace(0.001, 1.05, 300);
h1 = plot(ax, x, yak(x), '-', 'Color', '#257de0', 'LineWidth', 2);
h2 = plot(ax, x, sqrt(2*A*vb*x + x.^2*(g^2 + a*g)), '--', 'Color', '#666666', 'LineWidth', 1.5);
h3 = plot(ax, taular, [S(1:n).v_son], 'o', 'MarkerSize', 8, 'MarkerFaceColor', '#f47230', 'Color', 'w');
legend(ax, [h1 h2 h3], {'Kapalı formül', '\tau kadar saf gecikme', 'Simulink'}, 'Location', 'southeast', 'Box', 'off');
kaydet(f, fullfile(kok, 'varis_hizi_1a.png'));
f = sekil(900, 520);  ax = axes(f);  bicimle(ax, '1c ve 1d: geri beslemeli inişte varış hızı', 'Motor zaman sabiti \tau (s)', 'Varış hızı (m/s)');
r3 = {'#257de0','#f47230','#00b894'};
for i = 1:3, c(i) = plot(ax, tarama_tau, tarama_v(i,:), 'Color', r3{i}, 'LineWidth', 2); end %#ok<AGROW>
c(4) = yline(ax, 1, ':', 'Color', '#191919', 'LineWidth', 1.5);
xlim(ax, [0 1.5]);
legend(ax, c, {'\alpha = 1.7, gecikme 0', '\alpha = 1.7, gecikme 0.1 s', '\alpha = 1.7, gecikme 0.3 s', '1 m/s sınırı'}, 'Location', 'northwest', 'Box', 'off');
kaydet(f, fullfile(kok, 'varis_hizi_1c_1d.png'));
f = sekil(900, 520);  ax = axes(f);  bicimle(ax, '1d: gecikme 0.1 s iken dayanılan toplam gecikme', 'Planlama katsayısı \alpha', 'Süre (s)');
j = [4 5 2 6 7];
d1 = plot(ax, durum(j,1), dmax(j), '-s', 'Color', '#666666', 'LineWidth', 2, 'MarkerFaceColor', '#666666', 'MarkerSize', 8);
d2 = plot(ax, durum(j,1), durum(j,2)+ts(j), '-o', 'Color', '#257de0', 'LineWidth', 2, 'MarkerFaceColor', '#257de0', 'MarkerSize', 8);
xlim(ax, [1.45 1.95]);  yl = ylim(ax);  ylim(ax, [0 yl(2)]);
legend(ax, [d1 d2], {'Saf gecikme sınırı', 'Gecikme + en büyük \tau'}, 'Location', 'northeast', 'Box', 'off');
kaydet(f, fullfile(kok, 'sinir_1d.png'));
goruntu(kok, m);
disp(T1a);  disp(T1b);  disp(T1d);  disp(T(strcmp(T.bolum,'1c'), [4:6 8:12 15]));  disp(tau_boz);
fprintf('Aşama 1: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end

function v = varis(q, tau)
q.tau = tau;  r = coz_inis(q, 1e-8, 1e-10);
v = 0;  if r.y_son < 1e-3, v = max(r.v_son, 0); end      % yukarıda durursa çarpma yoktur
end
function v = esdeger(r, g)
if r.v_son > 1e-9, v = r.v_son; else, v = 0; end
v = max(v, sqrt(2*g*max(r.y_son, 0)));
end
function [v, s] = tam_varis(tau, vb, p)
% Üstel terim korunarak y(s) = 0 kökü
E = @(s) 1 - exp(-s/tau);
y = @(s) p.h_b - vb*s - p.g*s.^2/2 + p.A*(s.^2/2 - tau*s + tau^2*E(s));
x = linspace(0, 15, 3001);  i = find(y(x) < 0, 1);
s = fzero(y, x([i-1 i]));
v = vb + p.g*s - p.A*(s - tau*E(s));
end
function [H, t, s] = telafi(tau, p)
% Bilinmeyen fren süresi s: v(s) = 0'dan ateşleme hızı, y(s) = 0'dan yükseklik, enerjiden denklem
E = @(s) 1 - exp(-s/tau);
vH = @(s) p.A*(s - tau*E(s)) - p.g*s;
Hs = @(s) vH(s).*s + p.g*s.^2/2 - p.A*(s.^2/2 - tau*s + tau^2*E(s));
s = fzero(@(s) vH(s).^2 + 2*p.g*Hs(s) - p.E0, [3 15], optimset('TolX', 1e-13));
H = Hs(s);  t = (vH(s) - p.v0)/p.g + s;
end
function H = telafi_yaklasik(tau, p)
% exp(-s/tau) atılınca: (v+g tau)^2 = 2a(H - v tau - g tau^2/2 + A tau^2/2), v^2 = E0 - 2gH
a = p.A - p.g;  v = @(H) sqrt(p.E0 - 2*p.g*H);
H = fzero(@(H) (v(H) + p.g*tau).^2 - 2*a*(H - v(H)*tau - p.g*tau^2/2 + p.A*tau^2/2), [p.h_b-1 p.y0]);
end
function d = saf_gecikme_siniri(alfa, p)
% h_alfa'dan d kadar geç ateşlenip tam itkiyle durulabilen en büyük d
H = p.h_alfa(alfa);  v = sqrt(p.E0 - 2*p.g*H);  a = p.A - p.g;
d = fzero(@(d) (v + p.g*d)^2 - 2*a*(H - v*d - p.g*d^2/2), [0 5]);
end
