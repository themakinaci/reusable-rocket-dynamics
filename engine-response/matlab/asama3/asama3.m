function asama3()
%ASAMA3  En düşük itki sınırı: yanan motorun itkisi u_enaz'ın altına inemez.
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();  yor = fullfile(fileparts(kok), 'yorunge');
p = veri();  g = p.g;  p.gecikme = 0;  p.kip = 2;  p.u_enaz = 1.6*g;  p.h_ates = p.h_alfa(1.7);
m = 'inis_asama3';
kur_inis(kok, m, struct('yasa', 'enaz', 'motor', ''), rmfield(p, 'kip'));
H = [p.h_alfa(1.7) 360 370 380 395];  U = [1.4 1.6]*g;
L = {};
for u = U
    for h = H, q = p;  q.u_enaz = u;  q.h_ates = h;  L{end+1} = q; end %#ok<AGROW>
end
S = kos_sim(m, L);
for i = numel(L):-1:1, O(i) = coz_inis(L{i}); end
K = table();  n = numel(L);
u = cellfun(@(q) q.u_enaz, L)';  h = cellfun(@(q) q.h_ates, L)';
h_enaz = p.E0./(2*u);
ys = max(0, u./(u-g).*(h - h_enaz));                   % kapalı formül
v = sqrt(p.E0 - 2*g*h);
ivme = max(v.^2./(2*h), u-g);                          % net yavaşlama
ts = (v - p.v0)/g + v./ivme;
T = table(u/g, h, h_enaz, h > h_enaz, [S.t_son]', [S.y_son]', [S.v_son]', {S.neden}', [S.u_enb]'/g, ys, ts, ...
    [O.t_son]', [O.y_son]', [O.v_son]', 'VariableNames', {'u_enaz_g','h_ates_m','h_enaz_m','sorunlu','t_son_s','y_son_m','v_son_ms', ...
    'bitis','u_enb_g','kuram_y_son','kuram_t_son','ode_t_son','ode_y_son','ode_v_son'});
for i = 1:n
    ad = sprintf('u_enaz=%.1fg h=%.3f', u(i)/g, h(i));
    K = sina(K, '3b', [ad ' durduğu yükseklik (m)'], S(i).y_son, ys(i), 1e-4);
    K = sina(K, '3b', [ad ' bitiş anı (s)'], S(i).t_son, ts(i), 1e-3);
    K = sina(K, '3b', [ad ' bitiş hızı (m/s)'], S(i).v_son, 0, 1e-3);
end
K = sina(K, '3', 'Simulink-ode45 en büyük bitiş yüksekliği farkı (m)', max(abs([S.y_son]-[O.y_son])), 0, 1e-3);
K = sina(K, '3', 'Simulink-ode45 en büyük bitiş anı farkı (s)', max(abs([S.t_son]-[O.t_son])), 0, 1e-3);
K = sina(K, '3', 'Kaçırılan yere değme sayısı', nnz(strcmp([{S.neden} {O.neden}], 'ATLAMA')), 0, 0);
writetable(T, fullfile(kok, 'sonuc.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));
save(fullfile(kok, 'sonuc.mat'), 'T', 'K');
yorunge_yaz(fullfile(yor, 'asama3_h360.csv'), S(7), g);
yorunge_yaz(fullfile(yor, 'asama3_h380.csv'), S(9), g);
isim = arrayfun(@(x) sprintf('h = %.3g m', x), H, 'UniformOutput', false);  isim{1} = 'h = 343.227 m';
ciz_yorunge(fullfile(kok, 'yorunge_1.6g.png'), S(6:10), isim, {'#257de0','#f47230','#00b894','#6a4ce2','#ec4647'}, g);
f = sekil(900, 520);  ax = axes(f);  bicimle(ax, 'Geminin durduğu yükseklik', 'Ateşleme yüksekliği (m)', 'Durduğu yükseklik (m)');
x = linspace(p.h_b, 400, 400);  r = {'#f47230','#257de0'};
for i = 1:2
    c(i) = plot(ax, x, max(0, U(i)/(U(i)-g)*(x - p.E0/(2*U(i)))), 'Color', r{i}, 'LineWidth', 2); %#ok<AGROW>
    k = (i-1)*5 + (1:5);
    plot(ax, h(k), [S(k).y_son], 'o', 'MarkerSize', 8, 'MarkerFaceColor', r{i}, 'Color', 'w');
end
legend(ax, c, {'u_{enaz} = 1.4g (sınır düşüş yüksekliğinin üstünde)', 'u_{enaz} = 1.6g'}, 'Location', 'northwest', 'Box', 'off');
kaydet(f, fullfile(kok, 'durma_yuksekligi.png'));
goruntu(kok, m);
disp(T);
fprintf('Aşama 3: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end
