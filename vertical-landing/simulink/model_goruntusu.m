function model_goruntusu()
%MODEL_GORUNTUSU  Üst düzeyi ve üç alt sistemi PNG olarak kaydeder.
m = 'dusey_inis';
load_system(m);
kok = fileparts(mfilename('fullpath'));
liste = {m, 'model.png'
    [m '/Ateşleme Mantığı'], 'model_atesleme_mantigi.png'
    [m '/İtki Yasası'], 'model_itki_yasasi.png'
    [m '/Durdurma'], 'model_durdurma.png'};
for i = 1:size(liste, 1)
    open_system(liste{i,1}, 'force');
    print(['-s' liste{i,1}], '-dpng', '-r200', fullfile(kok, liste{i,2}));
end
end
