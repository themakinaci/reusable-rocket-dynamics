function r = bitis(r)
%BITIS  Bitiş değerlerini, nedenini ve en büyük itkiyi yazar.
j = find(r.t >= r.t_ates, 1);
if isempty(j), j = numel(r.t); end
r.y_ates = r.y(j);  r.v_ates = r.v(j);
r.t_son = r.t(end);  r.y_son = r.y(end);  r.v_son = r.v(end);  r.m_son = r.m(end);
if r.y_son <= 1e-6 && r.v_son > 1e-3
    r.neden = 'y=0';
elseif r.y_son > 1e-6
    r.neden = 'v=0';
else
    r.neden = 'y=0 ve v=0';                 % ikisi sayısal çözünürlük içinde birlikte
end
if r.y_son < -1e-6, r.neden = 'ATLAMA'; end  % yere değme anı kaçırılmış
f = r.y > 1e-3;                              % son 1 mm'de v^2/(2y) sayısal olarak belirsizdir
r.u_enb = max(r.u(f));
end
