function K = bolum_c()
%BOLUM_C  5c: 2000 rastgele iniş, eski ve yeni plan.
o = ortak5();  onbellek();  p = o.p;  D = o.D;  n = size(D,1);  dt = 1.25e-3;  K = table();
G = o.oku();  for a = fieldnames(G)', G.(a{1}) = G.(a{1})(:)'; end
M = numel(G.k);  Ge = G;  Ge.xb = 50*ones(1,M);  Ge.vb = zeros(1,M);  Gy = o.yeni(G);
E0 = cell(1,n);  R0 = E0;  R2 = E0;  YE = E0;  YY = E0;  durum = o.durum;
parfor i = 1:3*n
    j = mod(i-1, n) + 1;  b = ceil(i/n);  nk = 0;  if D{j,2} && ~D{j,4} && strcmp(D{j,3}, 'PI') && b < 3, nk = 200; end
    if b == 1, [q, H] = durum(p, Ge, D(j,:)); else, [q, H] = durum(p, Gy, D(j,:)); end
    [RA{i}, YA{i}] = toplu5(q, H, dt*(1 + (b == 3)), nk);
end
E0 = RA(1:n);  R0 = RA(n+1:2*n);  R2 = RA(2*n+1:3*n);  YE = YA(1:n);  YY = YA(n+1:2*n);
% ---- Eski plan sınaması ----
O4 = readtable(fullfile(o.ust, 'asama4', 'inisler.csv'));  O4 = O4(O4.kural == 2, :);  S = table();
for i = 1:n
    s = O4(O4.A_g == D{i,1} & O4.ariza == D{i,2} & strcmp(O4.yasa, D{i,3}) & O4.yedek == D{i,4}, :);  R = E0{i};  [~, h] = o.olcut(R);
    S = [S; table({o.ad(D(i,:))}, max(abs(R.vy' - s.v_ms)), max(abs(R.x' - s.x_m)), max(abs(R.vx' - s.vx_ms)), max(abs(R.th' - s.th_derece)), max(abs(R.t' - s.t_s)), nnz(h' ~= s.basarili), nnz(R.vardi' ~= s.vardi), ...
        'VariableNames', {'durum','fark_v','fark_x','fark_vx','fark_th','fark_t','farkli_karar','farkli_varis'})]; %#ok<AGROW>
    K = sina(K, '5c', [S.durum{i} ': eski plan, Aşama 4 ile en büyük düşey hız farkı (m/s)'], S.fark_v(i), 0, 1e-6);
    K = sina(K, '5c', [S.durum{i} ': eski plan, Aşama 4 ile en büyük x farkı (m)'], S.fark_x(i), 0, 1e-6);
    K = sina(K, '5c', [S.durum{i} ': eski plan, Aşama 4 ile en büyük yatay hız farkı (m/s)'], S.fark_vx(i), 0, 1e-6);
    K = sina(K, '5c', [S.durum{i} ': eski plan, Aşama 4''ten farklı karar'], S.farkli_karar(i), 0, 0);
end
% ---- Oranlar ----
T = table();  N = table();  E = table();  z = table();  O = table();  he = cell(1,n);  hy = he;  Be = he;  By = he;
for b = 1:2, for i = 1:n
    if b == 1, R = E0{i}; else, R = R0{i}; end
    [B, h] = o.olcut(R);  if b == 1, he{i} = h;  Be{i} = B; else, hy{i} = h;  By{i} = B; end
    s = table(b == 2, D{i,1}, D{i,2}, D(i,3), D{i,4}, {o.ad(D(i,:))}, nnz(~R.vardi), 'VariableNames', {'yeni_plan','A_g','ariza','yasa','yedek','durum','varmayan'});  s0 = s(:,1:6);
    V = [h; B];  ad = {'hepsi','dusey','x','vx','th'};
    for j = 1:5, [x, a, u] = o.wilson(V(j,:));  s.(['oran_' ad{j}]) = x;  s.(['alt_' ad{j}]) = a;  s.(['ust_' ad{j}]) = u; end
    T = [T; s];  k = R.vardi & ~h;  tek = sum(~B,1) == 1; %#ok<AGROW>
    w = arrayfun(@(j) nnz(k & ~B(j,:)), 1:4);  y = arrayfun(@(j) nnz(k & tek & ~B(j,:)), 1:4);
    N = [N; [s0 array2table([nnz(~h) nnz(~R.vardi) w y nnz(k & ~tek)], 'VariableNames', {'basarisiz','varmayan','dusey','x','vx','th','yalniz_dusey','yalniz_x','yalniz_vx','yalniz_th','birden_cok'})]]; %#ok<AGROW>
end, end
for i = 1:n
    E = [E; o.esli(o.ad(D(i,:)), hy{i}, he{i})];  R = R0{i};  r = R2{i};  c = R.vardi & r.vardi;  [B2, h2] = o.olcut(r); %#ok<AGROW>
    z = [z; table({o.ad(D(i,:))}, max(abs(R.vy(c)-r.vy(c))), max(abs(R.x(c)-r.x(c))), max(abs(R.vx(c)-r.vx(c))), max(abs(R.th(c)-r.th(c))), nnz(h2 ~= hy{i}), nnz(any(B2 ~= By{i},1)), ...
        'VariableNames', {'durum','fark_v','fark_x','fark_vx','fark_th','basari_degisen','olcut_degisen'})]; %#ok<AGROW>
    K = sina(K, '5c', [o.ad(D(i,:)) ': yeni plan, 2.5 ile 1.25 ms adım, sonucu değişen iniş sayısı'], z.basari_degisen(i), 0, 0);
    e = ones(M,1);
    O = [O; table(2*e, D{i,1}*e, D{i,2}*e, repmat(D(i,3),M,1), D{i,4}*e, (1:M)', double(R.vardi'), round(R.t',6), round(R.vy',6), round(R.x',6), round(R.vx',6), round(R.th',6), double(hy{i}'), ...
        'VariableNames', {'kural','A_g','ariza','yasa','yedek','inis_no','vardi','t_s','v_ms','x_m','vx_ms','th_derece','basarili'})]; %#ok<AGROW>
end
% Ölçüt ölçüt eşli farklar
EO = table();  ad = {'düşey hız','x','yatay hız','açı'};
for i = 1:n, for j = 1:4, EO = [EO; o.esli([o.ad(D(i,:)) ': ' ad{j}], By{i}(j,:), Be{i}(j,:))]; end, end %#ok<AGROW>
% x0 hatasına göre
dx = abs(G.x0 - 50);  kn = [0 2 5 10 15 Inf];  Q = table();  id = [o.bul(2,false,'PI',false) o.bul(2.5,false,'PI',false) o.bul(2.5,true,'PI',false)];
for j = 1:5
    f = dx >= kn(j) & dx < kn(j+1);  s = table({strrep(sprintf('%g - %g', kn(j), kn(j+1)), '15 - Inf', '15 ve üstü')}, nnz(f), 'VariableNames', {'x0_hatasi_m','inis'});
    a = {'d2','d25','d25a'};
    for c = 1:3, s.([a{c} '_eski']) = mean(he{id(c)}(f));  s.([a{c} '_yeni']) = mean(hy{id(c)}(f)); end
    Q = [Q; s]; %#ok<AGROW>
end
% Arızanın bedeli ve sert inenler
AB = table();
for y = {'P','PI'}, a = o.bul(2.5,true,y{1},false);  b = o.bul(2.5,false,y{1},false);
    AB = [AB; o.esli(['yeni plan, 2.5g, ' y{1} ': arızalı - arızasız'], hy{a}, hy{b}); o.esli(['eski plan, 2.5g, ' y{1} ': arızalı - arızasız'], he{a}, he{b})]; %#ok<AGROW>
end
a = o.bul(2.5,true,'PI',false);  f = R0{a}.vy > 2;  SE = table();
d = G.gecikme + G.tau;  v1 = p.v_a + p.g*d;  y1 = p.h_a - p.v_a*d - p.g*d.^2/2;                 % tepki süresi eşdeğer gecikme sayılır
pay = G.k*2.5*2/3 - (v1.^2./(2*y1)/p.g + 1);                                                    % arızalı sınır - gereken itki (g)
X = {'gecikme (s)', G.gecikme; 'tau (s)', G.tau; 'gecikme + tau (s)', d; 'k', G.k; 'arıza anı (s)', G.t_a; '|x0 - 50| (m)', dx; 'tau_th (s)', G.tau_th; 'b_y (m)', G.by; 'itki payı (g)', pay};
for i = 1:size(X,1), SE = [SE; table(X(i,1), mean(X{i,2}(f)), min(X{i,2}(f)), max(X{i,2}(f)), mean(X{i,2}(~f)), 'VariableNames', {'buyukluk','sert_ort','sert_enk','sert_enb','obur_ort'})]; end %#ok<AGROW>
pc = struct('sert', nnz(f), 'pay_eksi', nnz(pay < 0), 'pay_eksi_sert', nnz(pay < 0 & f), 'pay_eksi_erken', nnz(pay < 0 & G.t_a < 6), 'pay_eksi_erken_sert', nnz(pay < 0 & G.t_a < 6 & f), 'v_ort', mean(R0{a}.vy(f)), 'v_enb', max(R0{a}.vy(f)));
% Ölçüm sapmasının x'e etkisi
i = o.bul(2.5,false,'PI',false);  c = [ones(M,1) G.bx']\R0{i}.x';  iy = By{i}(3,:) & By{i}(4,:);  cc = corrcoef(G.bx, R0{i}.x);  c2 = [ones(nnz(iy),1) G.bx(iy)']\R0{i}.x(iy)';  c3 = corrcoef(G.bx(iy), R0{i}.x(iy));
sap = struct('egim', c(2), 'kor', cc(1,2), 'egim_d', c2(2), 'kor_d', c3(1,2), 'x_std', std(R0{i}.x), 'x_enb', max(abs(R0{i}.x)));
% ---- Simulink ----
L = {};  sr = [];
for A = [2 2.5], i = o.bul(A,true,'PI',false);  [q, H] = o.durum(p, Gy, D(i,:));
    for j = 1:10, r = q;  for b = setdiff(fieldnames(H)', {'inis_no'}), r.(b{1}) = H.(b{1})(j); end, L{end+1} = r;  sr(end+1,:) = [i j]; end %#ok<AGROW>
end
m = 'inis_yeni_plan';  kur_duzlem5(o.kok, m, L{1});  Z = kos_duzlem5(m, L);  SK = table();
for i = 1:20
    R = R0{sr(i,1)};  j = sr(i,2);  s = Z(i);
    SK = [SK; table(D{sr(i,1),1}, j, s.vy, s.x, s.vx, s.th, s.t, s.vy-R.vy(j), s.x-R.x(j), s.vx-R.vx(j), s.th-R.th(j), s.t-R.t(j), 'VariableNames', {'A_g','inis_no','v_ms','x_m','vx_ms','th_derece','t_s','fark_v','fark_x','fark_vx','fark_th','fark_t'})]; %#ok<AGROW>
end
fa = {'fark_v','fark_x','fark_vx','fark_th','fark_t'};
for i = 1:5, K = sina(K, '5c', ['Simulink ile toplu çözücü, 20 iniş, en büyük fark: ' fa{i}], max(abs(SK.(fa{i}))), 0, 1e-2); end
goruntu(o.kok, m);
% ---- Çıktılar ----
y = {'eski_plan_sinama_5c.csv',S; 'sonuc.csv',T; 'basarisizlik_5c.csv',N; 'esli_fark_5c.csv',E; 'esli_fark_olcut_5c.csv',EO; 'adim_5c.csv',z; 'inisler.csv',O; 'x0_hatasi_5c.csv',Q; 'ariza_bedeli_5c.csv',AB; 'sert_inis_5c.csv',SE; 'simulink_5c.csv',SK};
for i = 1:size(y,1), writetable(y{i,2}, fullfile(o.kok, y{i,1})); end
save(fullfile(o.kok, 'c.mat'), 'K','S','T','N','E','EO','z','Q','AB','SE','pc','sap','SK');
for A = [2 2.5]
    i = o.bul(A,true,'PI',false);  P = cell(200,1);
    for j = 1:200, q = p;  q.xb = Gy.xb(j);  q.vb = Gy.vb(j);  t = ornek605(YY{i}(j), q);  P{j} = [table(j*ones(height(t),1), 'VariableNames', {'inis_no'}) t]; end
    writetable(vertcat(P{:}), fullfile(o.ust, 'yorunge', sprintf('asama5_ariza_A%.1fg_ilk200.csv', A)));
end
% ---- Şekiller ----
f = sekil(1300, 900);  tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');  sr = [1 2 3 4 9 10 5 6 7 8];
ba = {'Dört ölçüt birlikte (2000 örnek iniş, %95 Wilson aralığı)', 'Açı ölçütü, |\theta| \leq 3°'};  al = {'hepsi','th'};
for r = 1:2
    ax = nexttile(tl);  bicimle(ax, ba{r}, '', 'Oran (%)');  a = al{r};  B = 100*[T.(['oran_' a])(sr) T.(['oran_' a])(n+sr)];  lo = 100*[T.(['alt_' a])(sr) T.(['alt_' a])(n+sr)];  up = 100*[T.(['ust_' a])(sr) T.(['ust_' a])(n+sr)];
    b = bar(ax, B, 'EdgeColor', 'none');  b(1).FaceColor = '#f47230';  b(2).FaceColor = '#257de0';
    for j = 1:2, errorbar(ax, b(j).XEndPoints, B(:,j), B(:,j)-lo(:,j), up(:,j)-B(:,j), 'k', 'LineStyle', 'none'); end
    set(ax, 'XTick', 1:n, 'XTickLabel', cellfun(@(x) strrep(x, ', ', '\newline'), T.durum(sr), 'UniformOutput', false));  ylim(ax, [0 105]);
    if r == 1, legend(ax, b, {'eski plan (50 m)','yeni plan (ölçülen durum)'}, 'Location', 'northeast', 'Box', 'off', 'Orientation', 'horizontal'); end
end
kaydet(f, fullfile(o.kok, 'basari_orani_5c.png'));
f = sekil(1000, 560);  ax = axes(f);  bicimle(ax, 'Başlangıç x hatasına göre başarı (PI, dört ölçüt)', '|x_0 - 50| (m)', 'Oran (%)');
V = {'d2_eski','--o','#f47230'; 'd2_yeni','-o','#f47230'; 'd25_eski','--s','#257de0'; 'd25_yeni','-s','#257de0'; 'd25a_eski','--^','#00b894'; 'd25a_yeni','-^','#00b894'};
for i = 1:6, l(i) = plot(ax, 1:5, 100*Q.(V{i,1}), V{i,2}, 'Color', V{i,3}, 'LineWidth', 2, 'MarkerFaceColor', V{i,3}); end %#ok<AGROW>
set(ax, 'XTick', 1:5, 'XTickLabel', Q.x0_hatasi_m);  xlim(ax, [0.8 5.2]);  ylim(ax, [0 100]);
legend(ax, l, {'2g arızasız, eski','2g arızasız, yeni','2.5g arızasız, eski','2.5g arızasız, yeni','2.5g arızalı, eski','2.5g arızalı, yeni'}, 'Box', 'off', 'Location', 'southwest', 'NumColumns', 3);
kaydet(f, fullfile(o.kok, 'x0_hatasi_5c.png'));
f = sekil(1200, 680);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  i = o.bul(2.5,true,'PI',false);  W = {YE{i}, he{i}, 'Eski plan'; YY{i}, hy{i}, 'Yeni plan'};
for r = 1:2
    ax = nexttile(tl);  bicimle(ax, [W{r,3} ', A = 2.5g, arızalı, PI, ilk 200 iniş'], 'x (m)', 'y (m)');
    for j = 1:200, k = [1:20:numel(W{r,1}(j).t) numel(W{r,1}(j).t)];  rn = [0.145 0.49 0.878 0.25];  if ~W{r,2}(j), rn = [0.957 0.447 0.188 0.35]; end, plot(ax, W{r,1}(j).S(k,1), W{r,1}(j).S(k,2), 'Color', rn); end
    h1 = plot(ax, NaN, NaN, 'Color', '#257de0', 'LineWidth', 2);  h2 = plot(ax, NaN, NaN, 'Color', '#f47230', 'LineWidth', 2);  legend(ax, [h1 h2], {'başarılı','başarısız'}, 'Box', 'off', 'Location', 'northwest');  xlim(ax, [-60 80]);
end
kaydet(f, fullfile(o.kok, 'yorunge_5c.png'));
disp(S); disp(T(:,[6 1 7 8 11 14 17 20])); disp(N(:,[6 1 7:17])); disp(E); disp(z); disp(Q); disp(AB); disp(SE); disp(pc); disp(sap); disp(SK(:,[1:2 8:12]));
end
