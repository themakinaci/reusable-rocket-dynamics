function p = veri()
%VERI  Bütün aşamaların ortak sayıları.
p.g = 9.81;  p.A = 2*p.g;  p.y0 = 400;  p.v0 = 60;
p.c = 3210;  p.m0 = 126;                 % m/s, t (örnek değerler)
p.E0 = p.v0^2 + 2*p.g*p.y0;              % 11448 m^2/s^2
p.T_enb = p.A*p.m0;                      % kN
p.y_alt = 1e-9;                          % m, sıfıra bölme koruması
p.h_b = p.E0/(2*p.A);
p.h_alfa = @(a) p.E0./(2*a*p.g);
p.adim = 0.02;                           % s, en büyük çözücü adımı
end
