function c = coz_ode45(p, rt, at)
%COZ_ODE45  Aynı problemi Simulink'ten bağımsız, üç evrede ode45 ile çözer.
%   Evre 1: y = h_ates olana dek serbest düşüş
%   Evre 2: gecikme süresi kadar serbest düşüş (gecikme sıfırsa atlanır)
%   Evre 3: v ya da y sıfırlanana dek fren
%   Durum vektörü x = [y; v].
dus = @(t, x) [-x(2); p.g];
o1 = odeset('RelTol', rt, 'AbsTol', at, 'Events', @(t, x) esik(x, p.h_ates));
o2 = odeset('RelTol', rt, 'AbsTol', at);
o3 = odeset('RelTol', rt, 'AbsTol', at, 'Events', @(t, x) son(x));

s = ode45(dus, [0 30], [p.y0; p.v0], o1);
if isempty(s.xe), error('ode45: ateşleme yüksekliğine ulaşılmadı.'); end
evre = {s};
if p.gecikme > 0
    evre{end+1} = ode45(dus, s.x(end) + [0 p.gecikme], s.y(:, end), o2);
end
x = evre{end}.y(:, end);  t = evre{end}.x(end);
c.t_ates = t;  c.y_ates = x(1);  c.v_ates = x(2);  c.u_ates = itki(x, p);

s = ode45(@(t, x) [-x(2); p.g - itki(x, p)], [t t+30], x, o3);
if isempty(s.xe), error('ode45: bitiş olayı bulunamadı.'); end
evre{end+1} = s;
c.t_son = s.x(end);  c.y_son = s.y(1, end);  c.v_son = s.y(2, end);
c.evre = evre;
end

function u = itki(x, p)
if p.kip == 1
    u = p.A;
else
    u = min(x(2)^2/(2*max(x(1), p.y_alt)) + p.g, p.A);
end
end
function [d, dur, yon] = esik(x, h)
d = x(1) - h;  dur = 1;  yon = -1;
end
function [d, dur, yon] = son(x)
d = [x(2); x(1)];  dur = [1; 1];  yon = [-1; -1];
end
