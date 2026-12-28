function hepsini_kos()
%HEPSINI_KOS  Aşama 1-5'i ve iki raporu baştan üretir (yaklaşık 30 dakika).
%   Çalıştırma: matlab -batch "hepsini_kos"
%   Aşama 1, G yasasını engine-response/matlab/ortak içindeki çözücüyle de sınar; depo bütün olarak indirilmelidir.
kok = fileparts(mfilename('fullpath'));  addpath(fullfile(kok, 'ortak'));  t0 = tic;
if ~isfolder(fullfile(kok, 'yorunge')), mkdir(fullfile(kok, 'yorunge')); end
is = {'asama1','asama2','asama3','asama4'};
for i = 1:numel(is)
    addpath(fullfile(kok, is{i}));  t = tic;  feval(is{i});  fprintf('%s bitti (%.0f s)\n', is{i}, toc(t));
end
rapor_olustur(kok);
addpath(fullfile(kok, 'asama5'));  asama5();
fprintf('hepsini_kos bitti (toplam %.0f s)\n', toc(t0));
end
