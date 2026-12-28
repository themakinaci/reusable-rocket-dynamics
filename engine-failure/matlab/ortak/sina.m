function K = sina(K, asama, ad, bulunan, beklenen, sinir)
%SINA  Sınama kaydına satır ekler; tutmazsa "TUTMADI" yazar, koşuyu kesmez.
ok = abs(bulunan - beklenen) <= sinir;
d = 'tuttu';  if ~ok, d = 'TUTMADI'; end
K = [K; table({asama}, {ad}, beklenen, bulunan, sinir, {d}, ...
    'VariableNames', {'asama','sinama','beklenen','bulunan','sinir','sonuc'})];
if ~ok, fprintf('TUTMADI %s: %s beklenen %.8g bulunan %.8g sınır %.2g\n', asama, ad, beklenen, bulunan, sinir); end
end
