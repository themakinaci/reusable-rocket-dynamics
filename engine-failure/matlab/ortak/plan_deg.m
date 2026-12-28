function [xp, vx, ax, yp, vy, ay] = plan_deg(t, faz, p)
%PLAN_DEG  Planın t anındaki konum, hız ve ivmesi. faz 1: yavaşlama, 2: 0.5 m/s iniş.
if faz == 1
    s = t/p.t_p;
    xp = p.xp0*(1 - 10*s^3 + 15*s^4 - 6*s^5);
    vx = p.xp0/p.t_p*(-30*s^2 + 60*s^3 - 30*s^4);
    ax = p.xp0/p.t_p^2*(-60*s + 180*s^2 - 120*s^3);
    yp = p.h_a - p.v_a*t + p.a_d*t^2/2;  vy = -p.v_a + p.a_d*t;  ay = p.a_d;
else
    xp = 0;  vx = 0;  ax = 0;
    yp = 0.5 - 0.5*(t - p.t_p);  vy = -0.5;  ay = 0;
    if faz == 3, yp = 0;  vy = 0; end                % yalnız p.uzat = false iken
end
end
