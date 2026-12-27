function al_blogu(m, ad, etiket, hedef, kapi, aciklama)
%AL_BLOGU  From bloğunu hedef kapının tam karşısına koyar ve düz çizgiyle bağlar.
ph = get_param([m '/' hedef], 'PortHandles');
k = get_param(ph.Inport(kapi), 'Position');
ekle(m, 'From', ad, [k(1)-90 k(2)-10 k(1)-50 k(2)+10], aciklama, 'GotoTag', etiket);
add_line(m, [ad '/1'], sprintf('%s/%d', hedef, kapi));
end
