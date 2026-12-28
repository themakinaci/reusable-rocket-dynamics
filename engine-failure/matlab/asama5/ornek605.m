function T = ornek605(r, p)
%ORNEK605  ornek60.m'nin kopyası: x_plan inişin kendi planıdır (p.xb, p.vb).
% Yörüngeyi saniyede 60 örnekle verir; son satır bitiş anıdır.
%   Konum üçüncü derece Hermite, öbürleri doğrusal. Yinelenen anlarda (evre sınırı) sonraki değer alınır.
t = (0:floor(r.t(end)*60))'/60;  if r.t(end) - t(end) > 1e-9, t(end+1) = r.t(end); end
i1 = find(diff(r.t) > 0);  x = r.t(i1);              % sıfırdan uzun aralıkların başları
i = i1(min(max(discretize(min(t, r.t(end)), [x; r.t(end)]), 1), numel(i1)));
h = r.t(i+1) - r.t(i);  s = (t - r.t(i))./h;  S = r.S;
her = @(a, b) (1+2*s).*(1-s).^2.*S(i,a) + s.*(1-s).^2.*h.*S(i,b) + s.^2.*(3-2*s).*S(i+1,a) + s.^2.*(s-1).*h.*S(i+1,b);
dog = @(v) v(i) + s.*(v(i+1) - v(i));
xp = zeros(size(t));  yp = xp;
for j = 1:numel(t), [xp(j), ~, ~, yp(j)] = plan5(t(j), 1 + (t(j) > p.t_p), p); end
yp = max(yp, 0);                                     % yere varan plan sıfırda gösterilir
y = her(2, 4);  if abs(y(end)) < 1e-6, y(end) = 0; end
T = array2table(round([t her(1,3) y dog(S(:,3)) dog(S(:,4)) dog(r.u) dog(S(:,7))*180/pi r.n(i) xp yp], 6) + 0, ...
    'VariableNames', {'t','x','y','vx','vy','u','th_derece','calisan_motor','x_plan','y_plan'});
end
