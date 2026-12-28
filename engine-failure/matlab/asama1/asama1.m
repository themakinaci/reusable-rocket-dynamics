function asama1()
%ASAMA1  Düşey inişte yörünge izleme: G, P ve PI yasaları.
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
p0 = veri();  p0.gecis = 2e-5;  g = p0.g;  K = table();  W = [0.5 1 1.5 2];

% ---- 1a: LQR kazançları ----
LQ = table();
for w = W
    k = lqr([0 1; 0 0], [0; 1], diag([w^4 0]), 1);
    LQ = [LQ; table(w, w^2, sqrt(2)*w, k(1), k(2), 'VariableNames', {'w','Kp_elle','Kd_elle','Kp_lqr','Kd_lqr'})]; %#ok<AGROW>
    K = sina(K, '1a', sprintf('w=%.1f, Kp, elle ile lqr() (1/s^2)', w), k(1), w^2, 1e-9);
    K = sina(K, '1a', sprintf('w=%.1f, Kd, elle ile lqr() (1/s)', w), k(2), sqrt(2)*w, 1e-9);
end

% ---- 1b: kararlılık ----
% P : tau s^3 + s^2 + k Kd s + k Kp ;  PI: tau s^4 + s^3 + k Kd s^2 + k Kp s + k Ki
kokP = @(w, tau, k) max(real(roots([tau 1 k*sqrt(2)*w k*w^2])));
kokI = @(w, tau, k, Ki) max(real(roots([tau 1 k*sqrt(2)*w k*w^2 k*Ki])));
KR = table();
for w = W
    ts = sqrt(2)/w;                                              % P sınırı: w tau = sqrt(2)
    tb = fzero(@(x) kokP(w, x, 1), [0.5*ts 2*ts]);
    K = sina(K, '1b', sprintf('w=%.1f, P''nin sınır tau''su, köklerden (s)', w), tb, ts, 1e-6);
    for d = [0.1 1; 0.2 0.96; 0.2 1.04]'
        kis = d(2)*w^2*(sqrt(2)*w - d(1)*w^2);                   % PI sınırı
        kib = fzero(@(x) kokI(w, d(1), d(2), x), [0.5*kis 2*kis]);
        K = sina(K, '1b', sprintf('w=%.1f tau=%.1f k=%.2f, PI''nın sınır Ki''si, köklerden (1/s^3)', w, d(1), d(2)), kib, kis, 1e-6);
        KR = [KR; table(w, d(1), d(2), ts, kokP(w,d(1),d(2)), kis, kokI(w,d(1),d(2),0.2), 0.2 < kis, 'VariableNames', ...
            {'w','tau_s','k','tau_sinir_s','P_en_sag_kok','Ki_sinir','PI_en_sag_kok','PI_kararli'})]; %#ok<AGROW>
        K = sina(K, '1b', sprintf('w=%.1f tau=%.1f k=%.2f, Ki=0.2 için Routh kararı ile köklerin kararı', w, d(1), d(2)), ...
            double(kokI(w,d(1),d(2),0.2) < 0), double(0.2 < kis), 0);
    end
end

% ---- 1c: kusursuz motor ----
KM = table();
for al = [1.5 1.7]
    for w = W
        r = coz(planla(p0, al, w));  p = planla(p0, al, w);  sap = 0;
        for i = 1:numel(r.t)
            [~,~,~,yp] = plan_deg(r.t(i), 1 + (r.t(i) > p.t_p), p);  sap = max(sap, abs(r.S(i,2) - yp));
        end
        KM = [KM; table(al, w, sap, r.v_es, r.t_son, p.t_p + 1, 'VariableNames', {'alfa','w','en_buyuk_sapma_m','v_ms','t_s','plan_t_s'})]; %#ok<AGROW>
        K = sina(K, '1c', sprintf('alfa=%.1f w=%.1f, plandan en büyük sapma (m)', al, w), sap, 0, 1e-8);
        K = sina(K, '1c', sprintf('alfa=%.1f w=%.1f, varış hızı (m/s)', al, w), r.v_es, 0.5, 1e-8);
    end
end

% ---- 1d: koşullar ----
kos = [0.1 0.1 1; 0.25 0.2 0.96; 0.25 0.2 1.04];  kad = {'i','ii','iii'};
T = table();  Lr = {};  Rr = [];
for uz = [true false]
    for c = 1:3
        for al = [1.5 1.7]
            for y = {'G','P','PI'}
                ws = W;  if strcmp(y{1}, 'G'), ws = NaN; if ~uz, continue, end, end
                for w = ws
                    q = planla(p0, al, w);  q.uzat = uz;  q.gecikme = kos(c,1);  q.tau = kos(c,2);  q.k = kos(c,3);
                    q.yasa = y{1};  if strcmp(y{1}, 'PI'), q.Ki = 0.2; end
                    r = coz(q);
                    T = [T; table(kad(c), al, y, w, uz, r.v_es, r.t_son, r.t_son + q.t_d, r.u_enb/g, r.y, {r.neden}, ...
                        'VariableNames', {'kosul','alfa','yasa','w','plan_surer','v_ms','t_s','t_400_s','u_enb_g','y_son_m','bitis'})]; %#ok<AGROW>
                    if uz && ~strcmp(y{1}, 'G'), Lr{end+1} = q;  Rr = [Rr; r.t_son r.vy r.u_enb]; end %#ok<AGROW>
                end
            end
        end
    end
end
% Bağımsız sınama 1: RK4 (P ve PI)
fv = 0;  ft = 0;
for i = 1:numel(Lr)
    q = Lr{i};  dt = 1e-3;
    if q.Ki > 0 && q.w == 0.5 && q.alfa == 1.7 && q.k ~= 1, dt = 1e-4; end   % kararsız çevrimde komut sınırda titreşir, RK4 yakınsaması birinci derecedir
    R = toplu(q, toplu_girdi(Lr(i)), dt);  ft = max(ft, abs(R.t - Rr(i,1)));  fv = max(fv, abs(R.vy - Rr(i,2)));
end
K = sina(K, '1d', 'P ve PI, ode45 ile RK4 arasında en büyük varış hızı farkı (m/s)', fv, 0, 1e-4);
K = sina(K, '1d', 'P ve PI, ode45 ile RK4 arasında en büyük varış anı farkı (s)', ft, 0, 1e-4);
% Kararsız PI durumunda (w = 0.5, alfa = 1.7, k = 0.96) iki çözücünün yakınsaması
q = planla(p0, 1.7, 0.5);  q.gecikme = 0.25;  q.tau = 0.2;  q.k = 0.96;  q.Ki = 0.2;  YK = table();
for ge = [1e-3 1e-4 2e-5], q.gecis = ge;  r = coz(q);  YK = [YK; table({'ode45, geçiş genişliği (m/s^2)'}, ge, r.vy, 'VariableNames', {'cozucu','ayar','v_ms'})]; end %#ok<AGROW>
for dt = [2.5e-3 1e-3 2.5e-4 1e-4], R = toplu(q, toplu_girdi({q}), dt);  YK = [YK; table({'RK4, adım (s)'}, dt, R.vy, 'VariableNames', {'cozucu','ayar','v_ms'})]; end %#ok<AGROW>
writetable(YK, fullfile(kok, 'yakinsama_1d.csv'));  disp(YK);
% Bağımsız sınama 2: G yasası, önceki çalışmanın çözücüsü (k = 1 olan koşul)
addpath(fullfile(fileparts(fileparts(fileparts(kok))), 'engine-response', 'matlab', 'ortak'), '-end');
for al = [1.5 1.7]
    e = struct('g', g, 'A', 2*g, 'y0', 400, 'v0', 60, 'm0', 126, 'y_alt', 1e-9, 'adim', 0.02, 'kip', 2, 'gecikme', 0.1, 'tau', 0.1);
    e.h_ates = p0.E0/(2*al*g);  o = coz_inis(e);  s = T(strcmp(T.yasa,'G') & T.alfa == al & strcmp(T.kosul,'i'), :);
    K = sina(K, '1d', sprintf('G, alfa=%.1f, koşul i, önceki çözücüyle varış hızı (m/s)', al), s.v_ms, max(max(o.v_son,0), sqrt(2*g*max(o.y_son,0))), 1e-3);
    K = sina(K, '1d', sprintf('G, alfa=%.1f, koşul i, önceki çözücüyle 400 m''den süre (s)', al), s.t_400_s, o.t_son, 1e-3);
end
% Kalıcı sapma: k(u_plan - Kp e) = u_plan => e = u_plan (1 - 1/k)/Kp
SP = table();
for k = [0.96 1.04]
    for w = W
        for Ki = [0 0.2]
            q = planla(p0, 1.5, w);  q.k = k;  q.Ki = Ki;  r = coz(q);  up = q.a_d + g;
            j = find(r.t < q.t_p, 1, 'last');  [~,~,~,yp] = plan_deg(r.t(j), 1, q);
            SP = [SP; table(k, w, Ki, up*(1-1/k)/q.Kp, g*(1-1/k)/q.Kp, r.S(j,2) - yp, r.v_es, 'VariableNames', ...
                {'k','w','Ki','sapma_formul_m','sapma_formul_son_evre_m','sapma_benzetim_m','v_ms'})]; %#ok<AGROW>
            if Ki == 0 && w >= 1
                K = sina(K, '1d', sprintf('P, k=%.2f w=%.1f, yavaşlama sonundaki y sapması (m)', k, w), SP.sapma_benzetim_m(end), SP.sapma_formul_m(end), 2e-3*abs(SP.sapma_formul_m(end)) + 1e-4);
            end
        end
    end
end
% PI'da kalıcı sapma sıfır: aynı doğrusal çevrim, sabit bozucu, uzun süre (kararlı bir çift: w = 1.5)
q = planla(p0, 1.5, 1.5);  k = 0.96;  up = q.a_d + g;
Ac = [0 1 0; -k*q.Kp -k*q.Kd -k*0.2; 1 0 0];  x = -Ac\[0; (k-1)*up; 0];
K = sina(K, '1d', 'PI, k=0.96 w=1.5, doğrusal çevrimin denge sapması (m)', x(1), 0, 1e-12);
yv = max(real(eig(Ac)));
K = sina(K, '1d', 'PI, k=0.96 w=1.5, en yavaş kökün gerçek kısmı eksi mi', double(yv < 0), 1, 0);

writetable(LQ, fullfile(kok, 'lqr_1a.csv'));  writetable(KR, fullfile(kok, 'kararlilik_1b.csv'));  writetable(KM, fullfile(kok, 'kusursuz_1c.csv'));
writetable(T, fullfile(kok, 'sonuc.csv'));  writetable(SP, fullfile(kok, 'kalici_sapma_1d.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));
save(fullfile(kok, 'sonuc.mat'), 'LQ', 'KR', 'KM', 'T', 'SP', 'K', 'yv', 'YK');

% ---- Şekil ----
f = sekil(1250, 760);  tl = tiledlayout(f, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
bas = {'gecikme 0.1 s, \tau 0.1 s, k = 1', 'gecikme 0.25 s, \tau 0.2 s, k = 0.96', 'gecikme 0.25 s, \tau 0.2 s, k = 1.04'};
for al = [1.5 1.7]
    for c = 1:3
        ax = nexttile(tl);  bicimle(ax, sprintf('\\alpha = %.1f, %s', al, bas{c}), 'w (1/s)', 'Varış hızı (m/s)');  ax.TitleHorizontalAlignment = 'center';  ax.FontSize = 10;
        s = T(T.alfa == al & strcmp(T.kosul, kad{c}) & T.plan_surer, :);
        h(1) = yline(ax, s.v_ms(strcmp(s.yasa,'G')), '-', 'Color', '#191919', 'LineWidth', 2);
        h(2) = plot(ax, W, s.v_ms(strcmp(s.yasa,'P')), '-o', 'Color', '#257de0', 'LineWidth', 2, 'MarkerFaceColor', '#257de0');
        h(3) = plot(ax, W, s.v_ms(strcmp(s.yasa,'PI')), '--s', 'Color', '#f47230', 'LineWidth', 2, 'MarkerFaceColor', '#f47230');
        h(4) = yline(ax, 0.5, ':', 'Color', '#666666', 'LineWidth', 1.5);
        xlim(ax, [0.4 2.1]);  yl = ylim(ax);  ylim(ax, [0 yl(2)*1.05]);
    end
end
lg = legend(ax, h, {'G', 'P', 'PI (K_i = 0.2 s^{-3})', 'plan: 0.5 m/s'}, 'Orientation', 'horizontal', 'Box', 'off', 'FontSize', 11);  lg.Layout.Tile = 'north';
kaydet(f, fullfile(kok, 'varis_hizi_1d.png'));
disp(LQ); disp(KR); disp(KM);  disp(T);  disp(SP);
fprintf('Aşama 1: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end
