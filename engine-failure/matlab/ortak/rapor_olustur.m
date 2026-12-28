function rapor_olustur(kok)
%RAPOR_OLUSTUR  rapor_sablon.txt içindeki <<ifade>> yerlerini koşu çıktılarından hesaplayıp RAPOR.md yazar.
p = veri();  g = p.g; %#ok<NASGU>
for i = 1:4, a{i} = load(fullfile(kok, sprintf('asama%d', i), 'sonuc.mat')); end %#ok<AGROW>
a1 = a{1};  a2 = a{2};  a3 = a{3};  a4 = a{4}; %#ok<NASGU>
K = [a1.K; a2.K; a3.K; a4.K];  TK = K(strcmp(K.sonuc, 'TUTMADI'), :);
writetable(K, fullfile(kok, 'butun_sinamalar.csv'));
% kısa seçiciler
S1 = @(k, al, y, w) a1.T(strcmp(a1.T.kosul,k) & a1.T.alfa==al & strcmp(a1.T.yasa,y) & (a1.T.w==w | strcmp(y,'G')) & a1.T.plan_surer, :); %#ok<NASGU>
S4 = @(ku, A, ar, y, yd) a4.T(a4.T.kural==ku & a4.T.A_g==A & a4.T.ariza==ar & strcmp(a4.T.yasa,y) & a4.T.yedek==yd, :); %#ok<NASGU>
yz = @(x) sprintf('%.1f', floor(1000*x + 0.5 + 1e-9)/10); %#ok<NASGU>
enb = @(K, d) max(abs(K.bulunan(contains(K.sinama, d)) - K.beklenen(contains(K.sinama, d)))); %#ok<NASGU>
O = readtable(fullfile(kok, 'asama4', 'inisler.csv'));
sure = @(ku, f) f(O.t_s(O.kural==ku & O.A_g==2 & O.ariza==0 & strcmp(O.yasa,'PI') & O.yedek==0 & O.vardi==1)); %#ok<NASGU>
s = strrep(fileread(fullfile(kok, 'ortak', 'rapor_sablon.txt'), 'Encoding', 'UTF-8'), sprintf('\r\n'), newline);
[ifade, parca] = regexp(s, '<<(.*?)>>', 'tokens', 'split');  c = parca{1};
for i = 1:numel(ifade)
    try d = eval(ifade{i}{1}); catch h, error('Şablon ifadesi: %s\n%s', ifade{i}{1}, h.message); end
    c = [c strrep(char(d), '| NaN |', '| - |') parca{i+1}]; %#ok<AGROW>
end
f = fopen(fullfile(kok, 'RAPOR.md'), 'w', 'n', 'UTF-8');  fwrite(f, unicode2native(c, 'UTF-8'));  fclose(f);
fprintf('RAPOR.md yazıldı: %d sınama, %d tutmadı.\n', height(K), height(TK));
end
function s = tutmayan(TK) %#ok<DEFNU>
if isempty(TK), s = 'Tutmayan sınama yoktur.'; return, end
s = tabloya(TK, {'asama','sinama','beklenen','bulunan','sinir'}, {'Aşama','Sınama','Beklenen','Bulunan','Sınır'}, {'%s','%s','%.6g','%.6g','%.2g'});
end
function T = oran(T) %#ok<DEFNU>
% Yüzde olarak "oran [alt, üst]" yazımı
for a = {'hepsi','dusey','x','vx','th'}
    y = @(x) floor(1000*x + 0.5 + 1e-9)/10;
    T.(['m_' a{1}]) = arrayfun(@(o,l,u) sprintf('%.1f [%.1f, %.1f]', y(o), y(l), y(u)), T.(['oran_' a{1}]), T.(['alt_' a{1}]), T.(['ust_' a{1}]), 'UniformOutput', false);
end
T.ad = arrayfun(@(i) sprintf('%.1fg, %s, %s%s', T.A_g(i), sec(T.ariza(i)), T.yasa{i}, repmat(', yedekli', 1, T.yedek(i))), (1:height(T))', 'UniformOutput', false);
end
function s = sec(b)
if b, s = 'arızalı'; else, s = 'arızasız'; end
end
function T = taEkle(T) %#ok<DEFNU>
T.ta = arrayfun(@(x) strrep(sprintf('%.3g', x), 'Inf', 'yok'), T.t_a_s, 'UniformOutput', false);
end
function s = tablo1d(T, uz) %#ok<DEFNU>
% Yasalar yan yana: varış hızı / süre / en büyük itki
s = ['| Koşul | alfa | w (1/s) | G: v, t, u/g | P: v, t, u/g | PI: v, t, u/g |' newline '|---|---|---|---|---|---|'];
h = @(q) hucre(q);
for k = {'i','ii','iii'}, for al = [1.5 1.7], for w = [0.5 1 1.5 2]
    b = strcmp(T.kosul, k{1}) & T.alfa == al;
    G = T(b & strcmp(T.yasa,'G'), :);  P = T(b & strcmp(T.yasa,'P') & T.w == w & T.plan_surer == uz, :);  I = T(b & strcmp(T.yasa,'PI') & T.w == w & T.plan_surer == uz, :);
    s = [s newline sprintf('| %s | %.1f | %.1f | %s | %s | %s |', k{1}, al, w, h(G), h(P), h(I))]; %#ok<AGROW>
end, end, end
end
function s = hucre(q)
if strcmp(q.bitis{1}, 'VARMADI'), s = sprintf('VARMADI (y = %.3f m)', q.y_son_m); return, end
s = sprintf('%.3f, %.2f, %.3f', q.v_ms, q.t_s, q.u_enb_g);  if q.y_son_m > 0, s = [s sprintf(' (y = %.3f m''de durdu)', q.y_son_m)]; end
end
function s = tablo3b(T) %#ok<DEFNU>
s = ['| t_a (s) | 2g: v (m/s) | 2g: x (m) | 2g: yatay hız (m/s) | 2g: açı (derece) | 2.5g: v | 2.5g: x | 2.5g: yatay hız | 2.5g: açı | 3g: v |' newline '|' repmat('---|', 1, 10)];
T = T(T.kural == 2, :);  ta = unique(T.t_a_s);
for t = ta'
    q = arrayfun(@(A) T(T.A_g == A & T.t_a_s == t, :), [2 2.5 3], 'UniformOutput', false);
    ad = sprintf('%.4g', t);  if isinf(t), ad = 'arıza yok'; end
    s = [s newline sprintf('| %s | %.3f | %.3f | %.3f | %.2f | %.3f | %.3f | %.3f | %.2f | %.3f |', ad, q{1}.v_ms, q{1}.x_m, q{1}.vx_ms, q{1}.th_derece, q{2}.v_ms, q{2}.x_m, q{2}.vx_ms, q{2}.th_derece, q{3}.v_ms)]; %#ok<AGROW>
end
end
function s = tablo_kural(T) %#ok<DEFNU>
s = ['| Durum | Varmayan | Hepsi (%) | Düşey hız (%) | x (%) | Yatay hız (%) | Açı (%) |' newline '|---|---|---|---|---|---|---|'];
T = oran(T);  n = height(T)/2;  y = @(x) floor(1000*x + 0.5 + 1e-9)/10;
for i = 1:n
    a = T(i+n,:);  b = T(i,:);
    s = [s newline sprintf('| %s | %d / **%d** | %.1f / **%.1f** | %.1f / **%.1f** | %.1f / **%.1f** | %.1f / **%.1f** | %.1f / **%.1f** |', b.ad{1}, a.varmayan, b.varmayan, ...
        y(a.oran_hepsi), y(b.oran_hepsi), y(a.oran_dusey), y(b.oran_dusey), y(a.oran_x), y(b.oran_x), y(a.oran_vx), y(b.oran_vx), y(a.oran_th), y(b.oran_th))]; %#ok<AGROW>
end
end
function T = a4T(a) %#ok<DEFNU>
T = birles(a.N, a.T);
end
function T = a4z(a) %#ok<DEFNU>
T = birles(a.z, a.T);
end
function N = birles(N, T)
% oran() için gereken sütunları ekler, yalnız düşey öncelik kuralını bırakır
for c = T.Properties.VariableNames, if startsWith(c{1}, {'oran_','alt_','ust_'}), N.(c{1}) = T.(c{1}); end, end
N = N(N.kural == 2, :);
end
function Q = yuzdeQ(Q) %#ok<DEFNU>
for c = {'hepsi_2g','x_2g','vx_2g','th_2g','hepsi_2_5g_arizali'}, Q.(c{1}) = 100*Q.(c{1}); end
Q.x0_hatasi_m = strrep(Q.x0_hatasi_m, '15 - Inf', '15 ve üstü');
end
function E = yuzdeE(E) %#ok<DEFNU>
E.fark = 100*E.fark;  E.yari_aralik = 100*E.yari_aralik;
end
