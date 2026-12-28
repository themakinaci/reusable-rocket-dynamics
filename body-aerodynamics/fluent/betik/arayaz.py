# Kaba ag cozumunu ara deger dosyasina yazar; ince ag bu dosyadan baslatilir. CAS, IP disaridan verilir
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
if 'IPYAZ' not in globals(): S.file.read_case_data(file_name=CAS+'.cas.h5')
w = S.file.interpolate.write_data
z = list(S.setup.cell_zone_conditions.fluid.keys()); yaz('bolge', z)
for a in ('locations', 'fields', 'cell_zones'): dene(a, lambda: getattr(w, a).allowed_values())
F = ['pressure', 'x-velocity', 'y-velocity', 'k', 'omega']
for kw in (dict(cell_zones=z, fields=F, binary_format=False), dict(cell_zones=z, locations='cell-centers', fields=F, binary_format=False), dict(cell_zones=z, fields=['pressure', 'x-velocity', 'y-velocity', 'turb-kinetic-energy', 'specific-diss-rate'], binary_format=False)):
    if not os.path.exists(IP): dene('yaz', lambda: w(file_name=IP, **kw))
yaz('boyut', os.path.getsize(IP))
