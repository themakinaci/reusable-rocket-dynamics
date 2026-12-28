function K = bolum_e()
%BOLUM_E  5e: kazanç w ve yatay planın erken bitişi Delta; seçim tohum 1, sonuç tohum 2.
o = ortak5();  p = o.p;  dt = 2.5e-3;  W = [0.5 0.75 1 1.5 2];  DD = [0 1 2];  K = table();  durum = o.durum;
G = o.oku();  for a = fieldnames(G)', G.(a{1}) = G.(a{1})(:)'; end
G = o.yeni(G);  M = numel(G.k);  KR = table();
for w = W
    Ki = 0.2*(w/1.5)^3;  g1 = @(t, k) max(real(roots([t 1 k*sqrt(2)*w k*w^2 k*Ki])));  si = @(t, k) k*w^2*(sqrt(2)*w - t*w^2);
    KR = [KR; table(w, Ki, si(max(G.tau), min(G.k)), g1(max(G.tau), min(G.k)), Ki < si(max(G.tau), min(G.k)), si(max(G.tau_th), 1), g1(max(G.tau_th), 1), Ki < si(max(G.tau_th), 1), 'VariableNames', ...
        {'w','Ki','Ki_sinir_tau','kok_tau','kararli_tau','Ki_sinir_tau_th','kok_tau_th','kararli_tau_th'})]; %#ok<AGROW>
    K = sina(K, '5e', sprintf('w=%.2f: Routh kararı ile kök kararı (tau ve tau_th en büyükken)', w), double(g1(max(G.tau),min(G.k)) < 0) + 2*double(g1(max(G.tau_th),1) < 0), double(KR.kararli_tau(end)) + 2*double(KR.kararli_tau_th(end)), 0);
end
L = {};  for ar = [true false], for D = DD, for w = W, L(end+1,:) = {w, D, ar}; end, end, end %#ok<AGROW>
R = kos(p, G, L, dt, durum);  T = tablo(o, L, R);
A = T(T.ariza, :);  [~, i] = max(A.oran_hepsi);  en = struct('w', A.w(i), 'D', A.Delta_s(i), 'oran', A.oran_hepsi(i));
% İkinci küme: tohum 2, aynı dağılımlar ve sıra
rng(2, 'twister');  G2 = struct('gecikme', 0.5*rand(1,M));  G2.tau = 0.05 + 0.25*rand(1,M);  G2.tau_th = 0.3 + 0.4*rand(1,M);  G2.k = 1 + 0.02*randn(1,M);  G2.ar = 0.3*randn(1,M);
G2.x0 = 50 + 10*randn(1,M);  G2.vx0 = randn(1,M);  G2.bx = 0.5*randn(1,M);  G2.by = 0.2*randn(1,M);  G2.t_a = p.t_p*rand(1,M);
C = struct2cell(G2);  writetable(array2table([(1:M)' cell2mat(C)'], 'VariableNames', ['inis_no'; fieldnames(G2)]), fullfile(o.kok, 'girdiler_tohum2.csv'));
G2 = o.yeni(G2);  L2 = {1.5,0,true; en.w,en.D,true; 1.5,0,false; en.w,en.D,false};
Z = kos(p, G2, L2, dt, durum);  T2 = tablo(o, L2, Z);  ZZ = kos(p, G2, L2, dt/2, durum);
for i = 1:4, [~, a] = o.olcut(Z{i});  [~, b] = o.olcut(ZZ{i});  K = sina(K, '5e', sprintf('tohum 2, w=%.2f Delta=%d arıza=%d: 2.5 ile 1.25 ms adım, sonucu değişen iniş', L2{i,1}, L2{i,2}, L2{i,3}), nnz(a ~= b), 0, 0); end
E2 = table();  ad = {'arızalı','arızasız'};  ol = {'düşey hız','x','yatay hız','açı'};
for c = 1:2
    [B1, h1] = o.olcut(Z{2*c});  [B0, h0] = o.olcut(Z{2*c-1});  E2 = [E2; o.esli([ad{c} ', dört ölçüt'], h1, h0)]; %#ok<AGROW>
    for j = 1:4, E2 = [E2; o.esli([ad{c} ', ' ol{j}], B1(j,:), B0(j,:))]; end %#ok<AGROW>
end
writetable(KR, fullfile(o.kok, 'kararlilik_5e.csv'));  writetable(T, fullfile(o.kok, 'tarama_5e.csv'));  writetable(T2, fullfile(o.kok, 'tohum2_5e.csv'));  writetable(E2, fullfile(o.kok, 'tohum2_esli_5e.csv'));
save(fullfile(o.kok, 'e.mat'), 'K','KR','T','T2','E2','en');
harita5(o, T, W, DD);
disp(KR); disp(T(:,[1:5 8 11 14 17])); disp(en); disp(T2(:,[1:7 8 11 14 17])); disp(E2);
end
function R = kos(p, G, L, dt, durum)
R = cell(1, size(L,1));
parfor i = 1:size(L,1)
    q = p;  w = L{i,1};  q.w = w;  q.Kp = w^2;  q.Kd = sqrt(2)*w;  q.Ki = 0.2*(w/1.5)^3;  q.t_x = q.t_p - L{i,2};
    [q, H] = durum(q, G, {2.5, L{i,3}, 'PI', false});  R{i} = toplu5(q, H, dt);
end
end
function T = tablo(o, L, R)
T = table();
for i = 1:size(L,1)
    [B, h] = o.olcut(R{i});  s = table(L{i,1}, L{i,2}, L{i,3}, nnz(~R{i}.vardi), 'VariableNames', {'w','Delta_s','ariza','varmayan'});  V = [h; B];  ad = {'hepsi','dusey','x','vx','th'};
    for j = 1:5, [x, a, u] = o.wilson(V(j,:));  s.(['oran_' ad{j}]) = x;  s.(['alt_' ad{j}]) = a;  s.(['ust_' ad{j}]) = u; end
    T = [T; s]; %#ok<AGROW>
end
end
