function kur_motor(s, tur)
%KUR_MOTOR  Motor alt sisteminin içi.
%   'tau'  : tau u' + u = u_komut, u(0) = 0          (Aşama 1)
%   'kutle': u = T/m, m' = -T/c, m(0) = m0            (Aşama 2)
%   'hepsi': tau T' + T = T_komut, T_g = k T, m' = -T_g/c, u = T_g/m (Aşama 4)
ekle(s, 'Inport', 'Komut', [30 63 60 77], 'İtki komutu.');
son = 'Komut/1';  x = 0;
if any(strcmp(tur, {'tau', 'hepsi'}))
    ekle(s, 'Sum', 'Komut Farkı', [110 55 130 105], 'Komut eksi gerçekleşen.', 'Inputs', '+-', 'IconShape', 'rectangular');
    ekle(s, 'Gain', 'Bir Bölü Tau', [180 65 220 95], '1/tau ile çarpar.', 'Gain', '1/tau');
    ekle(s, 'Integrator', 'İtki Durumu', [270 60 310 100], ...
        'Gerçekleşen itki; başlangıç değeri 0.', 'InitialCondition', '0');
    bagla(s, {'Komut/1','Komut Farkı/1'; 'Komut Farkı/1','Bir Bölü Tau/1'
        'Bir Bölü Tau/1','İtki Durumu/1'; 'İtki Durumu/1','Komut Farkı/2'});
    son = 'İtki Durumu/1';  x = 300;
end
if strcmp(tur, 'hepsi')
    ekle(s, 'Gain', 'İtki Çarpanı', [370 65 410 95], 'Gerçekleşen itki k T.', 'Gain', 'k_itki');
    bagla(s, {son,'İtki Çarpanı/1'});  son = 'İtki Çarpanı/1';  x = 400;
end
if any(strcmp(tur, {'kutle', 'hepsi'}))
    ekle(s, 'Gain', 'Yakıt Debisi', [120 155 170 185]+[x 0 x 0], 'm'' = -T/c.', 'Gain', '-1/c');
    ekle(s, 'Integrator', 'Kütle', [220 150 260 190]+[x 0 x 0], 'Kütle (t); başlangıç değeri m0.', 'InitialCondition', 'm0');
    ekle(s, 'Product', 'İtki Bölü Kütle', [320 60 360 110]+[x 0 x 0], 'u = T/m.', 'Inputs', '*/');
    bagla(s, {son,'İtki Bölü Kütle/1'; son,'Yakıt Debisi/1'; 'Yakıt Debisi/1','Kütle/1'; 'Kütle/1','İtki Bölü Kütle/2'});
    son = 'İtki Bölü Kütle/1';  x = x + 350;
end
ekle(s, 'Outport', 'u', [80 78 110 92]+[x 0 x 0], 'Gerçekleşen itki ivmesi (m/s^2).');
bagla(s, {son,'u/1'});
if any(strcmp(tur, {'kutle', 'hepsi'}))
    ekle(s, 'Outport', 'm', [80 163 110 177]+[x 0 x 0], 'Kütle (t).');
    bagla(s, {'Kütle/1','m/1'});
end
end
