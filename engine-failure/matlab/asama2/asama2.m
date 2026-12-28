function asama2()
%ASAMA2  Düşey inişte motor arızası: G yasası, kusursuz motor (2e'de tau = 0.2 s).
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
p0 = veri();  p0.yasa = 'G';  g = p0.g;  K = table();  AL = [1.5 1.6 1.7];  O = [1 0.75 0.5 0.25 0.1 0.02];
Ak = p0.A*(p0.N-1)/p0.N;                                         % arızadan sonraki sınır
vf = @(al, h) sqrt(2*(al-1)*g*h);                                % plan üzerindeki hız

% ---- 2a ----
Ta = table();
for al = AL
    for o = O
        q = planla(p0, al);  q.h_f = o*q.h_a;  r = coz(q);
        ku = sqrt(2*max(al*g - Ak, 0)*q.h_f);
        Ta = [Ta; table(al, o, q.h_f, vf(al, q.h_f), ku, r.v_es, r.v_es-ku, r.t_son, {r.neden}, 'VariableNames', ...
            {'alfa','hf_ha','h_f_m','v_f_ms','v_formul_ms','v_benzetim_ms','fark_ms','t_s','bitis'})]; %#ok<AGROW>
        K = sina(K, '2a', sprintf('alfa=%.1f h_f/h_a=%.2f, varış hızı (m/s)', al, o), r.v_es, ku, 1e-3);
    end
end

% ---- 2b ----
amin = p0.E0/(2*g*p0.y0);  Tb = table();
for N = [2 3 4 6]
    for al = [amin 1.5]
        An = al*g*N/(N-1);  v = zeros(1,2);
        for c = 1:2
            for o = O
                q = planla(p0, al);  q.N = N;  q.A = An*(1 + 0.001*(2*c-3));  q.h_f = o*q.h_a;  r = coz(q);  v(c) = max(v(c), r.v_es);
            end
        end
        va = sqrt(2*0.001*al*g*p0.E0/(2*al*g));                  % A binde 1 eksikken beklenen (h_f = h_a)
        Tb = [Tb; table(N, al, An/g, An/g <= 2, v(1), v(2), 'VariableNames', {'N','alfa','A_enaz_g','A_2g_yeter','v_binde1_eksik','v_binde1_fazla'})]; %#ok<AGROW>
        K = sina(K, '2b', sprintf('N=%d alfa=%.4f, A sınırın binde 1 üstünde: en büyük varış hızı (m/s)', N, al), v(2), 0, 1e-3);
        K = sina(K, '2b', sprintf('N=%d alfa=%.4f, A sınırın binde 1 altında: varış hızı, formül (m/s)', N, al), v(1), va, 1e-3);
    end
end
K = sina(K, '2b', 'alfa_enaz ile ateşleme yüksekliği (m)', planla(p0, amin).h_a, 400, 1e-9);

% ---- 2c ----
Tc = table();
for N = [2 3]
    for al = [amin AL]
        d = al*g - p0.A*(N-1)/N;  hs = min(2^2/(2*d), p0.E0/(2*al*g));
        q = planla(p0, al);  q.N = N;  q.h_f = hs;  r = coz(q);
        Tc = [Tc; table(N, al, hs, hs/vf(al, hs), r.v_es, 'VariableNames', {'N','alfa','h_f_enb_m','oran_h_v_s','v_benzetim_ms'})]; %#ok<AGROW>
        K = sina(K, '2c', sprintf('N=%d alfa=%.4f, sınır yükseklikte arıza, varış hızı (m/s)', N, al), r.v_es, 2, 1e-3);
    end
end

% ---- 2d ----
Td = table();
for al = AL
    for o = O
        q = planla(p0, al);  q.h_f = o*q.h_a;  dk = yedek_suresi(q, al, 0);
        d = ikiye_bol(q, 0, 2.37*dk, 1e-3, 32);
        Td = [Td; table(al, o, q.h_f, dk, d, d-dk, 'VariableNames', {'alfa','hf_ha','h_f_m','d_y_formul_s','d_y_ikiye_bolme_s','fark_s'})]; %#ok<AGROW>
        K = sina(K, '2d', sprintf('alfa=%.1f h_f/h_a=%.2f, en büyük d_y (s)', al, o), d, dk, 1e-3);
    end
end

% ---- 2e: tau = 0.2 s ----
Te = table();  q0 = planla(p0, 1.5);  q0.tau = 0.2;  r0 = coz(q0);
for o = O
    q = q0;  q.h_f = o*q.h_a;  r = coz(q);  ku = sqrt(2*(1.5*g - Ak)*q.h_f);
    dg = linspace(0, 2.5*yedek_suresi(q, 1.5, 2), 26);           % ilk aşma aralığını tara, sonra ikiye böl
    v = arrayfun(@(d) hiz(q, d), dg);  j = find(v > 2, 1);
    if isempty(j), d = NaN; elseif j == 1, d = NaN; else, d = ikiye_bol(q, dg(j-1), dg(j), 2, 20); end
    dk = yedek_suresi(q, 1.5, 2);
    Te = [Te; table(o, q.h_f, ku, r.v_es, r.v_es-ku, dk, d, d-dk, v(1), 'VariableNames', {'hf_ha','h_f_m','v_formul_ms','v_tau_ms','v_fark_ms', ...
        'd_y_formul_2ms_s','d_y_tau_2ms_s','d_y_fark_s','v_dy0_ms'})]; %#ok<AGROW>
end
q = planla(p0, 1.5);  q.h_f = 0.5*q.h_a;                         % 2 m/s ölçütlü formülün tau = 0 sınaması
K = sina(K, '2e', 'tau=0, 2 m/s ölçütlü d_y formülü, h_f/h_a=0.5 (s)', ikiye_bol(q, 0, 2.37*yedek_suresi(q,1.5,2), 2, 32), yedek_suresi(q,1.5,2), 1e-3);
v0 = r0.v_es;

writetable(Ta, fullfile(kok, 'sonuc.csv'));  writetable(Tb, fullfile(kok, 'gereken_A_2b.csv'));  writetable(Tc, fullfile(kok, 'zararsiz_yukseklik_2c.csv'));
writetable(Td, fullfile(kok, 'yedek_2d.csv'));  writetable(Te, fullfile(kok, 'tepki_2e.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));
save(fullfile(kok, 'sonuc.mat'), 'Ta', 'Tb', 'Tc', 'Td', 'Te', 'K', 'amin', 'v0');

% ---- Şekiller ----
renk = {'#257de0','#f47230','#00b894'};  is = {'o','s','^'};
f = sekil(950, 560);  ax = axes(f);  bicimle(ax, 'Tek motor arızasından sonra varış hızı (A = 2g, N = 3)', 'Arıza yüksekliği h_f (m)', 'Yere varış hızı (m/s)');
for i = 1:3
    s = Ta(Ta.alfa == AL(i), :);  x = linspace(0, max(s.h_f_m), 300);
    h(i) = plot(ax, x, sqrt(2*(AL(i)*g - Ak)*x), '-', 'Color', renk{i}, 'LineWidth', 2); %#ok<AGROW>
    h(i+3) = plot(ax, s.h_f_m, s.v_benzetim_ms, is{i}, 'Color', renk{i}, 'MarkerFaceColor', renk{i}, 'MarkerSize', 8); %#ok<AGROW>
end
legend(ax, h, [arrayfun(@(a) sprintf('formül, \\alpha = %.1f', a), AL, 'UniformOutput', false) arrayfun(@(a) sprintf('benzetim, \\alpha = %.1f', a), AL, 'UniformOutput', false)], ...
    'Location', 'northwest', 'Box', 'off', 'NumColumns', 2);
kaydet(f, fullfile(kok, 'varis_hizi_2a.png'));
f = sekil(850, 520);  ax = axes(f);  bicimle(ax, 'Tek motor arızasını her yükseklikte karşılayan en küçük A', 'Motor sayısı N', 'A / g');
clear h;  N = [2 3 4 6];  a = [amin 1.5];
for i = 1:2, h(i) = plot(ax, N, a(i)*N./(N-1), ['-' is{i}], 'Color', renk{i}, 'LineWidth', 2, 'MarkerFaceColor', renk{i}); end
h(3) = yline(ax, 2, '--', 'Color', '#666666', 'LineWidth', 1.5);  xlim(ax, [1.8 6.2]);  ylim(ax, [1.4 3.2]);  xticks(ax, 2:6);
legend(ax, h, {sprintf('\\alpha = %.4f (en küçük)', amin), '\alpha = 1.5', 'A = 2g'}, 'Box', 'off');
kaydet(f, fullfile(kok, 'gereken_A_2b.png'));
f = sekil(950, 560);  ax = axes(f);  bicimle(ax, 'Yedek motorun açılabileceği en geç an (A = 2g, N = 3)', 'Arıza yüksekliği h_f (m)', 'En büyük d_y (s)');
clear h
for i = 1:3
    s = Td(Td.alfa == AL(i), :);  x = linspace(1e-3, max(s.h_f_m), 300);  y = arrayfun(@(b) yedek_suresi(setfield(planla(p0,AL(i)), 'h_f', b), AL(i), 0), x); %#ok<SFLD>
    h(i) = plot(ax, x, y, '-', 'Color', renk{i}, 'LineWidth', 2);
    h(i+3) = plot(ax, s.h_f_m, s.d_y_ikiye_bolme_s, is{i}, 'Color', renk{i}, 'MarkerFaceColor', renk{i}, 'MarkerSize', 8);
end
legend(ax, h, [arrayfun(@(a) sprintf('formül, \\alpha = %.1f', a), AL, 'UniformOutput', false) arrayfun(@(a) sprintf('ikiye bölme, \\alpha = %.1f', a), AL, 'UniformOutput', false)], ...
    'Location', 'northwest', 'Box', 'off', 'NumColumns', 2);
kaydet(f, fullfile(kok, 'yedek_suresi_2d.png'));
disp(Ta); disp(Tb); disp(Tc); disp(Td); disp(Te); disp(v0);
fprintf('Aşama 2: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end
function d = yedek_suresi(q, al, vs)
% b d^2 - 2 v_f d + [2 h_f (A - alfa g) + vs^2] N/A = 0 denkleminin küçük kökü; vs: izin verilen varış hızı
v = sqrt(2*(al-1)*q.g*q.h_f);  b = q.A*(q.N-1)/q.N - q.g;  c = (2*q.h_f*(q.A - al*q.g) + vs^2)*q.N/q.A;
d = c/(v + sqrt(v^2 - b*c));                                     % b = 0'da da geçerli yazım
end
function v = hiz(q, d)
q.d_y = d;  r = coz(q, 1e-8, 1e-10);  v = r.v_es;
end
function d = ikiye_bol(q, a, b, vs, n)
if hiz(q, a) > vs || hiz(q, b) <= vs, d = NaN; return, end
for i = 1:n, d = (a+b)/2;  if hiz(q, d) <= vs, a = d; else, b = d; end, end
d = a;
end
