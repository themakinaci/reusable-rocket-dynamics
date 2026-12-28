function kaydet(f, dosya)
%KAYDET  150 dpi PNG yazar ve şekli kapatır.
exportgraphics(f, dosya, 'Resolution', 150, 'BackgroundColor', 'white');  close(f);
end
