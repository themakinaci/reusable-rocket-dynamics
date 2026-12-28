# Asama 3 kararli: AD, AG, ACI, SEMA, NIT, YARIM disaridan
import math
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
rho, mu, U, D, A = 1.15, 1.8e-5, 94.0, 9.0, 468.9
t0 = time.time(); a = math.radians(ACI); yon = [round(math.sin(a), 12), 0, round(math.cos(a), 12)]
oku_ag(f'../ag/{AG}.msh'); turbulans(); ozellik(rho, mu); referans(rho, U, A, D, mu)
m = S.setup.boundary_conditions.velocity_inlet['giris'].momentum
m.velocity_specification_method = 'Magnitude and Direction'; m.velocity_magnitude.value = U; m.flow_direction = yon
yaz('giris', json.dumps(m.get_state(), default=str))
S.solution.methods.p_v_coupling.flow_scheme = SEMA
yaz('yontem', json.dumps(S.solution.methods.get_state(), default=str))
c = 2.0 if YARIM else 1.0      # yarim modelde kuvvet iki katina cikarilir (alan yarilanir)
S.setup.reference_values.area = A/c
d = S.solution.report_definitions
for ad, v in (('cd', yon), ('cx', [1, 0, 0]), ('cy', [0, 1, 0]), ('cz', [0, 0, 1])):
    d.drag[ad] = {}; yaz(ad, json.dumps(d.drag[ad].get_state(), default=str)) if ad == 'cd' else None
    d.drag[ad].zones = ['govde']; d.drag[ad].force_vector = v
d.moment['my'] = {}; yaz('my', json.dumps(d.moment['my'].get_state(), default=str))
d.moment['my'].zones = ['govde']; d.moment['my'].mom_axis = [0, 1, 0]; d.moment['my'].mom_center = [0, 0, 0]
f = S.solution.monitor.report_files; f['rf'] = {}; f['rf'].report_defs = ['cd', 'cx', 'cy', 'cz', 'my']; f['rf'].file_name = AD+'.out'; f['rf'].print = True
olcut(1e-6)
S.solution.controls.limits.max_turb_visc_ratio = 1e12; yaz('sinir', S.solution.controls.limits.max_turb_visc_ratio())
turb_baslangic(U, yon, rho, mu)
S.solution.run_calculation.iterate(iter_count=NIT)
sakla(AD+'.cas.h5')
dene('kuvvet', lambda: T.report.forces.wall_forces('yes', *yon, 'yes', AD+'_kuvvet.txt'))
duvar_yaz3 = [xy(f'{AD}_{q}_z.xy', q, 'govde', (0, 0, 1)) for q in ('y-plus', 'pressure')]
yaz('SURE', time.time()-t0)
