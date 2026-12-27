function T = ornekle(r, g)
%ORNEKLE  60 Hz örnekler; ateşleme anındaki itki sıçraması korunur.
t = (0:floor(r.t_son*60))'/60;
if r.t_son - t(end) > 1e-9, t(end+1) = r.t_son; end
ek = [true; diff(r.t) > 0];                       % yinelenen anlarda sonuncuyu tut
ek = [ek(2:end); true];
x = r.t(ek);  Y = r.y(ek);  V = r.v(ek);  U = r.u(ek);  M = r.m(ek);
i = min(max(discretize(min(t, x(end)), x), 1), numel(x)-1);
h = x(i+1) - x(i);  s = (t - x(i))./h;
her = @(a, b, da, db) (1+2*s).*(1-s).^2.*a + s.*(1-s).^2.*h.*da + s.^2.*(3-2*s).*b + s.^2.*(s-1).*h.*db;
y = her(Y(i), Y(i+1), -V(i), -V(i+1));
v = her(V(i), V(i+1), g-U(i), g-U(i+1));
u = U(i) + s.*(U(i+1)-U(i));
m = M(i) + s.*(M(i+1)-M(i));
atesleme = double(t >= r.t_ates);
T = table(round(t,6), round(y,6)+0, round(v,6)+0, round(u,6), round(m,6), atesleme, ...
    'VariableNames', {'t','y','v','u','m','atesleme'});
end
