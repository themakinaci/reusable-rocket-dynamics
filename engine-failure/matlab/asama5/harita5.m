function harita5(o, T, W, DD)
%HARITA5  5e taramasının haritası (renk aralığı yüzde 50-85).
f = sekil(1150, 480);  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');  b = {'Arızalı','Arızasız'};
for c = 1:2
    ax = nexttile(tl);  V = reshape(100*T.oran_hepsi((c-1)*15 + (1:15)), 5, 3)';  imagesc(ax, V, [50 85]);  bicimle(ax, [b{c} ' (2.5g, PI, tohum 1): dört ölçüt, %'], 'w (1/s)', 'Yatay planın erken bitişi \Delta (s)');
    set(ax, 'XTick', 1:5, 'XTickLabel', W, 'YTick', 1:3, 'YTickLabel', DD, 'XGrid', 'off', 'YGrid', 'off', 'YDir', 'normal');  axis(ax, 'tight');
    for i = 1:3, for j = 1:5, r = 'k';  if V(i,j) > 68, r = 'w'; end, text(ax, j, i, sprintf('%.1f', floor(10*V(i,j) + 0.5 + 1e-9)/10), 'HorizontalAlignment', 'center', 'Color', r, 'FontSize', 13, 'FontWeight', 'bold'); end, end
end
colormap(f, interp1([0 1], [0.93 0.96 1; 0.04 0.16 0.45], linspace(0,1,256)));  kaydet(f, fullfile(o.kok, 'harita_5e.png'));
end
