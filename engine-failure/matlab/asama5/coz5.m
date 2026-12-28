function r = coz5(p, rt, at)
%COZ5  coz.m'nin kopyası: yatay plan p.xb, p.vb, p.t_x ile çizilir.
% Tek inişi ode45 ile, olaylarla bölünmüş evrelerde çözer (düşey ve düzlemsel).
%   Zaman h_a'da başlar. Durum: [x y vx vy ui us th Ix Iy]
%   ui: çalışan her ana motorun, us: yedek motorun itki ivmesi (tau = 0 iken kullanılmaz).
%   Evre sınırları: ateşleme, arıza (an ya da yükseklik), yedeğin açılması, planın evre değişimi.
%   Bitiş: y = 0; yasa G'de ayrıca düşey hız = 0.
if nargin < 2, rt = 1e-9;  at = 1e-11; end
s = [p.x0; p.h_a; p.vx0; -p.v_a; 0; 0; 0; 0; 0];  t = 0;
f.ates = p.gecikme <= 0;  f.ariza = p.t_a <= 0 || p.h_f >= p.h_a;  f.yedek = false;  f.faz = 1;
ta = Inf;  if f.ariza, ta = 0; elseif isnan(p.h_f), ta = p.t_a; end
f.yedek = f.ariza && p.d_y <= 0;
Z = zeros(0,1);  S = zeros(0,9);  UU = zeros(0,1);  NN = zeros(0,1);  AS = zeros(0,1);  neden = '';
while isempty(neden)
    a = [Inf Inf Inf Inf p.son Inf];                    % sıradaki evre sınırları
    if ~f.ates, a(1) = p.gecikme; end
    if ~f.ariza, a(2) = ta; elseif ~f.yedek, a(3) = ta + p.d_y; end
    if f.faz == 1, a(4) = p.t_p; elseif f.faz == 2 && ~p.uzat, a(4) = p.t_p + 1; end
    if p.t_x < p.t_p && t < p.t_x, a(6) = p.t_x; end         % yatay planın bitişi (5e)
    tb = min(a);
    te = [];  ie = [];
    if tb > t
        o = odeset('RelTol', rt, 'AbsTol', at, 'MaxStep', p.adim, 'Events', @(t,s) olay(s, p, f));
        [tt, ss, te, ~, ie] = ode45(@(t,s) turev(t, s, p, f), [t tb], s, o);
        if isempty(te) && tt(end) < tb - 1e-9, error('ode45 %.6f s anında durdu.', tt(end)); end
        u = zeros(size(tt));  q = u;
        for i = 1:numel(tt), u(i) = itki(tt(i), ss(i,:)', p, f);  [~, thk] = komut(tt(i), ss(i,:)', p, f);  q(i) = abs(thk) >= p.th_enb; end
        AS = [AS; q]; %#ok<AGROW>
        Z = [Z; tt];  S = [S; ss];  UU = [UU; u];  NN = [NN; (p.N - f.ariza + f.yedek)*ones(size(tt))]; %#ok<AGROW>
        t = tt(end);  s = ss(end,:)';
    end
    if ~isempty(te) && t < tb - 1e-13 || (~isempty(ie) && any(ie < 3))
        if any(ie == 1), neden = 'y=0';
        elseif any(ie == 2), neden = 'v=0';
        else, f.ariza = true;  ta = t;  f.yedek = p.d_y <= 0; end
        continue
    end
    if tb == p.son, neden = 'VARMADI'; continue, end
    if a(1) == tb, f.ates = true; end
    if a(2) == tb, f.ariza = true;  ta = tb;  f.yedek = p.d_y <= 0; end
    if a(3) == tb, f.yedek = true; end
    if a(4) == tb, f.faz = f.faz + 1; end
end
r.t = Z;  r.S = S;  r.u = UU;  r.n = NN;  r.aci_sinirda = sum(diff(Z).*AS(1:end-1));  r.neden = neden;  r.t_a = ta;
r.t_son = Z(end);  r.x = S(end,1);  r.y = max(S(end,2), 0);  r.vx = S(end,3);  r.vy = -S(end,4);  r.th = S(end,7)*180/pi;
if r.y < 1e-6, r.y = 0; end
r.v_es = max(r.vy, 0);  if r.y > 0, r.v_es = sqrt(2*p.g*r.y); end      % eşdeğer varış hızı
if strcmp(neden, 'VARMADI'), r.v_es = NaN; end
r.u_enb = max(UU(S(:,2) > 1e-3));                    % son 1 mm'de v^2/(2y) belirsizdir
end

function [Uc, thc, serbest, e] = komut(t, s, p, f)
% Denetleyici: toplam itki komutu, açı komutu, integralin ilerleyip ilerlemediği
Um = (p.N - f.ariza + f.yedek)*p.A/p.N;  e = [0; 0];
if strcmp(p.yasa, 'G')
    Uc = min(s(4)^2/(2*max(s(2), p.y_alt)) + p.g, Um);  thc = 0;  serbest = 0;
else
    [xp, vxp, axp, yp, vyp, ayp] = plan5(t, f.faz, p);
    e = [s(1) + p.bx - xp; s(2) + p.by - yp];
    F = [axp; ayp] - p.Kp*e - p.Kd*[s(3) - vxp; s(4) - vyp] - p.Ki*s(8:9) + [0; p.g];
    Fy = max(F(2), 0);  th = atan2(F(1), Fy);  thc = min(max(th, -p.th_enb), p.th_enb);
    if p.kural == 2, U = Fy/cos(thc); else, U = hypot(F(1), Fy); end      % 2: düşey öncelik, 1: vektör kuralı
    % İntegral sınırda durur. Ani geçiş, komut sınırın tam üstünde kalınca sonsuz sık açılıp kapanır;
    % bu yüzden son p.gecis m/s^2 (açıda p.gecis/10 rad) içinde 1'den 0'a sürekli iner.
    serbest = max(0, min([1, (Um - U)/p.gecis, F(2)/p.gecis, (p.th_enb - abs(th))/(0.1*p.gecis)]));
    Uc = min(U, Um);
end
if ~f.ates, Uc = 0;  thc = 0;  serbest = 0; end
end
function u = itki(t, s, p, f)
% Gerçekleşen toplam itki ivmesi (k dahil)
if p.tau > 0, u = p.k*((p.N - f.ariza)*s(5) + s(6)); else, u = p.k*komut(t, s, p, f); end
end
function d = turev(t, s, p, f)
[Uc, thc, serbest, e] = komut(t, s, p, f);
if p.tau > 0
    ui = Uc/(p.N - f.ariza + f.yedek);
    u = p.k*((p.N - f.ariza)*s(5) + s(6));  dui = (ui - s(5))/p.tau;  dus = f.yedek*(ui - s(6))/p.tau;
else
    u = p.k*Uc;  dui = 0;  dus = 0;
end
d = [s(3); s(4); u*sin(s(7)) + p.ar; u*cos(s(7)) - p.g; dui; dus; (thc - s(7))/p.tau_th; serbest*e];
end
function [d, bit, yon] = olay(s, p, f)
d = [s(2); 1; 1];  bit = [1; 1; 1];  yon = [-1; 1; -1];
if strcmp(p.yasa, 'G'), d(2) = s(4); end
if ~f.ariza && ~isnan(p.h_f), d(3) = s(2) - p.h_f; end
end
