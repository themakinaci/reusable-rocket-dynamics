function [a, s] = ivme_enb(xb, vb, T)
%IVME_ENB  |x_plan''| en büyük değeri ve yeri, kapalı formülle.
%   c3 + 4 c4 s + 10 c5 s^2 = 0 köklerinden [0,1] içindekiler ve uçlar (orada ivme 0) karşılaştırılır.
V = vb*T;  c3 = -10*xb - 6*V;  c4 = 15*xb + 8*V;  c5 = -6*xb - 3*V;
D = sqrt(4*(300*xb.^2 + 300*xb.*V + 76*V.^2));                  % ayırtaç hep artı tanımlı
q = -(4*c4 + sign(c4 + (c4 == 0)).*D)/2;                      % sayısal kararlı kök yazımı
S = [q./(10*c5); c3./q; zeros(size(xb)); ones(size(xb))];        % c5 = 0'da ilk kök sonsuza gider
S(~(S >= 0 & S <= 1)) = 0;
A = abs(6*c3.*S + 12*c4.*S.^2 + 20*c5.*S.^3)/T^2;
[a, i] = max(A, [], 1);  s = S(sub2ind(size(S), i, 1:numel(xb)));
end
