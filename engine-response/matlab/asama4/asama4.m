function asama4()
%ASAMA4  Ölçüm hatası ve rastgele inişler (hepsi örnek dağılım, araç verisi değil).
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();  yor = fullfile(fileparts(kok), 'yorunge');
p = veri();  p.y_alt = 0.3;  p.Ts = 0.05;  N = 2000;  nor = 1200;    % en çok 60 s
alfalar = [1.5 1.6 1.7 1.8 1.9];  na = numel(alfalar);
rng(1, 'twister');
G.gecikme = 0.5*rand(1, N);
G.tau     = 0.05 + 0.25*rand(1, N);
G.k       = 1 + 0.02*randn(1, N);
G.sapma   = 0.2*randn(1, N);
G.gy      = 0.1*randn(nor, N);
G.gv      = 0.1*randn(nor, N);
save(fullfile(kok, 'girdiler.mat'), 'G');
% İlk 50 inişin 15 s'lik ölçüm gürültüsü; solve.py bu inişleri birebir yineler.
[orn, ini] = ndgrid(1:300, 1:50);  gy50 = G.gy(1:300, 1:50);  gv50 = G.gv(1:300, 1:50);
writetable(table(ini(:), orn(:), gy50(:), gv50(:), 'VariableNames', {'inis_no','ornek','gurultu_y_m','gurultu_v_ms'}), ...
    fullfile(kok, 'gurultu_ilk50.csv'));
K = table();  esik = [1 2 3 5];

% ---- Bütün alfalar ----
ozet = table();  T = table();  T1000 = table();
for i = 1:na
    if alfalar(i) == 1.7, [R, Y] = inis_toplu(p, G, alfalar(i), 200); else, R = inis_toplu(p, G, alfalar(i)); end
    RR(i) = R; %#ok<AGROW>
    T = [T; istatistik(R, alfalar(i), esik, N)]; %#ok<AGROW>
    T1000 = [T1000; istatistik(R, alfalar(i), esik, 1000)]; %#ok<AGROW>
    ozet = [ozet; table(alfalar(i)*ones(N,1), (1:N)', G.gecikme', G.tau', G.k', G.sapma', R.v_es, R.v_varis, R.y_durma, R.yakit, R.sure, R.t_ates, ...
        'VariableNames', {'alfa','inis_no','gecikme_s','tau_s','itki_carpani','sapma_m','v_esdeger_ms','v_varis_ms','y_durma_m','yakit_kg','sure_s','t_ates_s'})]; %#ok<AGROW>
end
writetable(ozet, fullfile(yor, 'asama4_ozet.csv'));
P60 = cell(200,1);
for i = 1:200
    t = ornekle(Y(i).r, p.g);  P60{i} = [table(i*ones(height(t),1), 'VariableNames', {'inis_no'}) t];
end
writetable(vertcat(P60{:}), fullfile(yor, 'asama4_alfa1.7_ilk200.csv'));

% ---- Simulink: her alfa için ilk 10 iniş ----
m = 'inis_asama4';
q = rmfield(p, {'h_alfa'});  L = {};
tn = (0:nor-1)'*p.Ts;
for i = 1:na
    for j = 1:10
        r = q;  r.h_ates = p.h_alfa(alfalar(i));  r.gecikme = G.gecikme(j);  r.tau = G.tau(j);
        r.k_itki = G.k(j);  r.sapma_y = G.sapma(j);
        r.gur_y = [tn G.gy(:,j)];  r.gur_v = [tn G.gv(:,j)];
        L{end+1} = r; %#ok<AGROW>
    end
end
kur_inis(kok, m, struct('yasa', 'olcum', 'motor', 'hepsi'), L{21});
S = kos_sim(m, L);
sat = [];
for i = 1:na
    for j = 1:10
        s = S((i-1)*10+j);
        ys = max(s.y_son, 0);  vs = max(s.v_son, 0);
        if ys > 1e-6, vs = 0; end
        ves = max(vs, sqrt(2*p.g*ys));
        sat(end+1,:) = [alfalar(i) j RR(i).v_es(j) ves ves-RR(i).v_es(j) RR(i).sure(j) s.t_son s.t_son-RR(i).sure(j) ...
            RR(i).yakit(j) 1000*(p.m0-s.m_son) 1000*(p.m0-s.m_son)-RR(i).yakit(j)]; %#ok<AGROW>
    end
end
SK = array2table(sat, 'VariableNames', {'alfa','inis_no','v_es_toplu','v_es_simulink','v_es_fark','sure_toplu','sure_simulink','sure_fark', ...
    'yakit_toplu','yakit_simulink','yakit_fark'});
for i = 1:na
    f = SK.alfa == alfalar(i);
    K = sina(K, '4', sprintf('alfa=%.1f, 10 iniş, Simulink ile en büyük eşdeğer hız farkı (m/s)', alfalar(i)), max(abs(SK.v_es_fark(f))), 0, 1e-3);
    K = sina(K, '4', sprintf('alfa=%.1f, 10 iniş, Simulink ile en büyük süre farkı (s)', alfalar(i)), max(abs(SK.sure_fark(f))), 0, 1e-3);
    K = sina(K, '4', sprintf('alfa=%.1f, 10 iniş, Simulink ile en büyük yakıt farkı (kg)', alfalar(i)), max(abs(SK.yakit_fark(f))), 0, 0.1);
end
for i = 1:na
    for e = 1:4
        % 1000 iniş 2000 inişin alt kümesidir: iki oranın farkının standart sapması sqrt(p(1-p)/2000)
        o = T.(sprintf('oran_%d', esik(e)))(i);  b = T1000.(sprintf('oran_%d', esik(e)))(i);
        K = sina(K, '4', sprintf('alfa=%.1f, %d m/s oranı, 1000 ile 2000 iniş farkı (sınır 3 standart sapma)', alfalar(i), esik(e)), b, o, 3*sqrt(max(o*(1-o), 1/N)/N));
    end
end

% ---- alfa = 1.7: etkileri tek tek kapat ----
i7 = find(alfalar == 1.7);  z = zeros(size(G.gy));
D = {'Hiçbiri kapalı değil', G, p
     'Gecikme 0', ata(G, 'gecikme', 0), p
     'Gecikme ortalamada (0.25 s)', ata(G, 'gecikme', 0.25), p
     'tau 0', ata(G, 'tau', 1e-9), p
     'tau ortalamada (0.175 s)', ata(G, 'tau', 0.175), p
     'İtki hatası yok (k = 1)', ata(G, 'k', 1), p
     'Yükseklik sapması yok', ata(G, 'sapma', 0), p
     'Yükseklik gürültüsü yok', setfield(G, 'gy', z), p
     'Hız gürültüsü yok', setfield(G, 'gv', z), p
     'Bütün ölçüm hataları yok', setfield(setfield(ata(G, 'sapma', 0), 'gy', z), 'gv', z), p
     'Kütle sabit (yakıt etkisi yok)', G, setfield(p, 'c', 1e12)}; %#ok<SFLD>
E = table();  es0 = RR(i7).v_es;
for i = 1:size(D,1)
    R = inis_toplu(D{i,3}, D{i,2}, 1.7);
    s = istatistik(R, 1.7, esik, N);
    sat = table(D(i,1), 'VariableNames', {'durum'});
    for e = esik
        d = double(R.v_es <= e) - double(es0 <= e);           % aynı inişlerin eşli farkı
        sat.(sprintf('oran_%d', e)) = s.(sprintf('oran_%d', e));
        sat.(sprintf('fark_%d', e)) = mean(d);
        sat.(sprintf('yari_%d', e)) = 1.959964*std(d)/sqrt(N);
    end
    sat.ortanca = s.ortanca;  sat.y99 = s.y99;
    E = [E; sat]; %#ok<AGROW>
end
% Girdilerle ilişki: sıra korelasyonu (alfa = 1.7)
gir = {'gecikme','tau','k','sapma'};  rho = zeros(1,4);
for i = 1:4, rho(i) = sira_kor(G.(gir{i})', es0); end
% Başarısızlığın yönü: yere çarpma mı, yukarıda durma mı
yon = zeros(na, 3);
for i = 1:na
    f = RR(i).v_es > 2;
    yon(i,:) = [mean(f & RR(i).y_durma == 0), mean(f & RR(i).y_durma > 0), mean(RR(i).y_durma > 0)];
end
yon = array2table([alfalar' yon], 'VariableNames', {'alfa','carpma_2ms_ustu','yukarida_durma_2ms_ustu','yukarida_duran_butun'});

writetable(T, fullfile(kok, 'sonuc.csv'));  writetable(T1000, fullfile(kok, 'sonuc_ilk1000.csv'));
writetable(E, fullfile(kok, 'etki_alfa1.7.csv'));  writetable(SK, fullfile(kok, 'simulink_karsilastirma.csv'));
writetable(K, fullfile(kok, 'sinama.csv'));  writetable(yon, fullfile(kok, 'basarisizlik_yonu.csv'));
save(fullfile(kok, 'sonuc.mat'), 'T', 'T1000', 'E', 'SK', 'K', 'rho', 'gir', 'yon', 'N');

% ---- Grafikler ----
renk = {'#84b9f3','#519ced','#257de0','#1b64be','#0a2a5a'};
f = sekil(950, 560);  ax = axes(f);  bicimle(ax, 'Eşdeğer varış hızının dağılımı, 2000 iniş', 'Eşdeğer varış hızı (m/s)', 'Bu hızı aşmayan inişlerin oranı (%)');
bic = {'-','--','-','-.','-'};
for i = 1:na
    c(i) = plot(ax, sort(RR(i).v_es), 100*(1:N)'/N, bic{i}, 'Color', renk{i}, 'LineWidth', 2); %#ok<AGROW>
end
xlim(ax, [0 15]);  ylim(ax, [0 100]);
legend(ax, c, arrayfun(@(x) sprintf('\\alpha = %.1f', x), alfalar, 'UniformOutput', false), 'Location', 'southeast', 'Box', 'off');
kaydet(f, fullfile(kok, 'dagilim.png'));
f = sekil(950, 560);  ax = axes(f);  bicimle(ax, 'Başarı oranı ve %95 güven aralığı', 'Planlama katsayısı \alpha', 'Oran (%)');
rr = {'#257de0','#f47230','#00b894','#6a4ce2'};  is = {'o','s','^','d'};
for e = 1:4
    o = 100*T.(sprintf('oran_%d', esik(e)));  a = 100*T.(sprintf('alt_%d', esik(e)));  u = 100*T.(sprintf('ust_%d', esik(e)));
    cc(e) = errorbar(ax, alfalar' + 0.006*(e-2.5), o, o-a, u-o, ['-' is{e}], 'Color', rr{e}, 'LineWidth', 2, 'MarkerFaceColor', rr{e}, 'MarkerSize', 8); %#ok<AGROW>
end
xlim(ax, [1.45 1.95]);  ylim(ax, [0 105]);
legend(ax, cc, arrayfun(@(x) sprintf('%d m/s''yi aşmayan', x), esik, 'UniformOutput', false), 'Location', 'southwest', 'Box', 'off');
kaydet(f, fullfile(kok, 'basari_orani.png'));
f = sekil(1000, 560);  ax = axes(f);  bicimle(ax, '\alpha = 1.7: bir etki kapatılınca 2 m/s oranındaki değişim', 'Değişim (yüzde puan)', '');
n = height(E)-1;  yy = n:-1:1;
xline(ax, 0, 'Color', '#666666');
errorbar(ax, 100*E.fark_2(2:end), yy, 100*E.yari_2(2:end), 'horizontal', 'o', 'Color', '#257de0', 'MarkerFaceColor', '#257de0', 'MarkerSize', 8, 'LineWidth', 1.5);
set(ax, 'YTick', 1:n, 'YTickLabel', flip(E.durum(2:end)), 'TickLabelInterpreter', 'none', 'YLim', [0.4 n+0.6]);
kaydet(f, fullfile(kok, 'etkiler.png'));
f = sekil(1000, 800);  tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
a1 = nexttile(tl);  bicimle(a1, '\alpha = 1.7: ilk 200 rastgele iniş', 'Zaman (s)', 'y (m)');
a2 = nexttile(tl);  bicimle(a2, '', 'Zaman (s)', 'v (m/s)');
for i = 1:200
    r = Y(i).r;  k = [1:10:numel(r.t) numel(r.t)];
    plot(a1, r.t(k), r.y(k), 'Color', [0.145 0.49 0.878 0.15]);  plot(a2, r.t(k), r.v(k), 'Color', [0.145 0.49 0.878 0.15]);
end
kaydet(f, fullfile(kok, 'yorunge_ilk200.png'));
goruntu(kok, m);
disp(T);  disp(T1000);  disp(E);  disp(yon);  disp(rho);
fprintf('Simulink farkı en çok: v %.2e, t %.2e, yakıt %.2e\n', max(abs(SK.v_es_fark)), max(abs(SK.sure_fark)), max(abs(SK.yakit_fark)));
fprintf('Aşama 4: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end

function G = ata(G, ad, x)
G.(ad) = x*ones(size(G.(ad)));
end
function s = istatistik(R, alfa, esik, n)
v = R.v_es(1:n);  s = table(alfa, n, 'VariableNames', {'alfa','inis'});
z = 1.959964;
for e = esik
    o = mean(v <= e);
    or = (o + z^2/(2*n))/(1 + z^2/n);  ya = z/(1 + z^2/n)*sqrt(o*(1-o)/n + z^2/(4*n^2));   % Wilson aralığı
    s.(sprintf('oran_%d', e)) = o;  s.(sprintf('alt_%d', e)) = or - ya;  s.(sprintf('ust_%d', e)) = or + ya;
end
s.ortanca = yuzdelik(v, 0.5);  s.y99 = yuzdelik(v, 0.99);  s.enb = max(v);
s.yakit_ort = mean(R.yakit(1:n));  s.sure_ort = mean(R.sure(1:n));
end
function q = yuzdelik(v, o)
v = sort(v);  k = 1 + (numel(v)-1)*o;  a = floor(k);  b = min(a+1, numel(v));
q = v(a) + (k-a)*(v(b)-v(a));
end
function r = sira_kor(a, b)
[~, i] = sort(a);  ra(i) = 1:numel(a);  [~, i] = sort(b);  rb(i) = 1:numel(b);
c = corrcoef(ra, rb);  r = c(1,2);
end
