function asama5()
%ASAMA5  Aşama 5'in bütün bölümlerini baştan koşar ve RAPOR-5.md'yi yazar.
%   Çalıştırma (asama5 klasöründe): matlab -batch "asama5"
t0 = tic;  is = {@bolum_ab, @bolum_c, @bolum_d, @bolum_e, @bolum_f};
for i = 1:numel(is)
    t = tic;
    try is{i}(); catch h, fprintf('HATA %s\n', getReport(h, 'extended', 'hyperlinks', 'off')); end
    fprintf('%s: %.0f s\n', func2str(is{i}), toc(t));
end
rapor5();  fprintf('Aşama 5 toplam %.0f s\n', toc(t0));
end
