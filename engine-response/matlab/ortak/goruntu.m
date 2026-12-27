function goruntu(kok, m)
%GORUNTU  Modelin üst düzeyini ve alt sistemlerini PNG olarak kaydeder.
if ~bdIsLoaded(m), load_system(fullfile(kok, [m '.slx'])); end
alt = find_system(m, 'SearchDepth', 1, 'BlockType', 'SubSystem');
tr = {'ş','s';'ğ','g';'ı','i';'İ','I';'ö','o';'ü','u';'ç','c';'Ş','S';'Ö','O';'Ü','U';'Ç','C';' ','_'};
liste = [{m}; alt];
for i = 1:numel(liste)
    ad = 'model';
    if i > 1
        ad = get_param(liste{i}, 'Name');
        for k = 1:size(tr,1), ad = strrep(ad, tr{k,1}, tr{k,2}); end
        ad = ['model_' lower(ad)];
    end
    open_system(liste{i}, 'force');
    print(['-s' liste{i}], '-dpng', '-r150', fullfile(kok, [ad '.png']));
    if i > 1, close_system(liste{i}); end
end
close_system(m, 0);
end
