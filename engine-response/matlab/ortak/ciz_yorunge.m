function ciz_yorunge(dosya, S, isim, renk, g, kutle)
%CIZ_YORUNGE  Yükseklik, hız, itki (istenirse kütle) panellerini çizer.
if nargin < 6, kutle = false; end
n = 3 + kutle;
bic = {'-', '--', '-.', ':', '-', '--', '-.', ':'};
f = sekil(1000, 330*n);  tl = tiledlayout(f, n, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
b = {'Yükseklik', 'Aşağı yönlü hız', 'Gerçekleşen itki ivmesi', 'Kütle'};
e = {'y (m)', 'v (m/s)', 'u / g', 'm (t)'};
for j = 1:n
    ax = nexttile(tl);  bicimle(ax, b{j}, 'Zaman (s)', e{j});
    for i = 1:numel(S)
        k = S(i).y > 1e-3 | j ~= 3;           % itkide son 1 mm çizilmez (0/0)
        d = {S(i).y, S(i).v, S(i).u/g, S(i).m};
        c(i) = plot(ax, S(i).t(k), d{j}(k), bic{i}, 'Color', renk{i}, 'LineWidth', 2); %#ok<AGROW>
        kk = find(k, 1, 'last');
        plot(ax, S(i).t(kk), d{j}(kk), 'o', 'MarkerSize', 7, 'MarkerFaceColor', renk{i}, 'Color', 'w');
    end
    if j < 4, yl = ylim(ax);  ylim(ax, [0 yl(2)]); end
    if j == 1
        lg = legend(ax, c, isim, 'Orientation', 'horizontal', 'NumColumns', 4, 'Box', 'off', 'FontSize', 11);
        lg.Layout.Tile = 'north';
    end
end
kaydet(f, dosya);
end
