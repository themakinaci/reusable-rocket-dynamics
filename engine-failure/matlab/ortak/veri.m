function p = veri()
%VERI  Bütün aşamaların ortak sayıları ve varsayılan ayarları.
p.g = 9.81;  p.A = 2*p.g;  p.N = 3;      % m/s^2, m/s^2, motor sayısı
p.y0 = 400;  p.v0 = 60;                  % m, m/s (aşağı)
p.E0 = p.v0^2 + 2*p.g*p.y0;              % m^2/s^2
p.yasa = 'P';  p.Kp = 0;  p.Kd = 0;  p.Ki = 0;
p.gecikme = 0;  p.tau = 0;  p.k = 1;     % ateşleme gecikmesi (s), tepki süresi (s), itki çarpanı
p.tau_th = 0.5;  p.th_enb = 15*pi/180;   % s, rad
p.x0 = 0;  p.vx0 = 0;  p.xp0 = 0;        % başlangıç x'i, yatay hız, planın başlangıç x'i
p.ar = 0;  p.bx = 0;  p.by = 0;          % yatay bozucu ivme, ölçüm sapmaları
p.t_a = Inf;  p.h_f = NaN;  p.d_y = Inf; % arıza anı (s) ya da yüksekliği (m), yedeğin açılma süresi (s)
p.uzat = true;                           % plan 0.5 m/s inişi yere değene dek sürdürür (KARARLAR.md)
p.kural = 2;                             % itki kuralı: 2 düşey öncelik, 1 vektör kuralı
p.gecis = 1e-4;                          % m/s^2, integralin durma geçişinin genişliği
p.y_alt = 1e-9;  p.adim = 0.02;  p.son = 40;
end
