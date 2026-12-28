function asama3()
%ASAMA3  Yatay sapmayla düzlemsel iniş, motor arızası, Simulink karşılaştırması.
%   kural 2: düşey öncelik kuralı (ana sonuç), kural 1: vektör kuralı (yalnız karşılaştırma).
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();  yor = fullfile(fileparts(kok), 'yorunge');
p0 = veri();  g = p0.g;  p0.tau = 0.1;  p0.yasa = 'PI';  p0.Ki = 0.2;  K = table();  aW = 1.5;
p0 = planla(p0, 1.5, aW, 50);  up = p0.a_d + g;  tp = p0.t_p;

% ---- 3a ----
cs = 10/sqrt(3);                                                  % |60 s - 180 s^2 + 120 s^3| en büyüğü
s = linspace(0, 1, 2e6+1);  K = sina(K, '3a', 'plan ivmesi çarpanı, ızgarada en büyük değer', max(abs(60*s - 180*s.^2 + 120*s.^3)), cs, 1e-9);
x0s = tan(p0.th_enb)*up*tp^2/cs;
Ta = table();
for ku = [2 1]
    for x0 = [25 50 75 100 125 150]
        q = planla(p0, 1.5, aW, x0);  q.kural = ku;  r = coz(q);
        Ta = [Ta; table(ku, x0, cs*x0/tp^2, atand(cs*x0/tp^2/up), x0 <= x0s, izleme(r, q), sinir_orani(r, q), r.t_son, r.v_es, r.x, r.vx, r.th, r.u_enb/g, {r.neden}, 'VariableNames', ...
            {'kural','x0_m','ax_plan_enb','aci_plan_enb_derece','formule_gore_olur','x_sapma_enb_m','aci_sinirda_s','t_s','v_ms','x_m','vx_ms','th_derece','u_enb_g','bitis'})]; %#ok<AGROW>
    end
end
% Formülün sınaması: hızlı yönelim ve itki (tau_th = tau = 0.02 s), dikey geçici olay bittikten sonra açı sınıra değiyor mu
ilk = @(b) acisinir(b, p0, aW, 0.02, 0.02);
a = 0.5*x0s;  b = 1.4*x0s;  for i = 1:22, c = (a+b)/2;  if ilk(c), b = c; else, a = c; end, end
xh = a;
a = 0.3*x0s;  b = 1.4*x0s;  for i = 1:22, c = (a+b)/2;  if acisinir(c, p0, aW, 0.5, 0.1), b = c; else, a = c; end, end
xg = a;
K = sina(K, '3a', 'en büyük x0: formül ile hızlı yönelimli benzetim (tau_th = tau = 0.02 s) (m)', xh, x0s, 0.02*x0s);

% ---- 3b ----
AA = [2 2.5 3];  tA = [0:floor(tp) tp];  Tb = table();
for ku = [2 1]
    for A = AA
        for ta = [tA Inf]
            q = p0;  q.kural = ku;  q.A = A*g;  q.t_a = ta;  r = coz(q);
            Tb = [Tb; table(ku, A, ta, r.v_es, r.x, r.vx, r.th, r.t_son, r.u_enb/g, basari(r), {r.neden}, 'VariableNames', ...
                {'kural','A_g','t_a_s','v_ms','x_m','vx_ms','th_derece','t_s','u_enb_g','basarili','bitis'})]; %#ok<AGROW>
        end
    end
end
% Eğilmenin ek itki gereksinimi
tt = linspace(0, tp, 2e5);  ax = zeros(size(tt));  for i = 1:numel(tt), [~,~,ax(i)] = plan_deg(tt(i), 1, p0); end
ug = max(hypot(ax, up));
eg = struct('dusey', up/g, 'vektor', ug/g, 'ek_yuzde', 100*(ug/up - 1), 'A_dusey', 1.5*up/g, 'A_vektor', 1.5*ug/g);
K = sina(K, '3b', 'plan boyunca en büyük itki gereği, ızgara ile formül (g)', ug/g, hypot(cs*50/tp^2, up)/g, 1e-8);
AT = 2:0.05:3;  Tm = table();                                     % benzetimde yeten en küçük A
for A = AT
    v = zeros(size(tA));  d = v;
    for i = 1:numel(tA), q = p0;  q.A = A*g;  q.t_a = tA(i);  r = coz(q, 1e-8, 1e-10);  v(i) = r.v_es;  d(i) = basari(r); end
    Tm = [Tm; table(A, max(v), all(v <= 2), all(d > 0), 'VariableNames', {'A_g','v_enb_ms','v_2ms_asilmaz','dort_olcut_tamam'})]; %#ok<AGROW>
end

% ---- 3c ----
Tc = table();  Lc = {};
for ku = [2 1]
    for y = {'P','PI'}
        for ta = [Inf 6]
            q = p0;  q.kural = ku;  q.A = 2.5*g;  q.gecikme = 0.25;  q.tau = 0.2;  q.k = 0.96;  q.ar = 0.3;  q.t_a = ta;  q.yasa = y{1};
            if strcmp(y{1}, 'P'), q.Ki = 0; end
            r = coz(q);  Lc{end+1} = q; %#ok<AGROW>
            Tc = [Tc; table(ku, y, ta, r.v_es, r.x, r.vx, r.th, r.t_son, r.u_enb/g, basari(r), {r.neden}, 'VariableNames', ...
                {'kural','yasa','t_a_s','v_ms','x_m','vx_ms','th_derece','t_s','u_enb_g','basarili','bitis'})]; %#ok<AGROW>
        end
    end
end

% ---- Bağımsız sınama: RK4 ----
f = zeros(0,5);
for ku = [2 1]
    for A = AA
        q = p0;  q.kural = ku;  q.A = A*g;  L = cell(1, numel(tA));
        for i = 1:numel(tA), L{i} = q;  L{i}.t_a = tA(i); end
        R = toplu(q, toplu_girdi(L), 1e-3);  h = Tb(Tb.kural == ku & Tb.A_g == A & isfinite(Tb.t_a_s), :);
        f = [f; R.vy'-h.v_ms, R.x'-h.x_m, R.vx'-h.vx_ms, R.th'-h.th_derece, R.t'-h.t_s]; %#ok<AGROW>
    end
end
ad = {'düşey hız (m/s)','x (m)','yatay hız (m/s)','açı (derece)','varış anı (s)'};
for i = 1:5, K = sina(K, '3b', ['ode45 ile RK4, 78 iniş, en büyük fark: ' ad{i}], max(abs(f(:,i))), 0, 1e-3); end

% ---- 3d: Simulink ----
L = {p0};
for A = AA, for ta = [0 6 10], q = p0;  q.A = A*g;  q.t_a = ta;  L{end+1} = q; end, end %#ok<AGROW>
q = p0;  q.t_a = 6;  q.d_y = 1;  L{end+1} = q;                    % yedek motorlu
L = [L Lc];  m = 'inis_duzlem';  kur_duzlem(kok, m, p0);  S = kos_duzlem(m, L);  Td = table();
for i = 1:numel(L)
    r = coz(L{i});  q = L{i};  s = S(i);
    Td = [Td; table(q.kural, q.A/g, {q.yasa}, q.t_a, q.d_y, q.gecikme, q.k, q.ar, s.t, s.vy, s.x, s.vx, s.th, s.t-r.t_son, s.vy-r.vy, s.x-r.x, s.vx-r.vx, s.th-r.th, 'VariableNames', ...
        {'kural','A_g','yasa','t_a_s','d_y_s','gecikme_s','k','a_r','t_s','v_ms','x_m','vx_ms','th_derece','fark_t','fark_v','fark_x','fark_vx','fark_th'})]; %#ok<AGROW>
end
fa = {'fark_v','fark_x','fark_vx','fark_th','fark_t'};
for i = 1:5, K = sina(K, '3d', sprintf('Simulink ile ode45, %d iniş, en büyük fark: %s', numel(L), ad{i}), max(abs(Td.(fa{i}))), 0, 1e-4); end

writetable(Ta, fullfile(kok, 'yatay_sinir_3a.csv'));  writetable(Tb, fullfile(kok, 'sonuc.csv'));  writetable(Tm, fullfile(kok, 'gereken_A_3b.csv'));
writetable(Tc, fullfile(kok, 'bozucu_3c.csv'));  writetable(Td, fullfile(kok, 'simulink_3d.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));
save(fullfile(kok, 'sonuc.mat'), 'Ta', 'Tb', 'Tm', 'Tc', 'Td', 'K', 'x0s', 'xh', 'xg', 'eg', 'tp', 'up', 'cs');

% ---- Animasyon verisi ve şekiller ----
ani = {2, 6, 'asama3_ariza6s_A2.0g'; 2.5, 6, 'asama3_ariza6s_A2.5g'; 2, Inf, 'asama3_arizasiz_A2.0g'};
for i = 1:3, q = p0;  q.A = ani{i,1}*g;  q.t_a = ani{i,2};  r = coz(q);  Y(i) = r;  writetable(ornek60(r, q), fullfile(yor, [ani{i,3} '.csv'])); end %#ok<AGROW>
clear c d
renk = {'#f47230','#257de0','#00b894'};  is = {'o','s','^'};
f = sekil(1000, 560);  ax = axes(f);  bicimle(ax, 'Düzlemsel inişte varış hızı ve arıza anı (x_0 = 50 m, PI)', 'Arıza anı t_a (s)', 'Düşey varış hızı (m/s)');
for i = 1:3
    h = Tb(Tb.kural == 2 & Tb.A_g == AA(i) & isfinite(Tb.t_a_s), :);
    c(i) = plot(ax, h.t_a_s, h.v_ms, ['-' is{i}], 'Color', renk{i}, 'LineWidth', 2, 'MarkerFaceColor', renk{i}); %#ok<AGROW>
end
c(4) = yline(ax, 2, '--', 'Color', '#666666', 'LineWidth', 1.5);
legend(ax, c, {'A = 2g', 'A = 2.5g', 'A = 3g', 'sınır 2 m/s'}, 'Box', 'off');  kaydet(f, fullfile(kok, 'varis_hizi_3b.png'));
f = sekil(1000, 760);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = nexttile(tl);  bicimle(a1, 'Yörünge', 'x (m)', 'y (m)');  a2 = nexttile(tl);  bicimle(a2, 'Son 40 m', 'x (m)', 'y (m)');
T = ornek60(Y(3), p0);  b = {'-','-','--'};
for a = [a2 a1]
    d(4) = plot(a, T.x_plan, T.y_plan, ':', 'Color', '#191919', 'LineWidth', 2.5);
    for i = [1 2 3], d(i) = plot(a, Y(i).S(:,1), Y(i).S(:,2), b{i}, 'Color', renk{i}, 'LineWidth', 2); end
end
for i = 1:2, j = find(Y(i).t >= 6, 1);  plot(a1, Y(i).S(j,1), Y(i).S(j,2), 'kx', 'MarkerSize', 11, 'LineWidth', 2); end
xlim(a2, [-3 8]);  ylim(a2, [0 40]);
lg = legend(a1, d, {'A = 2g, arıza 6 s', 'A = 2.5g, arıza 6 s', 'A = 2g, arızasız', 'plan'}, 'Orientation', 'horizontal', 'Box', 'off', 'FontSize', 11);  lg.Layout.Tile = 'north';
kaydet(f, fullfile(kok, 'yorunge_3b.png'));
goruntu(kok, m);
disp(Ta); disp(Tb); disp(Tm); disp(Tc); disp(Td(:,[1:5 9:18])); disp([x0s xh xg]); disp(eg);
fprintf('Aşama 3: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end
function b = basari(r)
b = strcmp(r.neden, 'y=0') && r.vy <= 2 && abs(r.x) <= 5 && abs(r.vx) <= 1 && abs(r.th) <= 3;
end
function d = izleme(r, q)
% Plandan en büyük yatay sapma
d = 0;  for i = 1:5:numel(r.t), xp = plan_deg(r.t(i), 1 + (r.t(i) > q.t_p), q);  d = max(d, abs(r.S(i,1) - xp)); end
end
function s = sinir_orani(r, q)
% Açı komutunun 15 derece sınırında geçirdiği süre (s)
b = arrayfun(@(i) abs(acikomut(r, i, q)) >= q.th_enb, 1:numel(r.t)-1);  s = sum(diff(r.t).*b');
end
function th = acikomut(r, i, q)
S = r.S(i,:);  [xp, vx, ax, yp, vy, ay] = plan_deg(r.t(i), 1 + (r.t(i) > q.t_p), q);
F = [ax ay] - q.Kp*(S(1:2) - [xp yp]) - q.Kd*(S(3:4) - [vx vy]) - q.Ki*S(8:9) + [0 q.g];  th = atan2(F(1), max(F(2), 0));
end
function b = acisinir(x0, p0, w, tau_th, tau)
q = planla(p0, 1.5, w, x0);  q.tau_th = tau_th;  q.tau = tau;  r = coz(q, 1e-8, 1e-10);
b = any(arrayfun(@(i) abs(acikomut(r, i, q)) >= q.th_enb, find(r.t < q.t_p)'));
end
