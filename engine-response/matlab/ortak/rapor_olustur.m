function rapor_olustur(kok)
%RAPOR_OLUSTUR  rapor_sablon.txt içindeki <<ifade>> yerlerini koşu çıktılarından
%   (asama*/sonuc.mat) hesaplayıp RAPOR.md yazar. Raporda elle yazılmış sonuç yoktur.
p = veri(); %#ok<NASGU>
for i = 0:4, a{i+1} = load(fullfile(kok, sprintf('asama%d', i), 'sonuc.mat')); end %#ok<AGROW>
a0 = a{1};  a1 = a{2};  a2 = a{3};  a3 = a{4};  a4 = a{5}; %#ok<NASGU>
K = [a0.K; a1.K; a2.K; a3.K; a4.K];
TK = K(strcmp(K.sonuc, 'TUTMADI'), :); %#ok<NASGU>
c1 = a1.T(strcmp(a1.T.bolum, '1c'), :); %#ok<NASGU>
sat = @(T, k, v) T(find(abs(T.(k) - v) < 1e-9, 1), :); %#ok<NASGU>
% Yüzde, bir ondalık, yarım sıfırdan uzağa: 0.6655 -> 66.6. 2000 inişte oranlar 0.05'in katıdır; sprintf
% tek başına kullanılırsa kayan nokta yüzünden kimi yukarı kimi aşağı yuvarlanır.
yuv = @(x) sign(x).*floor(1000*abs(x) + 0.5 + 1e-12)/10 + 0;      % + 0: -0.0 yazılmasın
yuz = @(x) sprintf('%.1f', yuv(x)); %#ok<NASGU>
tek = a4.E([2 4 6 7 8 9], :);                    % tek tek kapatılan rastgele etkiler
[~, e1] = max(tek.fark_1);  [~, e2] = max(tek.fark_2);  [~, e3] = max(tek.fark_3);  [~, e5] = max(tek.fark_5); %#ok<ASGLU>
Y4 = a4.T;                                       % oranların güven aralıklı yazımı
for e = [1 2 3 5]
    n = sprintf('%d', e);
    Y4.(['m' n]) = arrayfun(@(o, x, y) sprintf('%.1f [%.1f, %.1f]', yuv(o), yuv(x), yuv(y)), ...
        Y4.(['oran_' n]), Y4.(['alt_' n]), Y4.(['ust_' n]), 'UniformOutput', false);
end
E4 = a4.E;
for e = [1 2 3 5]
    n = sprintf('%d', e);
    E4.(['m' n]) = arrayfun(@(d, y) sprintf('%+.1f ± %.1f', yuv(d), yuv(y)), E4.(['fark_' n]), E4.(['yari_' n]), 'UniformOutput', false);
end
B4 = table(a4.T.alfa, 'VariableNames', {'alfa'});
for e = [1 2 3 5]
    n = sprintf('oran_%d', e);
    B4.(n) = arrayfun(@(x, y) sprintf('%.1f / %.1f', yuv(x), yuv(y)), a4.T1000.(n), a4.T.(n), 'UniformOutput', false);
end
B4.y99 = arrayfun(@(x, y) sprintf('%.2f / %.2f', x, y), a4.T1000.y99, a4.T.y99, 'UniformOutput', false);
oz = readtable(fullfile(kok, 'yorunge', 'asama4_ozet.csv'));
kotu = oz(abs(oz.alfa - 1.7) < 1e-9 & oz.v_esdeger_ms > 5, :); %#ok<NASGU>
s = fileread(fullfile(kok, 'ortak', 'rapor_sablon.txt'), 'Encoding', 'UTF-8');
s = strrep(s, sprintf('\r\n'), newline);
[ifade, parca] = regexp(s, '<<(.*?)>>', 'tokens', 'split');
c = parca{1};
for i = 1:numel(ifade)
    d = eval(ifade{i}{1});
    c = [c d parca{i+1}]; %#ok<AGROW>
end
f = fopen(fullfile(kok, 'RAPOR.md'), 'w', 'n', 'UTF-8');  fwrite(f, unicode2native(c, 'UTF-8'));  fclose(f);
writetable(K, fullfile(kok, 'butun_sinamalar.csv'));
fprintf('RAPOR.md yazıldı: %d sınama, %d tutmadı.\n', height(K), height(TK));
end
