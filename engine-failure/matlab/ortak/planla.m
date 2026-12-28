function p = planla(p, alfa, w, x0)
%PLANLA  alfa için planı, w için kazançları yazar. x0 verilirse yatay plan da kurulur.
p.alfa = alfa;
p.h_a = p.E0/(2*alfa*p.g);                          % yavaşlamanın başladığı yükseklik
p.v_a = sqrt(p.v0^2 + 2*p.g*(p.y0 - p.h_a));        % o yükseklikteki aşağı hız
p.t_d = (p.v_a - p.v0)/p.g;                         % 400 m'den h_a'ya düşüş süresi
p.a_d = (p.v_a^2 - 0.5^2)/(2*(p.h_a - 0.5));        % 0.5 m'de 0.5 m/s veren yavaşlama
p.t_p = (p.v_a - 0.5)/p.a_d;                        % yavaşlama süresi
if nargin > 2 && ~isempty(w), p.w = w;  p.Kp = w^2;  p.Kd = sqrt(2)*w; end
if nargin > 3, p.x0 = x0;  p.xp0 = x0; end
end
