function onbellek()
%ONBELLEK  Simulink ara dosyalarını (slprj, .slxc) geçici klasöre yönlendirir.
k = fullfile(tempdir, sprintf('dusey_inis_onbellek_%d', feature('getpid')));
Simulink.fileGenControl('set', 'CacheFolder', k, 'CodeGenFolder', k, 'createDir', true);
end
