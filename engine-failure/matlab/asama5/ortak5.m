function o = ortak5()
%ORTAK5  Aşama 5 bölümlerinin ortak işlevleri ve ayarları.
o.kok = fileparts(mfilename('fullpath'));  o.ust = fileparts(o.kok);
addpath(o.kok, fullfile(o.ust, 'ortak'));
p = veri();  p.kural = 2;  p.Ki = 0.2;  p.yasa = 'PI';  p = planla(p, 1.5, 1.5, 50);  p.t_x = p.t_p;  p.xb = 50;  p.vb = 0;  o.p = p;
o.D = {};
for A = [2 2.5], for ar = [false true], for y = {'P','PI'}, o.D(end+1,:) = {A, ar, y{1}, false}; end, end, end
for y = {'P','PI'}, o.D(end+1,:) = {2, true, y{1}, true}; end
o.durum = @durum;  o.olcut = @olcut;  o.wilson = @wilson;  o.esli = @esli;  o.bul = @(A,ar,y,yd) find([o.D{:,1}] == A & [o.D{:,2}] == ar & strcmp(o.D(:,3)', y) & [o.D{:,4}] == yd);
o.ad = @(d) sprintf('%.1fg, %s, %s%s', d{1}, sec(d{2}), d{3}, repmat(', yedekli', 1, d{4}));
o.yeni = @yeni;  o.oku = @() table2struct(readtable(fullfile(o.ust, 'asama4', 'girdiler.csv')), 'ToScalar', true);
end
function G = yeni(G)
G.xb = G.x0 + G.bx;  G.vb = G.vx0;                               % ölçülen başlangıç durumu
end
function [q, H] = durum(p, G, d)
q = p;  q.A = d{1}*p.g;  q.yasa = d{3};  if strcmp(d{3}, 'P'), q.Ki = 0; end
H = G;  if ~d{2}, H.t_a(:) = 1e6; end
H.d_y = 1e6*ones(size(G.k));  if d{4}, H.d_y(:) = 1; end
end
function [B, h] = olcut(R)
B = [R.vy <= 2; abs(R.x) <= 5; abs(R.vx) <= 1; abs(R.th) <= 3] & R.vardi;  h = all(B, 1);
end
function [o, a, u] = wilson(b)
z = 1.959964;  n = numel(b);  o = mean(b);
m = (o + z^2/(2*n))/(1 + z^2/n);  y = z/(1 + z^2/n)*sqrt(o*(1-o)/n + z^2/(4*n^2));  a = max(m - y, 0);  u = min(m + y, 1);
end
function s = esli(ad, a, b)
d = double(a) - double(b);
s = table({ad}, mean(b), mean(a), mean(d), 1.959964*std(d)/sqrt(numel(d)), nnz(d > 0), nnz(d < 0), 'VariableNames', {'karsilastirma','once','sonra','fark','yari_aralik','kazanilan','kaybedilen'});
end
function s = sec(b)
if b, s = 'arızalı'; else, s = 'arızasız'; end
end
