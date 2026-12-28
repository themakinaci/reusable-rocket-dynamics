function [R, Y] = toplu5(p, G, dt, nk)
%TOPLU5  toplu.m'nin kopyası: yatay plan iniş başına G.xb ve G.vb ile, p.t_x anında biterek çizilir.
% Çok sayıda inişi birlikte, sabit adımlı RK4 ile çözer (coz.m'den bağımsız yazıldı).
%   G alanları (1xM): gecikme tau tau_th k ar x0 vx0 bx by t_a d_y. p: plan, kazançlar, A, N.
%   Adım dt'yi aşmaz ve her inişte evre sınırlarına tam oturur; yere değme anı ikiye bölmeyle bulunur.
%   nk: adım adım saklanacak iniş sayısı.
if nargin < 4, nk = 0; end
M = numel(G.k);  z = zeros(1, M);
S = [G.x0; z + p.h_a; G.vx0; z - p.v_a; z; z; z; z; z];
bp = [G.gecikme; G.t_a; G.t_a + G.d_y; z + p.t_p; z + p.son; z + p.t_x];
if p.t_x >= p.t_p, bp(6,:) = Inf; end
t = z;  acik = true(1, M);  R.vardi = false(1, M);  R.u_enb = z;
if nk > 0, H = cell(1, 0); end
while any(acik)
    a = find(acik);  B = bp(:,a);  B(B <= t(a) + 1e-11) = Inf;  tb = min(B, [], 1);
    h = min(dt, tb - t(a));  or = t(a) + h/2;
    q = struct('gec', or > bp(1,a), 'ariza', or > bp(2,a), 'yedek', or > bp(3,a), 'faz2', or > bp(4,a), 'xson', or > min(p.t_x, p.t_p));
    for ad = {'tau','tau_th','k','ar','bx','by','xb','vb'}, q.(ad{1}) = G.(ad{1})(a); end
    S1 = adim(S(:,a), t(a), h, p, q);
    c = find(S1(2,:) <= 0);
    if ~isempty(c)
        qc = structfun(@(v) v(c), q, 'UniformOutput', false);
        lo = zeros(1, numel(c));  hi = h(c);
        for i = 1:45
            hm = (lo + hi)/2;  Sm = adim(S(:,a(c)), t(a(c)), hm, p, qc);
            b = Sm(2,:) <= 0;  hi(b) = hm(b);  lo(~b) = hm(~b);
        end
        h(c) = hi;  S1(:,c) = adim(S(:,a(c)), t(a(c)), hi, p, qc);
    end
    ku = q.k.*((p.N - q.ariza).*S1(5,:) + S1(6,:));
    if nk > 0
        i = find(a <= nk);  ku0 = q.k(i).*((p.N - q.ariza(i)).*S(5,a(i)) + S(6,a(i)));  n = p.N - q.ariza(i) + q.yedek(i);
        H{end+1} = [a(i); t(a(i)); S([1:4 7],a(i)); ku0; n]; %#ok<AGROW>
        H{end+1} = [a(i); t(a(i)) + h(i); S1([1:4 7],i); ku(i); n]; %#ok<AGROW>
    end
    R.u_enb(a) = max(R.u_enb(a), ku);
    S(:,a) = S1;  t(a) = t(a) + h;
    R.vardi(a(c)) = true;  acik(a(c)) = false;  acik(a(t(a) >= p.son - 1e-9)) = false;
end
R.t = t;  R.x = S(1,:);  R.y = S(2,:);  R.vx = S(3,:);  R.vy = -S(4,:);  R.th = S(7,:)*180/pi;
Y = [];
if nk > 0
    H = [H{:}];
    for i = nk:-1:1
        b = H(:, H(1,:) == i);
        Y(i).t = b(2,:)';  Y(i).S = [b(3:6,:)' zeros(size(b,2),2) b(7,:)'];  Y(i).u = b(8,:)';  Y(i).n = b(9,:)';
    end
end
end
function S = adim(S, t, h, p, q)
k1 = f(S, t, p, q);  k2 = f(S + h/2.*k1, t + h/2, p, q);  k3 = f(S + h/2.*k2, t + h/2, p, q);  k4 = f(S + h.*k3, t + h, p, q);
S = S + h/6.*(k1 + 2*k2 + 2*k3 + k4);
end
function D = f(S, t, p, q)
s = min(t/p.t_x, 1);  s(q.xson) = 1;  o = 1 - s;
xp = q.xb.*(1 - s.^3.*(10 - 15*s + 6*s.^2)) + q.vb.*p.t_x.*s.*o.^3.*(1 + 3*s);   % çarpanlara ayrılmış yazım
vxp = -30*q.xb/p.t_x.*s.^2.*o.^2 + q.vb.*o.^2.*(1 + 2*s - 15*s.^2);
axp = -60*q.xb/p.t_x^2.*s.*o.*(1 - 2*s) - 12*q.vb/p.t_x.*s.*o.*(3 - 5*s);
kal = p.t_p - t;                                             % yavaşlamanın bitimine kalan süre
yp = 0.5 + 0.5*kal + ~q.faz2.*p.a_d.*kal.^2/2;
vyp = -0.5 - ~q.faz2.*p.a_d.*kal;
ex = S(1,:) + q.bx - xp;  ey = S(2,:) + q.by - yp;
Fx = axp - p.Kp*ex - p.Kd*(S(3,:) - vxp) - p.Ki*S(8,:);
Fy = p.a_d*~q.faz2 + p.g - p.Kp*ey - p.Kd*(S(4,:) - vyp) - p.Ki*S(9,:);
eksi = Fy <= 0;  Fy(eksi) = 0;
n = p.N - q.ariza + q.yedek;  Um = n*p.A/p.N;
th = atan2(Fx, Fy);
if p.kural == 2, U = Fy.*sqrt(1 + tan(max(min(th, p.th_enb), -p.th_enb)).^2); else, U = sqrt(Fx.^2 + Fy.^2); end
ser = q.gec & U < Um & abs(th) < p.th_enb & ~eksi;
ui = q.gec.*min(U, Um)./n;  thc = q.gec.*max(min(th, p.th_enb), -p.th_enb);
u = q.k.*((p.N - q.ariza).*S(5,:) + S(6,:));
D = [S(3,:); S(4,:); u.*sin(S(7,:)) + q.ar; u.*cos(S(7,:)) - p.g; (ui - S(5,:))./q.tau; q.yedek.*(ui - S(6,:))./q.tau; ...
     (thc - S(7,:))./q.tau_th; ser.*ex; ser.*ey];
end
