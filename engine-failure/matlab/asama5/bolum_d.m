function K = bolum_d()
%BOLUM_D  5d: yeni planda kalan kaybın kaynakları (A = 2.5g, arızasız, PI).
o = ortak5();  p = o.p;  G = o.oku();  for a = fieldnames(G)', G.(a{1}) = G.(a{1})(:)'; end
M = numel(G.k);  z = zeros(1,M);  e = z + 1;  d = {2.5, false, 'PI', false};  durum = o.durum;  K = table();
F = {'Bütün etkenler açık', {}; 'a_r = 0', {'ar',z}; 'gecikme = 0', {'gecikme',z}; 'k = 1', {'k',e}; 'b_x = b_y = 0', {'bx',z,'by',z}
     'tau = 0.05, tau_th = 0.3', {'tau',0.05*e,'tau_th',0.3*e}; 'Hepsi birlikte kapalı', {'ar',z,'gecikme',z,'k',e,'bx',z,'by',z,'tau',0.05*e,'tau_th',0.3*e}};
n = size(F,1);  R = cell(1,n);
parfor i = 1:n
    H = G;  c = F{i,2};  for j = 1:2:numel(c), H.(c{j}) = c{j+1}; end
    H.xb = H.x0 + H.bx;  H.vb = H.vx0;  [q, H] = durum(p, H, d);  R{i} = toplu5(q, H, 1.25e-3);
end
T = table();  [~, h0] = o.olcut(R{1});
for i = 1:n
    [B, h] = o.olcut(R{i});  s = table(F(i,1), nnz(~R{i}.vardi), 'VariableNames', {'etken','varmayan'});  V = [h; B];  ad = {'hepsi','dusey','x','vx','th'};
    for j = 1:5, [x, a, u] = o.wilson(V(j,:));  s.(['oran_' ad{j}]) = x;  s.(['alt_' ad{j}]) = a;  s.(['ust_' ad{j}]) = u; end
    f = o.esli(F{i,1}, h, h0);  T = [T; [s f(:,{'fark','yari_aralik','kazanilan','kaybedilen'})]]; %#ok<AGROW>
end
TT = struct('tekler', sum(T.fark(2:n-1)), 'birlikte', T.fark(n));  [~, i] = max(T.fark(2:n-1));  TT.en = T.etken{i+1};
% Denge açısı: tan(th) = -a_r/g
[B, h] = o.olcut(R{1});  bek = abs(G.ar) > p.g*tand(3);  kac = ~B(4,:);  thd = -atand(G.ar/p.g);  c = corrcoef(thd, R{1}.th);
DA = struct('beklenen', nnz(bek), 'gercek', nnz(kac), 'ikisi', nnz(bek & kac), 'yalniz_beklenen', nnz(bek & ~kac), 'yalniz_gercek', nnz(~bek & kac), 'kor', c(1,2), 'fark_std', std(R{1}.th - thd), 'fark_ort', mean(R{1}.th - thd), ...
    'yg_ar', mean(abs(G.ar(~bek & kac))), 'obur_ar', mean(abs(G.ar(~bek & ~kac))), 'basarisiz', nnz(~h), 'basarisiz_yalniz_aci', nnz(~h & kac & sum(~B,1) == 1));
% Açıksız a_r = 0 koşusunda açı ölçütünü kaçıranlar
BB = o.olcut(R{2});  DA.gercek_ar0 = nnz(~BB(4,:));
C = readtable(fullfile(o.kok, 'inisler.csv'));  C = C(C.A_g == 2.5 & C.ariza == 0 & strcmp(C.yasa,'PI') & C.yedek == 0, :);
K = sina(K, '5d', 'bütün etkenler açıkken 5c ile farklı karar', nnz(C.basarili' ~= h0), 0, 0);
writetable(T, fullfile(o.kok, 'etkenler_5d.csv'));  writetable(struct2table(DA), fullfile(o.kok, 'denge_acisi_5d.csv'));  save(fullfile(o.kok, 'd.mat'), 'K','T','TT','DA');
f = sekil(1050, 560);  ax = axes(f);  bicimle(ax, 'Bir etken kapatılınca dört ölçütün birlikte oranı (2.5g, arızasız, PI, yeni plan)', 'Oran (%)', '');
b = barh(ax, 100*T.oran_hepsi, 'FaceColor', 'flat', 'EdgeColor', 'none');  b.CData = repmat([0.145 0.49 0.878], n, 1);  b.CData(1,:) = [0.6 0.6 0.6];  b.CData(n,:) = [0 0.72 0.58];
errorbar(ax, 100*T.oran_hepsi, 1:n, 100*(T.oran_hepsi-T.alt_hepsi), 100*(T.ust_hepsi-T.oran_hepsi), 'horizontal', 'k', 'LineStyle', 'none');
text(ax, 100*T.ust_hepsi + 1, 1:n, arrayfun(@(x) sprintf('%.1f', floor(1000*x + 0.5 + 1e-9)/10), T.oran_hepsi, 'UniformOutput', false), 'FontSize', 11);
set(ax, 'YTick', 1:n, 'YTickLabel', T.etken, 'TickLabelInterpreter', 'none', 'YDir', 'reverse');  xlim(ax, [0 108]);  kaydet(f, fullfile(o.kok, 'etkenler_5d.png'));
disp(T(:,[1 2 3 6 9 12 15 18:21])); disp(TT); disp(DA);
end
