function r = coz_inis(p, rt, at)
%COZ_INIS  Aşama 1-3 problemini Simulink'ten bağımsız, üç evrede ode45 ile çözer.
%   p.h_ates, p.gecikme, p.kip (1 tam itki, 2 geri besleme)
%   p.tau > 0      : u birinci dereceden gecikmeli
%   p.kutle = true : itki T = m u, m' = -T/c, üst sınır T_enb
%   p.u_enaz       : yanan motorun en düşük itki ivmesi
%   Durum: [y; v; u; m]
if nargin < 2, rt = 1e-9;  at = 1e-11; end
if ~isfield(p, 'tau'), p.tau = 0; end
if ~isfield(p, 'kutle'), p.kutle = false; end
if ~isfield(p, 'u_enaz'), p.u_enaz = 0; end
dus = @(t, x) [-x(2); p.g; 0; 0];
o = @(f) odeset('RelTol', rt, 'AbsTol', at, 'Events', f, 'MaxStep', p.adim);
[t, x, te] = ode45(dus, [0 30], [p.y0; p.v0; 0; p.m0], o(@(t,x) gecis(x(1) - p.h_ates)));
if isempty(te), error('Ateşleme yüksekliğine ulaşılmadı.'); end
if p.gecikme > 0
    [t2, x2, te] = ode45(dus, t(end) + [0 p.gecikme], x(end,:)', o(@(t,x) gecis(x(1))));
    if ~isempty(te), error('Motor açılmadan düzeye varıldı.'); end
    t = [t; t2];  x = [x; x2];
end
t_ates = t(end);
[t3, x3, te] = ode45(@(t, x) fren(x, p), t_ates + [0 60], x(end,:)', o(@(t,x) son(x)));
if isempty(te), error('Bitiş olayı bulunamadı.'); end
u3 = x3(:,3);
if p.tau == 0
    for i = 1:numel(t3), u3(i) = komut(x3(i,:), p); end
end
r.t = [t; t3];  r.y = [x(:,1); x3(:,1)];  r.v = [x(:,2); x3(:,2)];
r.u = [zeros(size(t)); u3];  r.m = [x(:,4); x3(:,4)];
r.t_ates = t_ates;
r = bitis(r);
end

function u = komut(x, p)
ust = p.A;  if p.kutle, ust = p.T_enb/x(4); end
if p.kip == 1, u = ust; else, u = min(x(2)^2/(2*max(x(1), p.y_alt)) + p.g, ust); end
u = max(u, p.u_enaz);
end
function d = fren(x, p)
uk = komut(x, p);
if p.tau > 0, u = x(3);  du = (uk - u)/p.tau; else, u = uk;  du = 0; end
dm = 0;  if p.kutle, dm = -x(4)*u/p.c; end
d = [-x(2); p.g - u; du; dm];
end
function [d, s, y] = gecis(f)
d = f;  s = 1;  y = -1;
end
function [d, s, y] = son(x)
d = [x(2); x(1)];  s = [1; 1];  y = [-1; -1];
end
