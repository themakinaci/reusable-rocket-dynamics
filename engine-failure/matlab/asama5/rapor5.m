function rapor5()
%RAPOR5  rapor5_sablon.txt içindeki <<ifade>> yerlerini koşu çıktılarından doldurur, RAPOR-5.md ve sinama.csv yazar.
o = ortak5();  p = o.p;  ab = load(fullfile(o.kok,'ab.mat'));  c = load(fullfile(o.kok,'c.mat'));  d = load(fullfile(o.kok,'d.mat'));  e = load(fullfile(o.kok,'e.mat')); %#ok<NASGU>
ff = load(fullfile(o.kok,'f.mat'));  K = [ab.K; c.K; d.K; e.K; ff.K];  writetable(K, fullfile(o.kok, 'sinama.csv'));  TK = K(strcmp(K.sonuc,'TUTMADI'),:);
n = height(c.T)/2;  yz = @(x) sprintf('%.1f', floor(1000*x + 0.5 + 1e-9)/10); %#ok<NASGU>
S = @(yp, A, ar, y, yd) c.T(c.T.yeni_plan==yp & c.T.A_g==A & c.T.ariza==ar & strcmp(c.T.yasa,y) & c.T.yedek==yd, :); %#ok<NASGU>
enb = @(b) max(abs(K.bulunan(contains(K.sinama,b)) - K.beklenen(contains(K.sinama,b)))); %#ok<NASGU>
G = o.oku();  [AZ, az] = ariza_ani(o, p, G); %#ok<ASGLU>
s = strrep(fileread(fullfile(o.kok,'rapor5_sablon.txt'), 'Encoding', 'UTF-8'), sprintf('\r\n'), newline);
[f, q] = regexp(s, '<<(.*?)>>', 'tokens', 'split');  r = q{1};
for i = 1:numel(f)
    try x = eval(f{i}{1}); catch h, error('Şablon ifadesi: %s\n%s', f{i}{1}, h.message); end
    r = [r char(x) q{i+1}]; %#ok<AGROW>
end
k = fopen(fullfile(o.kok,'RAPOR-5.md'), 'w', 'n', 'UTF-8');  fwrite(k, unicode2native(r, 'UTF-8'));  fclose(k);
fprintf('RAPOR-5.md yazıldı: %d sınama, %d tutmadı.\n', height(K), height(TK));
end
function [T, a] = ariza_ani(o, p, G)
% Sert inişlerin arıza anına göre dağılımı (A = 2.5g, arızalı, PI, yeni plan).
C = readtable(fullfile(o.kok,'inisler.csv'));  C = C(C.A_g == 2.5 & C.ariza == 1 & strcmp(C.yasa,'PI') & C.yedek == 0, :);  h = C.v_ms > 2;
d = G.gecikme + G.tau;  v = p.v_a + p.g*d;  y = p.h_a - p.v_a*d - p.g*d.^2/2;  e = G.k*5/3 < v.^2./(2*y*p.g) + 1;
kn = [0 1 2 4 6 10 Inf];  T = table();
for i = 1:6
    f = G.t_a >= kn(i) & G.t_a < kn(i+1);
    T = [T; table({strrep(sprintf('%g - %g', kn(i), kn(i+1)), '10 - Inf', '10 ve sonrası')}, nnz(f), nnz(f&h), nnz(f&e), nnz(f&e&h), 'VariableNames', {'t_a','inis','sert','eksi','eksi_sert'})]; %#ok<AGROW>
end
writetable(T, fullfile(o.kok,'sert_ariza_ani_5c.csv'));  a = struct('gec', nnz(h & G.t_a > 1), 'gec_enk', min(G.t_a(h & G.t_a > 1)), 'gec_v', max(C.v_ms(h & G.t_a > 1)), 'erken_v', mean(C.v_ms(h & G.t_a <= 1)));
end
function s = tutmayan(TK) %#ok<DEFNU>
if isempty(TK), s = 'Son koşuda tutmayan sınama yoktur.'; return, end
s = tabloya(TK, {'asama','sinama','beklenen','bulunan','sinir'}, {'Bölüm','Sınama','Beklenen','Bulunan','Sınır'}, {'%s','%s','%.6g','%.6g','%.2g'});
end
function T = oran(T) %#ok<DEFNU>
y = @(x) floor(1000*x + 0.5 + 1e-9)/10;
if any(strcmp(T.Properties.VariableNames, 'Delta_s')), z = {'arızasız';'arızalı'};  T.ariza = z(double(T.ariza) + 1); end
for a = {'hepsi','dusey','x','vx','th'}
    T.(['m_' a{1}]) = arrayfun(@(o,l,u) sprintf('%.1f [%.1f, %.1f]', y(o), y(l), y(u)), T.(['oran_' a{1}]), T.(['alt_' a{1}]), T.(['ust_' a{1}]), 'UniformOutput', false);
end
end
function T = yuzde(T, c) %#ok<DEFNU>
for a = c, T.(a{1}) = 100*T.(a{1}); end
end
function s = yanyana(T) %#ok<DEFNU>
n = height(T)/2;  y = @(x) floor(1000*x + 0.5 + 1e-9)/10;
s = ['| Durum | Varmayan | Hepsi (%) | Düşey hız (%) | x (%) | Yatay hız (%) | Açı (%) |' newline '|---|---|---|---|---|---|---|'];
for i = 1:n
    a = T(i,:);  b = T(n+i,:);  s = [s newline sprintf('| %s | %d / **%d** |', a.durum{1}, a.varmayan, b.varmayan)]; %#ok<AGROW>
    for c = {'hepsi','dusey','x','vx','th'}, s = [s sprintf(' %.1f / **%.1f** |', y(a.(['oran_' c{1}])), y(b.(['oran_' c{1}])))]; end %#ok<AGROW>
end
end
function s = esli_t(E) %#ok<DEFNU>
s = tabloya(yuzde(E, {'once','sonra','fark','yari_aralik'}), {'karsilastirma','once','sonra','fark','yari_aralik','kazanilan','kaybedilen'}, {'Karşılaştırma','Önce (%)','Sonra (%)','Fark (yüzde puan)','%95 yarı aralık','Kazanılan','Kaybedilen'}, {'%s','%.2f','%.2f','%+.2f','%.2f','%d','%d'});
end
