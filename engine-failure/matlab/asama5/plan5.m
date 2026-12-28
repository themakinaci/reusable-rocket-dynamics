function [xp, vx, ax, yp, vy, ay] = plan5(t, faz, p)
%PLAN5  Ölçülen başlangıçtan çizilen plan. Yatay: x(0) = xb, x'(0) = vb, x''(0) = 0; t_x'te hepsi 0.
[~, ~, ~, yp, vy, ay] = plan_deg(t, faz, p);          % düşey plan Aşama 1'deki gibi
if t >= p.t_x || (faz > 1 && p.t_x == p.t_p), xp = 0;  vx = 0;  ax = 0;  return, end
s = t/p.t_x;  V = p.vb*p.t_x;
c3 = -10*p.xb - 6*V;  c4 = 15*p.xb + 8*V;  c5 = -6*p.xb - 3*V;
xp = p.xb + V*s + c3*s^3 + c4*s^4 + c5*s^5;
vx = (V + 3*c3*s^2 + 4*c4*s^3 + 5*c5*s^4)/p.t_x;
ax = (6*c3*s + 12*c4*s^2 + 20*c5*s^3)/p.t_x^2;
end
