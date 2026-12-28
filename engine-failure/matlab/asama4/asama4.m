function asama4()
%ASAMA4  Rastgele inişler. Dağılımlar örnektir, araç verisi değildir.
%   kural 2: düşey öncelik kuralı (ana sonuç), kural 1: vektör kuralı (yalnız karşılaştırma).
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();  yor = fullfile(fileparts(kok), 'yorunge');
p0 = veri();  g = p0.g;  M = 2000;  dt = 1.25e-3;  p0.Ki = 0.2;  p0 = planla(p0, 1.5, 1.5, 50);  K = table();
rng(1, 'twister');
G.gecikme = 0.5*rand(1,M);         G.tau = 0.05 + 0.25*rand(1,M);   G.tau_th = 0.3 + 0.4*rand(1,M);
G.k = 1 + 0.02*randn(1,M);         G.ar = 0.3*randn(1,M);           G.x0 = 50 + 10*randn(1,M);
G.vx0 = randn(1,M);                G.bx = 0.5*randn(1,M);           G.by = 0.2*randn(1,M);
G.t_a = p0.t_p*rand(1,M);
C = struct2cell(G);  T0 = array2table([(1:M)' cell2mat(C)'], 'VariableNames', ['inis_no'; fieldnames(G)]);
writetable(T0, fullfile(kok, 'girdiler.csv'));

% ---- Durumlar ----
D = {};
for ku = [2 1]
    for A = [2 2.5], for ar = [false true], for y = {'P','PI'}, D(end+1,:) = {ku, A, ar, y{1}, false}; end, end, end %#ok<AGROW>
    for y = {'P','PI'}, D(end+1,:) = {ku, 2, true, y{1}, true}; end %#ok<AGROW>
end
n = size(D, 1);  RR = cell(1, n);  R5 = cell(1, n);  YY = cell(1, n);
parfor i = 1:n
    [q, H] = durum(p0, G, D(i,:));  nk = 0;
    if D{i,1} == 2 && D{i,3} && ~D{i,5} && strcmp(D{i,4}, 'PI'), nk = 200; end
    [RR{i}, YY{i}] = toplu(q, H, dt, nk);  R5{i} = toplu(q, H, 2*dt);
end
T = table();  N = table();  Bs = cell(1, n);  z = table();
for i = 1:n
    R = RR{i};  [B, h] = olcut(R);  Bs{i} = h;  b5 = olcut(R5{i});  [~, h5] = olcut(R5{i});
    s = table(D{i,1}, D{i,2}, D{i,3}, D(i,4), D{i,5}, nnz(~R.vardi), 'VariableNames', {'kural','A_g','ariza','yasa','yedek','varmayan'});
    ad = {'hepsi','dusey','x','vx','th'};  V = [h; B];
    for j = 1:5, [o, a, u] = wilson(V(j,:));  s.(['oran_' ad{j}]) = o;  s.(['alt_' ad{j}]) = a;  s.(['ust_' ad{j}]) = u; end
    v = sort(R.vy(R.vardi));  s.v_ortanca = v(ceil(end/2));  s.v_99 = v(ceil(0.99*numel(v)));  T = [T; s]; %#ok<AGROW>
    k = R.vardi & ~h;  tek = sum(~B, 1) == 1;
    N = [N; [s(:,1:5) table(nnz(~h), nnz(~R.vardi), nnz(k & ~B(1,:)), nnz(k & ~B(2,:)), nnz(k & ~B(3,:)), nnz(k & ~B(4,:)), ...
        nnz(k & tek & ~B(1,:)), nnz(k & tek & ~B(2,:)), nnz(k & tek & ~B(3,:)), nnz(k & tek & ~B(4,:)), nnz(k & ~tek), 'VariableNames', ...
        {'basarisiz','varmayan','dusey','x','vx','th','yalniz_dusey','yalniz_x','yalniz_vx','yalniz_th','birden_cok'})]]; %#ok<AGROW>
    c = R.vardi & R5{i}.vardi;
    z = [z; [s(:,1:5) table(max(abs(R.vy(c)-R5{i}.vy(c))), max(abs(R.x(c)-R5{i}.x(c))), max(abs(R.vx(c)-R5{i}.vx(c))), max(abs(R.th(c)-R5{i}.th(c))), ...
        nnz(R.vardi ~= R5{i}.vardi), nnz(h ~= h5), nnz(any(B ~= b5, 1)), 'VariableNames', {'fark_v','fark_x','fark_vx','fark_th','varis_degisen','basari_degisen','olcut_degisen'})]]; %#ok<AGROW>
end
for i = find([D{:,1}] == 2)
    e = sprintf('A=%.1fg arıza=%d %s yedek=%d', D{i,2}, D{i,3}, D{i,4}, D{i,5});
    K = sina(K, '4', [e ', 2.5 ile 1.25 ms adım, sonucu değişen iniş sayısı'], z.basari_degisen(i), 0, 0);
    K = sina(K, '4', [e ', 2.5 ile 1.25 ms adım, en büyük düşey hız farkı (m/s)'], z.fark_v(i), 0, 1e-2);
end
% Eşli farklar (aynı girdiler)
E = table();
bul = @(ku,A,ar,y,yd) find([D{:,1}] == ku & [D{:,2}] == A & [D{:,3}] == ar & strcmp(D(:,4)', y) & [D{:,5}] == yd);
for A = [2 2.5], for ar = [false true]
    E = [E; esli(sprintf('PI - P, A=%.1fg, %s', A, sec(ar)), Bs{bul(2,A,ar,'PI',false)}, Bs{bul(2,A,ar,'P',false)})]; %#ok<AGROW>
end, end
for i = 1:n/2
    E = [E; esli(sprintf('düşey öncelik kuralı - vektör kuralı, A=%.1fg, %s, %s%s', D{i,2}, sec(D{i,3}), D{i,4}, repmat(', yedekli', 1, D{i,5})), Bs{i}, Bs{i+n/2})]; %#ok<AGROW>
end
% Açı ölçütünün alt sınırı: yatayda dengede kalmak için tan(th) = -a_r/g gerekir
ath = struct('sinir_ar', g*tand(3), 'kuram_oran', erfc(g*tand(3)/0.3/sqrt(2)), 'girdi_oran', mean(abs(G.ar) > g*tand(3)));

% Başlangıç x hatasına göre başarı; 2.5g'de sert inen arızalıların ortak yanı
dx = abs(G.x0 - 50);  kn = [0 2 5 10 15 Inf];  Q = table();  i1 = bul(2,2,false,'PI',false);  i2 = bul(2,2.5,true,'PI',false);
B1 = olcut(RR{i1});
for j = 1:5
    f = dx >= kn(j) & dx < kn(j+1);
    Q = [Q; table({sprintf('%g - %g', kn(j), kn(j+1))}, nnz(f), mean(Bs{i1}(f)), mean(B1(2,f)), mean(B1(3,f)), mean(B1(4,f)), mean(Bs{i2}(f)), 'VariableNames', ...
        {'x0_hatasi_m','inis','hepsi_2g','x_2g','vx_2g','th_2g','hepsi_2_5g_arizali'})]; %#ok<AGROW>
end
f = RR{i2}.vy > 2;
sert = struct('n', nnz(f), 'gecikme', mean(G.gecikme(f)), 'gecikme_o', mean(G.gecikme(~f)), 't_a', mean(G.t_a(f)), 't_a_o', mean(G.t_a(~f)), 'k', mean(G.k(f)), 'k_o', mean(G.k(~f)));
dxs = p0.th_enb;  dxs = tan(dxs)*(p0.a_d + g)/p0.Kp;               % açı komutunu sınıra dayayan x hatası
ath.dx_sinir = dxs;  ath.dx_oran = mean(dx > dxs);

% ---- Simulink: 20 iniş ----
m = 'inis_rastgele';  L = {};  sr = [];
for A = [2 2.5]
    i = bul(2, A, true, 'PI', false);  [q, H] = durum(p0, G, D(i,:));
    for j = 1:10
        r = q;  for a = fieldnames(H)', r.(a{1}) = H.(a{1})(j); end
        L{end+1} = r;  sr(end+1,:) = [i j]; %#ok<AGROW>
    end
end
kur_duzlem(kok, m, L{1});  S = kos_duzlem(m, L);  SK = table();
for i = 1:20
    R = RR{sr(i,1)};  j = sr(i,2);  s = S(i);
    SK = [SK; table(D{sr(i,1),2}, j, s.vy, s.x, s.vx, s.th, s.t, s.vy-R.vy(j), s.x-R.x(j), s.vx-R.vx(j), s.th-R.th(j), s.t-R.t(j), 'VariableNames', ...
        {'A_g','inis_no','v_ms','x_m','vx_ms','th_derece','t_s','fark_v','fark_x','fark_vx','fark_th','fark_t'})]; %#ok<AGROW>
end
fa = {'fark_v','fark_x','fark_vx','fark_th','fark_t'};
for i = 1:5, K = sina(K, '4', ['Simulink ile toplu çözücü, 20 iniş, en büyük fark: ' fa{i}], max(abs(SK.(fa{i}))), 0, 1e-2); end

% ---- Çıktılar ----
O = table();
for i = 1:n
    R = RR{i};  o = ones(M,1);
    O = [O; table(D{i,1}*o, D{i,2}*o, D{i,3}*o, repmat(D(i,4), M, 1), D{i,5}*o, (1:M)', double(R.vardi'), round(R.t',6), round(R.vy',6), round(R.x',6), round(R.vx',6), round(R.th',6), double(Bs{i}'), ...
        'VariableNames', {'kural','A_g','ariza','yasa','yedek','inis_no','vardi','t_s','v_ms','x_m','vx_ms','th_derece','basarili'})]; %#ok<AGROW>
end
writetable(O, fullfile(kok, 'inisler.csv'));
writetable(T, fullfile(kok, 'sonuc.csv'));  writetable(N, fullfile(kok, 'basarisizlik.csv'));  writetable(z, fullfile(kok, 'adim_karsilastirma.csv'));
writetable(E, fullfile(kok, 'esli_fark.csv'));  writetable(Q, fullfile(kok, 'x0_hatasi.csv'));  writetable(SK, fullfile(kok, 'simulink_karsilastirma.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));
save(fullfile(kok, 'sonuc.mat'), 'T', 'N', 'z', 'E', 'SK', 'K', 'ath', 'M', 'dt', 'Q', 'sert');
for A = [2 2.5]
    i = bul(2, A, true, 'PI', false);  P = cell(200, 1);
    for j = 1:200, t = ornek60(YY{i}(j), p0);  P{j} = [table(j*ones(height(t),1), 'VariableNames', {'inis_no'}) t]; end
    writetable(vertcat(P{:}), fullfile(yor, sprintf('asama4_ariza_A%.1fg_ilk200.csv', A)));
end
% ---- Şekiller ----
f = sekil(1200, 600);  ax = axes(f);  bicimle(ax, 'Başarı oranı ve %95 güven aralığı (2000 örnek iniş, düşey öncelik kuralı)', '', 'Oran (%)');
t = T(1:n/2,:);  t = t([1 2 3 4 9 10 5 6 7 8],:);  B = 100*[t.oran_hepsi t.oran_dusey t.oran_x t.oran_vx t.oran_th];
a = 100*[t.alt_hepsi t.alt_dusey t.alt_x t.alt_vx t.alt_th];  u = 100*[t.ust_hepsi t.ust_dusey t.ust_x t.ust_vx t.ust_th];
b = bar(ax, B, 'grouped', 'EdgeColor', 'none');  rr = {'#0a2a5a','#257de0','#00b894','#f47230','#a29bfe'};
for j = 1:5, b(j).FaceColor = rr{j};  errorbar(ax, b(j).XEndPoints, B(:,j), B(:,j)-a(:,j), u(:,j)-B(:,j), 'k', 'LineStyle', 'none', 'CapSize', 3); end
et = arrayfun(@(i) sprintf('%.1fg %s\\newline%s%s', t.A_g(i), t.yasa{i}, sec(t.ariza(i)), repmat('\newlineyedekli', 1, t.yedek(i))), 1:height(t), 'UniformOutput', false);
set(ax, 'XTick', 1:height(t), 'XTickLabel', et);  ylim(ax, [0 105]);
legend(ax, b, {'hepsi birlikte','düşey hız \leq 2 m/s','|x| \leq 5 m','|yatay hız| \leq 1 m/s','|\theta| \leq 3°'}, 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'off');
kaydet(f, fullfile(kok, 'basari_orani.png'));
f = sekil(1100, 620);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for A = [2 2.5]
    ax = nexttile(tl);  bicimle(ax, sprintf('A = %.1fg, arızalı, PI, ilk 200 iniş', A), 'x (m)', 'y (m)');  i = bul(2, A, true, 'PI', false);
    for j = 1:200
        k = [1:20:numel(YY{i}(j).t) numel(YY{i}(j).t)];  rn = [0.145 0.49 0.878 0.25];  if ~Bs{i}(j), rn = [0.957 0.447 0.188 0.35]; end
        plot(ax, YY{i}(j).S(k,1), YY{i}(j).S(k,2), 'Color', rn);
    end
    h1 = plot(ax, NaN, NaN, 'Color', '#257de0', 'LineWidth', 2);  h2 = plot(ax, NaN, NaN, 'Color', '#f47230', 'LineWidth', 2);
    legend(ax, [h1 h2], {'başarılı','başarısız'}, 'Box', 'off', 'Location', 'northwest');
end
kaydet(f, fullfile(kok, 'yorunge_ilk200.png'));
close_system(m, 0);
disp(T(:,[1:7 10 13 16 19 22 23])); disp(T(:,1:9)); disp(N); disp(z); disp(E); disp(ath); disp(Q); disp(sert); disp(SK(:,[1:7 8:12]));
fprintf('Aşama 4: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end
function [q, H] = durum(p, G, d)
q = p;  q.kural = d{1};  q.A = d{2}*p.g;  q.yasa = d{4};  if strcmp(d{4}, 'P'), q.Ki = 0; end
H = G;  if ~d{3}, H.t_a(:) = 1e6; end
H.d_y = 1e6*ones(size(G.k));  if d{5}, H.d_y(:) = 1; end
end
function [B, h] = olcut(R)
% Yere varmayan iniş hiçbir ölçütü sağlamış sayılmaz
B = [R.vy <= 2; abs(R.x) <= 5; abs(R.vx) <= 1; abs(R.th) <= 3] & R.vardi;  h = all(B, 1);
end
function [o, a, u] = wilson(b)
z = 1.959964;  n = numel(b);  o = mean(b);
m = (o + z^2/(2*n))/(1 + z^2/n);  y = z/(1 + z^2/n)*sqrt(o*(1-o)/n + z^2/(4*n^2));  a = max(m - y, 0);  u = min(m + y, 1);
end
function s = esli(ad, a, b)
d = double(a) - double(b);  s = table({ad}, mean(d), 1.959964*std(d)/sqrt(numel(d)), nnz(d > 0), nnz(d < 0), 'VariableNames', {'karsilastirma','fark','yari_aralik','kazanilan','kaybedilen'});
end
function s = sec(b)
if b, s = 'arızalı'; else, s = 'arızasız'; end
end
