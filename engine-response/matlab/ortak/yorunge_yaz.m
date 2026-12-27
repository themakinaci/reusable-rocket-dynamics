function yorunge_yaz(dosya, r, g)
%YORUNGE_YAZ  Yörüngeyi saniyede 60 örnekle yazar: t, y, v, u, m, atesleme.
%   Ara değerler: y ve v için üçüncü derece Hermite, u ve m için doğrusal.
%   Son satır tam bitiş anıdır.
T = ornekle(r, g);
writetable(T, dosya);
end
