function s = tabloya(T, sutun, baslik, bicim)
%TABLOYA  Tablonun seçilen sütunlarını Markdown tablosu olarak döndürür.
s = ['| ' strjoin(baslik, ' | ') ' |' newline '|' repmat('---|', 1, numel(baslik)) newline];
for i = 1:height(T)
    h = cell(1, numel(sutun));
    for j = 1:numel(sutun)
        d = T.(sutun{j})(i);  if iscell(d), d = d{1}; end
        if islogical(d), if d, d = 'evet'; else, d = 'hayır'; end, end
        h{j} = regexprep(sprintf(bicim{j}, d), '^-(0\.0+)$', '$1');    % -0.0000 yerine 0.0000
    end
    s = [s '| ' strjoin(h, ' | ') ' |' newline]; %#ok<AGROW>
end
s = s(1:end-1);
end
