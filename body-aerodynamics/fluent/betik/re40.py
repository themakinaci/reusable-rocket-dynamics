exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
for k in (K,):
    t0 = time.time()
    oku_ag(f'../ag/s{k}.msh'); S.setup.models.viscous.model = 'laminar'
    ozellik(1, 1/40); referans(1, 1, 1, 1, 1/40); giris2b(1)
    rapor(f're40_s{k}.out', ['silindir']); olcut(1e-9)
    S.solution.initialization.initialization_type = 'standard'
    S.solution.initialization.defaults = {'pressure': 0, 'x-velocity': 1, 'y-velocity': 0}
    S.solution.initialization.initialize()
    S.solution.run_calculation.iterate(iter_count=1500)
    sakla(f're40_s{k}.cas.h5')
    dene('kuvvet', lambda: T.report.forces.wall_forces('yes', 1, 0, 'yes', f're40_s{k}_kuvvet.txt'))
    dene('cizgi', lambda: S.results.surfaces.iso_surface.__setitem__('eksen', {'field': 'y-coordinate', 'iso_values': [1e-5]}))
    xy(f're40_s{k}_eksen.xy', 'x-velocity', 'eksen')
    duvar_yaz(f're40_s{k}', 'silindir', ['pressure', 'x-wall-shear'])
    yaz(f'SURE s{k}', time.time()-t0)
