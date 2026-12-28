# Asama 3 zamana bagli (YALNIZ TAM MODEL): ESKI (kararli tam), AD, DT, SURE disaridan
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
S.file.read_case_data(file_name=ESKI+'.cas.h5')
S.setup.general.solver.time = 'unsteady-2nd-order'
S.solution.methods.p_v_coupling.flow_scheme = SEMA
yaz('yontem', json.dumps(S.solution.methods.get_state(), default=str))
S.solution.controls.limits.max_turb_visc_ratio = 1e12; yaz('sinir', S.solution.controls.limits.max_turb_visc_ratio())
f = S.solution.monitor.report_files['rf']; f.file_name = AD+'.out'; f.frequency_of = 'time-step'; f.print = True
olcut2(*OLCUT)
r = S.solution.run_calculation; r.parameters.time_step_size = DT
n = round(SURE/DT); p = 40
for k in range(0, n, p):     # ara kayitli: kesilirse son durumdan surdurulur
    r.dual_time_iterate(time_step_count=min(p, n-k), max_iter_per_step=NIC)
    sakla(AD+f'_ara{(k//p) % 2}.cas.h5')
sakla(AD+'.cas.h5')
