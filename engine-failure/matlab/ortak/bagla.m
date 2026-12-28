function bagla(s, cift)
%BAGLA  {'blok/kapı','blok/kapı'} çiftlerini çizgiyle bağlar.
for i = 1:size(cift, 1)
    add_line(s, cift{i,1}, cift{i,2}, 'autorouting', 'smart');
end
end
