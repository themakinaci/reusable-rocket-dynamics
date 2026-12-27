function asama2()
%ASAMA2  Yakıt azaldıkça hafifleyen gemi: m' = -T/c, u = T/m.
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(fileparts(kok), 'ortak'));
onbellek();  yor = fullfile(fileparts(kok), 'yorunge');
p = veri();  g = p.g;  c = p.c;  p.kutle = true;
p.gecikme = 0;  p.kip = 1;
[h, tf, sf] = tam_durus(p);
p.h_ates = h;
m = 'inis_asama2';
kur_inis(kok, m, struct('yasa', 'itki', 'motor', 'kutle'), rmfield(p, 'kutle'));
L = {p, p, p, p, p};
L{2}.gecikme = 0.1;                                   % 2b
L{3}.h_ates = p.h_b;                                  % 2c
L{4}.h_ates = p.h_alfa(1.7);  L{4}.gecikme = 0.1;  L{4}.kip = 2;   % 2d
L{5} = L{4};  L{5}.kutle = false;                     % sabit kütleli Durum C (yalnız ode45)
S = kos_sim(m, L(1:4));
for i = 5:-1:1, O(i) = coz_inis(L{i}); end

K = table();
% ---- Kapalı çözümler ----
kur = zeros(4,3);                                     % y_son, v_son, t_son
kur(1,:) = [0 0 tf];
[kur(2,1), kur(2,2), kur(2,3)] = tam_itki_bitis(h, 0.1, p);
[kur(3,1), kur(3,2), kur(3,3)] = tam_itki_bitis(p.h_b, 0, p);
v = sqrt(p.E0 - 2*g*p.h_alfa(1.7)) + g*0.1;  t0 = (v - p.v0)/g;
yC = p.y0 - p.v0*t0 - g*t0^2/2;  aC = v^2/(2*yC);  sC = v/aC;
kur(4,:) = [0 0 t0+sC];
mk = [p.m0 - p.T_enb*sf/c; p.m0 - p.T_enb*(kur(2,3)-S(2).t_ates)/c; p.m0 - p.T_enb*(kur(3,3)-S(3).t_ates)/c; p.m0*exp(-(aC+g)*sC/c)];
ad = {'2a','2b','2c','2d'};
T = table(ad', cellfun(@(q) q.h_ates, L(1:4))', cellfun(@(q) q.gecikme, L(1:4))', [S.t_ates]', [S.t_son]', [S.y_son]', [S.v_son]', {S.neden}', ...
    [S.u_enb]'/g, [S.m_son]', 1000*(p.m0-[S.m_son]'), kur(:,3), kur(:,1), kur(:,2), 1000*(p.m0-mk), ...
    [O(1:4).t_son]', [O(1:4).y_son]', [O(1:4).v_son]', 1000*(p.m0-[O(1:4).m_son]'), 'VariableNames', ...
    {'durum','h_ates_m','gecikme_s','t_ates_s','t_son_s','y_son_m','v_son_ms','bitis','u_enb_g','m_son_t','yakit_kg', ...
     'kuram_t_son','kuram_y_son','kuram_v_son','kuram_yakit_kg','ode_t_son','ode_y_son','ode_v_son','ode_yakit_kg'});
for i = 1:4
    K = sina(K, ad{i}, 'bitiş yüksekliği, kapalı çözüm (m)', S(i).y_son, kur(i,1), 1e-4);
    K = sina(K, ad{i}, 'bitiş hızı, kapalı çözüm (m/s)', S(i).v_son, kur(i,2), 1e-3);
    K = sina(K, ad{i}, 'bitiş anı, kapalı çözüm (s)', S(i).t_son, kur(i,3), 1e-3);
    K = sina(K, ad{i}, 'yakıt, kapalı çözüm (kg)', T.yakit_kg(i), T.kuram_yakit_kg(i), 0.5);
end
sol = c*log(p.m0./[S.m_son]);  sag = p.v0 + g*[S.t_son] - [S.v_son];
for i = 1:4
    K = sina(K, ad{i}, 'c ln(m0/m_f) = v0 + g t_f - v_f (m/s)', sol(i), sag(i), 1e-5);
end
% ---- 2d: yörünge sabit kütleli Durum C ile aynı mı ----
f = S(4).t <= min(S(4).t_son, O(5).t_son);
[to, ii] = unique(O(5).t);
yf = max(abs(interp1(to, O(5).y(ii), S(4).t(f), 'pchip') - S(4).y(f)));
vf = max(abs(interp1(to, O(5).v(ii), S(4).t(f), 'linear') - S(4).v(f)));
K = sina(K, '2d', 'sabit kütleli Durum C ile en büyük y farkı (m)', yf, 0, 1e-3);
K = sina(K, '2d', 'sabit kütleli Durum C ile en büyük v farkı (m/s)', vf, 0, 1e-3);
K = sina(K, '2', 'Simulink-ode45 en büyük bitiş hızı farkı (m/s)', max(abs([S.v_son]-[O(1:4).v_son])), 0, 1e-3);
K = sina(K, '2', 'Simulink-ode45 en büyük bitiş anı farkı (s)', max(abs([S.t_son]-[O(1:4).t_son])), 0, 1e-3);
K = sina(K, '2', 'Simulink-ode45 en büyük bitiş yüksekliği farkı (m)', max(abs([S.y_son]-[O(1:4).y_son])), 0, 1e-3);
K = sina(K, '2', 'Kaçırılan yere değme sayısı', nnz(strcmp([{S.neden} {O.neden}], 'ATLAMA')), 0, 0);

% ---- Sabit A ile karşılaştırma (u = 2g sabit, yakıt m0(1-exp(-A s/c))) ----
sA = sqrt(p.E0 - 2*g*p.h_b)/(p.A-g);  tA = (sqrt(p.E0 - 2*g*p.h_b)-p.v0)/g + sA;
kars = table({'Hafifleyen gemi, T sabit'; 'Sabit A = 2g'}, [h; p.h_b], [tf; tA], [sf; sA], [T.yakit_kg(1); 1000*p.m0*(1-exp(-p.A*sA/c))], ...
    'VariableNames', {'model','h_ates_m','sure_s','fren_s','yakit_kg'});
pay = struct('T2d', max(S(4).u.*S(4).m)/p.T_enb, 'yf', yf, 'vf', vf, 'u_son_2a', S(1).u(end)/g, ...
    'gB', sqrt(2*p.A*sqrt(p.E0-2*g*p.h_b)*0.1 + 0.01*(g^2 + (p.A-g)*g)));

writetable(T, fullfile(kok, 'sonuc.csv'));  writetable(K, fullfile(kok, 'sinama.csv'));  writetable(kars, fullfile(kok, 'karsilastirma.csv'));
save(fullfile(kok, 'sonuc.mat'), 'T', 'K', 'kars', 'pay', 'sol', 'sag');
for i = 1:4, yorunge_yaz(fullfile(yor, ['asama2_' ad{i} '.csv']), S(i), g); end
ciz_yorunge(fullfile(kok, 'yorunge.png'), S, {'2a: tam duruş', '2b: 0.1 s geç', '2c: h_b = 291.743 m', '2d: geri besleme'}, ...
    {'#257de0','#f47230','#00b894','#6a4ce2'}, g, true);
goruntu(kok, m);
disp(T);  disp(kars);  disp(pay);
fprintf('Aşama 2: %d sınama, %d tutmadı.\n', height(K), nnz(strcmp(K.sonuc, 'TUTMADI')));
end

function q = dusus(s, p)
% Tam itkide hız kaybı c ln(m0/m) ve onun integrali
th = p.m0*p.c/p.T_enb;  x = s/th;
q = [-p.c*log1p(-x), p.c*th*((1-x).*log1p(-x) + x)];
end
function [h, tf, s] = tam_durus(p)
vH = @(s) [1 0]*dusus(s, p)' - p.g*s;
Hs = @(s) vH(s)*s + p.g*s^2/2 - [0 1]*dusus(s, p)';
s = fzero(@(s) vH(s)^2 + 2*p.g*Hs(s) - p.E0, [3 15], optimset('TolX', 1e-13));
h = Hs(s);  tf = (vH(s) - p.v0)/p.g + s;
end
function [y, v, t] = tam_itki_bitis(h, d, p)
% h'de karar, d kadar geç tam itki: hangisi önce, v = 0 mı y = 0 mı
v0 = sqrt(p.E0 - 2*p.g*h) + p.g*d;  t0 = (v0 - p.v0)/p.g;
y0 = p.y0 - p.v0*t0 - p.g*t0^2/2;
vs = @(s) v0 + p.g*s - [1 0]*dusus(s, p)';
ys = @(s) y0 - v0*s - p.g*s^2/2 + [0 1]*dusus(s, p)';
s = fzero(vs, [1 15]);
if ys(s) < 0, s = fzero(ys, [0 s]); end
y = ys(s);  v = vs(s);  t = t0 + s;
end
