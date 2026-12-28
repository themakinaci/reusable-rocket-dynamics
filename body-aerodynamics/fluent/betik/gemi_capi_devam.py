# Gemi capi: yerlesmis cozumden surdurme. ESKI, AD, DT, SURE; istege bagli SIKI (olcut), LIM, IP, IPYAZ disaridan verilir
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
S.file.read_case_data(file_name=ESKI+'.cas.h5')
f = S.solution.monitor.report_files['rf']; f.file_name = AD+'.out'
if 'SIKI' in globals(): olcut2(*SIKI)
if 'LIM' in globals(): S.solution.controls.limits.max_turb_visc_ratio = LIM; yaz('sinir', S.solution.controls.limits.max_turb_visc_ratio())
if 'IP' in globals(): S.file.interpolate.read_data(file_name=IP); yaz('ara deger okundu')
r = S.solution.run_calculation; r.parameters.time_step_size = DT
t0 = time.time(); n = round(SURE/DT)
for k in range(0, n, 40):       # SAAT (saniye) dolunca durur ve kaydeder
    r.dual_time_iterate(time_step_count=min(40, n-k), max_iter_per_step=60)
    if time.time()-t0 > {'d2_lim': 1400, 'd1_lim_dt2': 540}.get(AD, 1e9): yaz('sure sinirinda duruldu, adim', k+40); break
sakla(AD+'.cas.h5')
if 'IPYAZ' in globals(): CAS, IP = AD, IPYAZ; exec(open('../betik/arayaz.py', encoding='utf-8').read(), globals())
