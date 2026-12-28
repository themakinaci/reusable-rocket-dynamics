function G = toplu_girdi(L)
%TOPLU_GIRDI  coz.m için kurulmuş değişken takımlarını (hücre) toplu.m girdisine çevirir.
for a = {'gecikme','tau','tau_th','k','ar','x0','vx0','bx','by','t_a','d_y'}
    G.(a{1}) = cellfun(@(q) q.(a{1}), L(:)');
end
end
