function hepsini_kos()
%HEPSINI_KOS  Bütün aşamaları baştan koşar ve RAPOR.md dosyasını yazar.
%   Çalıştırma: matlab -batch "hepsini_kos"
kok = fileparts(mfilename('fullpath'));
addpath(fullfile(kok, 'ortak'));
is = {'asama0', 'kos_ve_sina'; 'asama1', 'asama1'; 'asama2', 'asama2'; 'asama3', 'asama3'; 'asama4', 'asama4'};
if ~isfolder(fullfile(kok, 'yorunge')), mkdir(fullfile(kok, 'yorunge')); end
t0 = tic;  yaz(kok, 'hepsini_kos başladı. Kalan: Aşama 0-4 ve rapor.');
for i = 1:5
    addpath(fullfile(kok, is{i,1}));
    t = tic;
    try
        feval(is{i,2});  d = 'bitti';
    catch h
        d = ['HATA: ' h.message];  fprintf('%s %s\n', is{i,1}, getReport(h, 'extended', 'hyperlinks', 'off'));
    end
    kalan = strjoin([is(i+1:5,1)' {'rapor'}], ', ');
    yaz(kok, sprintf('%s %s (%.0f s). Kalan: %s.', is{i,1}, d, toc(t), kalan));
end
rapor_olustur(kok);
yaz(kok, sprintf('Rapor yazıldı, hepsini_kos bitti (toplam %.0f s).', toc(t0)));
end
function yaz(kok, s)
f = fopen(fullfile(kok, 'ILERLEME.md'), 'a', 'n', 'UTF-8');
fprintf(f, '- %s %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), s);  fclose(f);
end
