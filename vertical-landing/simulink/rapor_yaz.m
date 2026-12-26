function rapor_yaz(dosya, B, tuttu, S, O, fy, fv, itkiC, tol, g, tam)
%RAPOR_YAZ  sonuc.md dosyasını koşu sonuçlarından üretir.
ad = 'ABC';
f = fopen(dosya, 'w', 'n', 'UTF-8');
kapat = onCleanup(@() fclose(f));
y = @(varargin) fprintf(f, varargin{:});

y('# Düşey iniş: Simulink sonuçları\n\n');
if all(tuttu)
    y('Beklenen değerlerin tümü tuttu. ');
else
    y('**%d değer tutmadı; model sonuca uydurulmadı.** ', nnz(~tuttu));
end
y('A ve C yerde duruyor; B yere %.2f m/s ile çarpıyor.\n\n', S(2,1).v_son);
y('Bu dosyayı `kos_ve_sina.m` üretir: `matlab -batch "kos_ve_sina"`\n\n');

y('## Beklenen ve bulunan\n\n');
y('Tuttu ölçütü: sapma, beklenen değerin son hanesinin yarısını aşmaz. Son hız ve son yükseklikte sınır 0.005.\n\n');
y('| Durum | Büyüklük | Beklenen | Bulunan | Sonuç |\n|---|---|---|---|---|\n');
for i = 1:size(B,1)
    s = 'tuttu';  if ~tuttu(i), s = '**TUTMADI**'; end
    if B{i,3} == 0
        y('| %s | %s | 0 | %.1e | %s |\n', B{i,1}, B{i,2}, B{i,4}, s);
    else
        y('| %s | %s | %g | %.5f | %s |\n', B{i,1}, B{i,2}, B{i,3}, B{i,4}, s);
    end
end
y('\nDurum C itkisi, yükseklik 1 mm''nin üstündeyken %.6fg ile %.6fg arasında kaldı. ', itkiC.enaz, itkiC.encok);
y('Bütün fren boyunca, son an da içinde, aralık %.6fg ile %.6fg. ', itkiC.enaz_tum, itkiC.encok_tum);
y('Bu sapma son 1 mm''de, yaklaşık %.0f ms içinde görülür ve sayısaldır: v^2/(2y) orada 0/0''a gider.\n\n', 1000*itkiC.sure);

y('## ode45 ile fark\n\n');
y('`coz_ode45.m` modeli kullanmaz; hareketi serbest düşüş, gecikme ve fren evrelerine bölüp çözer. ');
y('Tablo Simulink eksi ode45 farkıdır. Yol farkı, bütün kayıt anlarındaki en büyük mutlak farktır.\n\n');
y('| Durum | Bitiş anı (s) | Bitiş hızı (m/s) | Bitiş yüksekliği (m) | Yol farkı y (m) | Yol farkı v (m/s) | Kapalı çözümle bitiş anı farkı (s) |\n|---|---|---|---|---|---|---|\n');
for i = 1:3
    y('| %s | %.1e | %.1e | %.1e | %.1e | %.1e | %.1e |\n', ad(i), S(i,1).t_son-O(i,1).t_son, ...
        S(i,1).v_son-O(i,1).v_son, S(i,1).y_son-O(i,1).y_son, fy(i), fv(i), S(i,1).t_son-tam(i));
end

y('\n## Tolerans sınaması\n\n');
y('RelTol %g -> %g, AbsTol %g -> %g. Tablo, sıkı koşu eksi ilk koşu farkıdır.\n\n', ...
    tol(1,1), tol(2,1), tol(1,2), tol(2,2));
y('| Durum | Simulink bitiş anı (s) | Simulink bitiş hızı (m/s) | ode45 bitiş anı (s) | ode45 bitiş hızı (m/s) |\n|---|---|---|---|---|\n');
for i = 1:3
    y('| %s | %.1e | %.1e | %.1e | %.1e |\n', ad(i), S(i,2).t_son-S(i,1).t_son, ...
        S(i,2).v_son-S(i,1).v_son, O(i,2).t_son-O(i,1).t_son, O(i,2).v_son-O(i,1).v_son);
end
y(['\nA ve B''de farkın çok küçük olması beklenir: her evrede ivme sabit olduğundan çözüm ikinci derece ' ...
   'polinomdur ve ode45 yörüngeyi yuvarlama hatası düzeyinde çözer. A''nın bitiş anı buna rağmen daha duyarlıdır: ' ...
   'y = g(t_f-t)^2/2 eğrisi y = 0''a teğettir, yükseklikteki e kadar hata bitiş anını sqrt(2e/g) kadar kaydırır. C''de yere değerken v^2/(2y) 0/0''a gider; ' ...
   'bu yüzden bitiş anı toleransa daha duyarlıdır. İlk denemede (RelTol 1e-6, AbsTol 1e-8) C''nin bitiş anı ' ...
   '10.64105 s çıktı ve sıkı toleransla 2.3e-4 s oynadı; beklenen değer o zaman da tutuyordu. ' ...
   'Bu duyarlılığı azaltmak için ana tolerans sıkılaştırıldı. Simulink de ode45 çözücüsünü kullanır; ' ...
   'bağımsız olan, denklemlerin ve evrelerin kuruluşudur.\n\n']);

y('## Varsayımlar\n\n');
y('- Hava direnci yok, g = %.2f m/s^2 sabit, hareket yalnızca düşey.\n', g);
y('- u bir ivmedir (itki / kütle); yakıt tüketimi ve kütle değişimi hesaba katılmaz.\n');
y('- İtki anında açılır; motorun yükselme süresi yoktur.\n');
y('- 0.1 s gecikme, yüksekliğin eşiği geçtiği andan başlar. Bu sürede u = 0.\n');
y('- Durum C''de v^2/(2y), yerde 0/0 olur. Bölen için y en az 1e-9 m alınır.\n');
y('- Durum A ve C''de v ile y kuramsal olarak aynı anda sıfırlanır. Hangisinin önce yakalandığını yuvarlama hatası belirler; tablodaki küçük artık bundan gelir.\n');
y('- Çözücü: değişken adımlı ode45, en büyük adım 1 s. Olaylar Relational Operator bloklarının sıfır geçişi algılamasıyla bulunur.\n\n');

y('## Grafikler ve model\n\n');
y('![Yükseklik, hız ve itki](grafikler.png)\n\n![Üst düzey](model.png)\n\n');
y('![Ateşleme Mantığı](model_atesleme_mantigi.png)\n\n![İtki Yasası](model_itki_yasasi.png)\n\n![Durdurma](model_durdurma.png)\n\n');

y('## Her bloğun işi\n\n');
y('Açıklamalar modeldeki blokların Description alanından okunur.\n');
m = 'dusey_inis';
yer = {m, 'Üst düzey'; [m '/Ateşleme Mantığı'], 'Ateşleme Mantığı'
       [m '/İtki Yasası'], 'İtki Yasası'; [m '/Durdurma'], 'Durdurma'};
for i = 1:size(yer,1)
    y('\n### %s\n\n| Blok | Tür | İşi |\n|---|---|---|\n', yer{i,2});
    b = find_system(yer{i,1}, 'SearchDepth', 1, 'Type', 'Block');
    for k = 1:numel(b)
        if strcmp(b{k}, yer{i,1}), continue; end
        y('| %s | %s | %s |\n', get_param(b{k}, 'Name'), get_param(b{k}, 'BlockType'), ...
            get_param(b{k}, 'Description'));
    end
end
end
