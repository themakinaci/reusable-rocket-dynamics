function [R, Y] = inis_toplu(p, G, alfa, nkayit)
%INIS_TOPLU  Rastgele inişleri topluca koşar. G: girdiler (her sütun bir iniş).
%   Komut iki örnek arasında sabit olduğundan itki T(s) ve kütle m(s) kapalı çözümle,
%   hız v = v1 + g s + c ln(m/m1) ile bulunur; yükseklik Simpson kuralıyla toplanır.
%   Adım en çok 1 ms. nkayit: yörüngesi saklanacak iniş sayısı.
if nargin < 4, nkayit = 0; end
N = numel(G.gecikme);  Ts = p.Ts;  nad = round(Ts/1e-3);  h_ates = p.h_alfa(alfa);
y = p.y0*ones(1,N);  v = p.v0*ones(1,N);  m = p.m0*ones(1,N);  T = zeros(1,N);
tI = inf(1,N);  tson = nan(1,N);  bitti = false(1,N);
kay = cell(1, nkayit);
for i = 1:nkayit, kay{i} = zeros(0,5); end
for j = 1:size(G.gy, 1)
    a = find(~bitti);
    if isempty(a), break; end
    tk = (j-1)*Ts;
    yo = y(a) + G.sapma(a) + G.gy(j,a);  vo = v(a) + G.gv(j,a);
    C = min(max(m(a).*(vo.^2./(2*max(yo, p.y_alt)) + p.g), 0), p.T_enb);
    yeni = isinf(tI(a)) & yo <= h_ates;
    tI(a(yeni)) = tk + G.gecikme(a(yeni));
    % 1) ateşlemeye kadar serbest düşüş, 2) kalan sürede motorlu uçuş
    L1 = min(max(tI(a) - tk, 0), Ts);
    s1 = L1.*((0:nad)'/nad);
    Y1 = y(a) - v(a).*s1 - p.g*s1.^2/2;  V1 = v(a) + p.g*s1;
    if any(Y1(end,:) <= 0), error('Motor açılmadan düzeye varıldı.'); end
    q = struct('y', Y1(end,:), 'v', V1(end,:), 'm', m(a), 'T', T(a), 'C', C, 'tau', G.tau(a), 'k', G.k(a));
    L2 = Ts - L1;
    [ye, ve, me, Te, biter, sb, X] = motorlu(q, L2, nad, p, nkayit > 0);
    if nkayit > 0
        for i = find(a <= nkayit)
            n = a(i);  son = L2(i);  if biter(i), son = sb(i); end
            if L1(i) > 0
                kay{n} = [kay{n}; tk + s1(:,i), Y1(:,i), V1(:,i), zeros(nad+1,1), m(n)*ones(nad+1,1)];
            end
            if L2(i) > 0
                f = X.s(:,i) < son;
                kay{n} = [kay{n}; tk + L1(i) + X.s(f,i), X.y(f,i), X.v(f,i), G.k(n)*X.T(f,i)./X.m(f,i), X.m(f,i)];
                kay{n} = [kay{n}; tk + L1(i) + son, ye(i), ve(i), G.k(n)*Te(i)/me(i), me(i)];
            end
        end
    end
    y(a) = ye;  v(a) = ve;  m(a) = me;  T(a) = Te;
    tson(a(biter)) = tk + L1(biter) + sb(biter);
    bitti(a(biter)) = true;
end
if ~all(bitti), error('%d iniş süre içinde bitmedi.', nnz(~bitti)); end
R.y_durma = max(y, 0)';  R.v_varis = max(v, 0)';
R.y_durma(R.y_durma < 1e-9) = 0;  R.v_varis(R.y_durma > 0) = 0;
R.v_es = max(R.v_varis, sqrt(2*p.g*R.y_durma));
R.yakit = 1000*(p.m0 - m)';  R.sure = tson';  R.t_ates = tI';
Y = [];
for i = nkayit:-1:1
    r.t = kay{i}(:,1);  r.y = kay{i}(:,2);  r.v = kay{i}(:,3);  r.u = kay{i}(:,4);  r.m = kay{i}(:,5);
    r.t_ates = R.t_ates(i);  r.t_son = r.t(end);
    Y(i).r = r; %#ok<AGROW>
end
end

function [ye, ve, me, Te, biter, sb, X] = motorlu(q, L, nad, p, sakla)
% Sabit komut altında L kadar süre; ilk v = 0 ya da y = 0 anında durur
s = L.*((0:nad)'/nad);  o = s(1:end-1,:) + diff(s)/2;
[V, M, TT] = hiz(s, q, p);  Vo = hiz(o, q, p);
Y = q.y - [zeros(1, size(s,2)); cumsum(diff(s)/6.*(V(1:end-1,:) + 4*Vo + V(2:end,:)), 1)];
ye = Y(end,:);  ve = V(end,:);  me = M(end,:);  Te = TT(end,:);
olay = (V(2:end,:) <= 0 | Y(2:end,:) <= 0) & diff(s) > 0;
biter = any(olay, 1);  sb = zeros(size(L));
for i = find(biter)
    k = find(olay(:,i), 1);  a = s(k,i);  b = s(k+1,i);
    r = struct('y', q.y(i), 'v', q.v(i), 'm', q.m(i), 'T', q.T(i), 'C', q.C(i), 'tau', q.tau(i), 'k', q.k(i));
    fv = @(x) hiz(x, r, p);
    fy = @(x) Y(k,i) - (x-a)/6*(fv(a) + 4*fv((a+x)/2) + fv(x));
    if fv(b) <= 0, b = kok(fv, a, b); end        % v = 0 anı; y orada en küçüktür
    if fy(b) <= 0, b = kok(fy, a, b); end        % y = 0 daha önceyse o geçerlidir
    sb(i) = b;  ye(i) = fy(b);  [ve(i), me(i), Te(i)] = hiz(b, r, p);
end
X = [];
if sakla, X = struct('s', s, 'y', Y, 'v', V, 'm', M, 'T', TT); end
end
function x = kok(f, a, b)
for i = 1:60
    x = (a+b)/2;
    if f(x) > 0, a = x; else, b = x; end
end
x = b;
end
function [v, m, T] = hiz(s, q, p)
e = exp(-s./q.tau);
T = q.C + (q.T - q.C).*e;
d = q.k/p.c.*(q.C.*s + (q.T - q.C).*q.tau.*(1 - e));      % yakılan kütle
m = q.m - d;
v = q.v + p.g*s + p.c*log1p(-d./q.m);
end
