function K = bolum_ab()
%BOLUM_AB  5a: polinomun sınanması ve gereken açı; 5b: tek inişler.
o = ortak5();  p = o.p;  g = p.g;  T = p.t_p;  K = table();
C = [50 0; 25 -2; 100 2; -30 1.5; 10 -20/T; 0 1; 50 -100/T];     % son satır c5 = 0 durumu
f = zeros(1,6);  fa = 0;  fi = 0;  fm = 0;  h = 1e-3;
for i = 1:size(C,1)
    q = p;  q.xb = C(i,1);  q.vb = C(i,2);  P = @(t) al(t, q);
    c3 = -10*q.xb-6*q.vb*T;  c4 = 15*q.xb+8*q.vb*T;  c5 = -6*q.xb-3*q.vb*T;
    a = P(0);  b = [q.xb+q.vb*T+c3+c4+c5, (q.vb*T+3*c3+4*c4+5*c5)/T, (6*c3+12*c4+20*c5)/T^2];   % uçta polinomun kendisi
    f = max(f, abs([a - [q.xb q.vb 0], b]));
    for t = linspace(0.5, T-0.5, 40)
        x = [P(t-h); P(t); P(t+h)];
        fa = max(fa, abs((x(3,1)-x(1,1))/(2*h) - x(2,2)));  fi = max(fi, abs((x(3,2)-x(1,2))/(2*h) - x(2,3)));
    end
    s = linspace(0, 1, 2e6+1);  m = max(abs(6*c3*s + 12*c4*s.^2 + 20*c5*s.^3))/T^2;  fm = max(fm, abs(m - ivme_enb(q.xb, q.vb, T)));
end
ad = {'x(0) = x_b (m)','x''(0) = v_b (m/s)','x''''(0) = 0 (m/s^2)','x(t_p) = 0 (m)','x''(t_p) = 0 (m/s)','x''''(t_p) = 0 (m/s^2)'};
for i = 1:6, K = sina(K, '5a', ['koşul ' ad{i} ', 7 örnekte en büyük hata'], f(i), 0, 1e-10); end
K = sina(K, '5a', 'hız ile konumun sayısal türevi, en büyük fark (m/s)', fa, 0, 1e-5);
K = sina(K, '5a', 'ivme ile hızın sayısal türevi, en büyük fark (m/s^2)', fi, 0, 1e-5);
K = sina(K, '5a', 'en büyük ivme, formül ile 2 milyon noktalı ağ (m/s^2)', fm, 0, 1e-9);
K = sina(K, '5a', 'v_b = 0, x_b = 50: (10/sqrt(3)) x_b/t_p^2 (m/s^2)', ivme_enb(50, 0, T), 10/sqrt(3)*50/T^2, 1e-12);
G = o.yeni(yatir(o.oku()));  a = ivme_enb(G.xb, G.vb, T);  aci = atand(a/(p.a_d + g));
q = @(v, r) interp1(linspace(0,1,numel(v)), sort(v), r);
AC = table([0;0.05;0.25;0.5;0.75;0.95;0.99;1], q(aci, [0;0.05;0.25;0.5;0.75;0.95;0.99;1]), 'VariableNames', {'dilim','aci_derece'});
asan = nnz(aci > 15);

% ---- 5b ----
L = {};  Tb = table();
for x0 = [25 50 75 100], for v = [-2 0 2]
    r = p;  r.A = 2.5*g;  r.tau = 0.1;  r.x0 = x0;  r.vx0 = v;  r.xb = x0;  r.vb = v;  L{end+1} = r; %#ok<AGROW>
end, end
H = toplu_girdi(L);  H.xb = H.x0;  H.vb = H.vx0;  r = p;  r.A = 2.5*g;  R = toplu5(r, H, 1.25e-3);
for i = 1:12
    c = coz5(L{i});  q1 = L{i};
    Tb = [Tb; table(q1.x0, q1.vx0, atand(ivme_enb(q1.xb, q1.vb, T)/(p.a_d+g)), c.v_es, c.x, c.vx, c.th, c.t_son, c.aci_sinirda, R.vy(i)-c.vy, R.x(i)-c.x, R.vx(i)-c.vx, R.th(i)-c.th, R.t(i)-c.t_son, {c.neden}, 'VariableNames', ...
        {'x0_m','vx0_ms','plan_aci_derece','v_ms','x_m','vx_ms','th_derece','t_s','aci_sinirda_s','fark_v','fark_x','fark_vx','fark_th','fark_t','bitis'})]; %#ok<AGROW>
end
fa = {'fark_v','fark_x','fark_vx','fark_th','fark_t'};
for i = 1:5, K = sina(K, '5b', ['ode45 ile RK4, 12 iniş, en büyük fark: ' fa{i}], max(abs(Tb.(fa{i}))), 0, 1e-3); end
writetable(AC, fullfile(o.kok, 'gereken_aci_5a.csv'));  writetable(Tb, fullfile(o.kok, 'tek_inis_5b.csv'));
save(fullfile(o.kok, 'ab.mat'), 'K', 'AC', 'asan', 'Tb');  disp(AC); disp(asan); disp(Tb);
end
function v = al(t, q)
[x, d, a] = plan5(t, 1, q);  v = [x d a];
end
function G = yatir(G)
for a = fieldnames(G)', G.(a{1}) = G.(a{1})(:)'; end
end
