function model_goruntusu()
%MODEL_GORUNTUSU  Üst düzeyi ve üç alt sistemi PNG olarak kaydeder.
%   Modeli kendi klasöründen yükler, açtığı pencereleri kapatır.
m = 'dusey_inis';
kok = fileparts(mfilename('fullpath'));
if bdIsLoaded(m), close_system(m, 0); end
load_system(fullfile(kok, [m '.slx']));
liste = {m, 'model.png'
    [m '/Ateşleme Mantığı'], 'model_atesleme_mantigi.png'
    [m '/İtki Yasası'], 'model_itki_yasasi.png'
    [m '/Durdurma'], 'model_durdurma.png'};
for i = 1:size(liste, 1)
    open_system(liste{i,1}, 'force');
    print(['-s' liste{i,1}], '-dpng', '-r150', fullfile(kok, liste{i,2}));
    if i > 1, close_system(liste{i,1}); end
end
close_system(m, 0);
end
