function f = sekil(en, boy)
%SEKIL  Beyaz zeminli, görünmez şekil açar.
f = figure('Visible', 'off', 'Color', 'w', 'Units', 'pixels', 'Position', [50 50 en boy]);
theme(f, 'light');
end
