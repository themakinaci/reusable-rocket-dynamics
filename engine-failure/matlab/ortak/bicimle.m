function bicimle(ax, baslik, xad, yad)
%BICIMLE  Ortak eksen biçimi.
hold(ax, 'on');
set(ax, 'Box', 'off', 'XGrid', 'on', 'YGrid', 'on', 'GridColor', '#e7e7e7', 'GridAlpha', 1, 'Color', 'w', ...
    'XColor', '#666666', 'YColor', '#666666', 'FontSize', 11, 'FontName', 'Arial');
title(ax, baslik, 'Color', '#191919', 'FontWeight', 'bold');  ax.TitleHorizontalAlignment = 'left';
xlabel(ax, xad);  ylabel(ax, yad);
end
