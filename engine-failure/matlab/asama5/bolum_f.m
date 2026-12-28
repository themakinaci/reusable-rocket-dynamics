function K = bolum_f()
%BOLUM_F  5a ve 5b şekilleri; 5e'nin toplu çözücüsünün ode45 ile sınanması.
o = ortak5();  p = o.p;  G = o.oku();  for a = fieldnames(G)', G.(a{1}) = G.(a{1})(:)'; end
G = o.yeni(G);  K = table();  F = table();
for w = [0.75 1.5], for D = [0 1 2]
    q = p;  q.w = w;  q.Kp = w^2;  q.Kd = sqrt(2)*w;  q.Ki = 0.2*(w/1.5)^3;  q.t_x = q.t_p - D;  [q, H] = o.durum(q, G, {2.5, true, 'PI', false});
    for b = fieldnames(H)', H.(b{1}) = H.(b{1})(1:10); end
    R = toplu5(q, H, 2.5e-3);
    for j = 1:10
        r = q;  for b = setdiff(fieldnames(H)', {'inis_no'}), r.(b{1}) = H.(b{1})(j); end
        c = coz5(r);  F = [F; table(w, D, j, R.vy(j)-c.vy, R.x(j)-c.x, R.vx(j)-c.vx, R.th(j)-c.th, 'VariableNames', {'w','Delta_s','inis_no','fark_v','fark_x','fark_vx','fark_th'})]; %#ok<AGROW>
    end
end, end
for a = {'fark_v','fark_x','fark_vx','fark_th'}, K = sina(K, '5e', ['ode45 ile toplu çözücü (2.5 ms), 60 iniş, w = 0.75 ve 1.5, Delta = 0, 1, 2: en büyük ' a{1}], max(abs(F.(a{1}))), 0, 1e-2); end
writetable(F, fullfile(o.kok, 'ode45_5e.csv'));  save(fullfile(o.kok, 'f.mat'), 'K', 'F');
f = sekil(1200, 480);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
ax = nexttile(tl);  bicimle(ax, 'Yatay plan (x_b, v_b)', 't (s)', 'x_{plan} (m)');  C = [50 0; 25 -2; 75 2; 100 2];  rn = {'#666666','#257de0','#f47230','#00b894'};  t = linspace(0, p.t_p, 400);  l = gobjects(1,4);
for i = 1:4, q = p;  q.xb = C(i,1);  q.vb = C(i,2);  l(i) = plot(ax, t, arrayfun(@(z) plan5(z,1,q), t), 'Color', rn{i}, 'LineWidth', 2); end
legend(ax, l, {'50 m, 0 (eski plan)','25 m, -2 m/s','75 m, 2 m/s','100 m, 2 m/s'}, 'Box', 'off', 'Location', 'northeast');
ax = nexttile(tl);  bicimle(ax, 'Planın gerektirdiği açı, 2000 girdi', 'Açı (derece)', 'İniş sayısı');
histogram(ax, atand(ivme_enb(G.xb, G.vb, p.t_p)/(p.a_d + p.g)), 0:0.5:16, 'FaceColor', '#257de0', 'EdgeColor', 'w', 'FaceAlpha', 1);  xline(ax, 15, '--k', 'sınır 15°', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');  xlim(ax, [0 16]);
kaydet(f, fullfile(o.kok, 'plan_5a.png'));
f = sekil(1200, 480);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  a1 = nexttile(tl);  bicimle(a1, 'Yörünge (12 tek iniş)', 'x (m)', 'y (m)');  a2 = nexttile(tl);  bicimle(a2, 'Açı', 't (s)', '\theta (derece)');
x0 = [25 50 75 100];  st = {'--','-',':'};  v = [-2 0 2];  l = gobjects(1,4);
for i = 1:4, for j = 1:3
    r = p;  r.A = 2.5*p.g;  r.tau = 0.1;  r.x0 = x0(i);  r.vx0 = v(j);  r.xb = x0(i);  r.vb = v(j);  c = coz5(r);  h = plot(a1, c.S(:,1), c.S(:,2), st{j}, 'Color', rn{i}, 'LineWidth', 1.6);  if j == 2, l(i) = h; end
    plot(a2, c.t, rad2deg(c.S(:,7)), st{j}, 'Color', rn{i}, 'LineWidth', 1.6);
end, end
legend(a1, l, {'x_0 = 25 m','50 m','75 m','100 m'}, 'Box', 'off', 'Location', 'northwest');  yline(a2, [-15 15], ':k');  ylim(a2, [-17 17]);
text(a2, 0.5, 13.3, 'kesikli: v_{x0} = -2, düz: 0, noktalı: 2 m/s', 'FontSize', 11);
kaydet(f, fullfile(o.kok, 'tek_inis_5b.png'));  disp(varfun(@(x) max(abs(x)), F, 'GroupingVariables', {'w','Delta_s'}));
end
