function ekle(s, tur, ad, konum, aciklama, varargin)
%EKLE  s sistemine açıklamalı blok ekler.
add_block(['built-in/' tur], [s '/' ad], 'Position', konum, ...
    'Description', aciklama, 'ShowName', 'on', varargin{:});
end
