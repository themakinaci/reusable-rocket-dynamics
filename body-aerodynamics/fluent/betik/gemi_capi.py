# Asama 2: AD, AG, DT, TSON disaridan
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
rho, mu, U, D = 1.15, 1.8e-5, 94.0, 9.0
t0 = time.time()
oku_ag(f'../ag/{AG}.msh', 'unsteady-2nd-order'); turbulans(); ozellik(rho, mu); referans(rho, U, D, D, mu); giris2b(U)
S.solution.methods.p_v_coupling.flow_scheme = 'Coupled'
yaz('yontem', json.dumps(S.solution.methods.spatial_discretization.get_state()), S.solution.methods.transient_formulation())
rapor(f'{AD}.out', ['silindir'], True); olcut2(2e-3, 1e-5)
turb_baslangic(U, (1, 0), rho, mu)
r = S.solution.run_calculation; r.parameters.time_step_size = DT
w = S.setup.boundary_conditions.wall['silindir'].momentum
w.wall_motion = 'Moving Wall'; w.rotating = True; w.rotation_speed.value = U/D   # simetri bozma: cevre hizi U/2
n0 = round(2*D/U/DT)
r.dual_time_iterate(time_step_count=n0, max_iter_per_step=20)
w.rotation_speed.value = 0.0; w.wall_motion = 'Stationary Wall'
yaz('duvar', json.dumps(w.get_state(), default=str))
r.dual_time_iterate(time_step_count=round(TSON/DT)-n0, max_iter_per_step=20)
sakla(f'{AD}.cas.h5'); yaz('SURE', time.time()-t0)
