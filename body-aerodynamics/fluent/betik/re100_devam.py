# Re=100: yerlesmis cozumden baska zaman adimiyla surdurme. ESKI, AD, DT, SURE disaridan verilir
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
S.file.read_case_data(file_name=ESKI+'.cas.h5')
f = S.solution.monitor.report_files['rf']; f.file_name = AD+'.out'
if 'SIKI' in globals(): olcut2(1e-4, 1e-8)
r = S.solution.run_calculation; r.parameters.time_step_size = DT
r.dual_time_iterate(time_step_count=round(SURE/DT), max_iter_per_step=20)
sakla(AD+'.cas.h5')
