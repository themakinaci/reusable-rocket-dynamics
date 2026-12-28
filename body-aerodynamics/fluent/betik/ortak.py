# Fluent icindeki Python gunlugunden exec ile okunur; S = ayar koku, T = metin arayuzu
import json, time, os
def yaz(*a): print('##', *a, flush=True)
def dene(ad, f):
    try:
        r = f(); yaz(ad, 'tamam', '' if r is None else json.dumps(r, default=str)[:1500]); return r
    except Exception as e: yaz(ad, 'HATA', repr(e)[:900])
def oku_ag(yol, zaman='steady'):
    S.file.read_case(file_name=yol)
    S.mesh.check(); S.mesh.quality()
    S.setup.general.solver.time = zaman
def ozellik(rho, mu):
    m = S.setup.materials.fluid['air']; m.density.value = rho; m.viscosity.value = mu
def referans(rho, U, alan, boy, mu):
    r = S.setup.reference_values
    r.area = alan; r.density = rho; r.velocity = U; r.length = boy; r.viscosity = mu; r.pressure = 0
def giris2b(U):
    m = S.setup.boundary_conditions.velocity_inlet['giris'].momentum
    m.velocity_specification_method = 'Magnitude and Direction'
    m.velocity_magnitude.value = U
    dene('yon', lambda: setattr(m, 'flow_direction', [1, 0]))
    yaz('giris', json.dumps(S.setup.boundary_conditions.velocity_inlet['giris'].get_state(), default=str))
def rapor(dosya, duvar, sure=False):
    d = S.solution.report_definitions
    d.drag['cd'] = {}; d.drag['cd'].zones = duvar; d.drag['cd'].force_vector = [1, 0, 0]
    d.lift['cl'] = {}; d.lift['cl'].zones = duvar; d.lift['cl'].force_vector = [0, 1, 0]
    f = S.solution.monitor.report_files; f['rf'] = {}
    f['rf'].report_defs = ['cd', 'cl']; f['rf'].file_name = dosya
    if sure:
        f['rf'].frequency_of = 'time-step'
        dene('rf-xy', lambda: setattr(f['rf'], 'itr_index', '1'))
    f['rf'].print = True
def olcut(v):
    e = S.solution.monitor.residual.equations
    for k in e.keys(): e[k].absolute_criteria = v
def sakla(ad):
    S.file.write_case_data(file_name=ad)
def xy(dosya, alan, yuzey, yon=(1, 0)):
    """alan degerini, konumun yon dogrultusundaki izdusumune karsi yazar (dugum degerleri)"""
    dene('xy '+dosya, lambda: T.plot.plot('yes', dosya, 'yes', 'no', 'no', alan, 'yes', *yon, yuzey, '()'))
def duvar_yaz(on, yuzey, alanlar):
    """her alan icin x'e ve y'ye karsi iki dosya; nokta sirasi ayni oldugundan aci sonradan hesaplanir"""
    for a in alanlar:
        xy(f'{on}_{a}_x.xy', a, yuzey, (1, 0)); xy(f'{on}_{a}_y.xy', a, yuzey, (0, 1))
def olcut2(c=2e-3, v=1e-7, t=1e-3):
    """zamana bagli kosularda adim ici olcut: sureklilik c, digerleri v"""
    e = S.solution.monitor.residual.equations
    for k in e.keys(): e[k].absolute_criteria = c if k == 'continuity' else (t if k in ('k', 'omega') else v)
def turbulans(tur='sst', TI=0.01, oran=5):
    v = S.setup.models.viscous; v.model = 'k-omega'; v.k_omega_model = 'sst'
    for z, b in (('giris', S.setup.boundary_conditions.velocity_inlet), ('cikis', S.setup.boundary_conditions.pressure_outlet)):
        t = b[z].turbulence
        dene(z+' turb', lambda: t.set_state({'turbulent_intensity': TI, 'turbulent_viscosity_ratio': oran} if z == 'giris' else
             {'backflow_turbulent_intensity': TI, 'backflow_turbulent_viscosity_ratio': oran}))
        yaz(z, json.dumps(t.get_state(), default=str))
    yaz('model', json.dumps(v.get_state(), default=str))
def turb_baslangic(U, yon, rho, mu, TI=0.01, oran=5):
    k = 1.5*(TI*U)**2; w = rho*k/(oran*mu)
    d = {'pressure': 0, 'x-velocity': U*yon[0], 'y-velocity': U*yon[1], 'k': k, 'omega': w}
    if len(yon) == 3: d['z-velocity'] = U*yon[2]
    i = S.solution.initialization; i.initialization_type = 'standard'; i.defaults = d; i.initialize()
