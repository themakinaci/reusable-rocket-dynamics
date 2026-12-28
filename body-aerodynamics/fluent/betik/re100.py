# Re=100. Genel surucu: KOSULAR = (ad, ag, dt, T_son)
exec(open('../betik/ortak.py', encoding='utf-8').read(), globals())
SEMA, ITER = 'Coupled', 12
for ad, ag, dt, Tson in KOSULAR:
    t0 = time.time()
    oku_ag(f'../ag/{ag}.msh', 'unsteady-2nd-order'); S.setup.models.viscous.model = 'laminar'
    ozellik(1, 1/100); referans(1, 1, 1, 1, 1/100); giris2b(1)
    S.solution.methods.p_v_coupling.flow_scheme = SEMA
    rapor(f'{ad}.out', ['silindir'], True); olcut2()
    S.solution.initialization.initialization_type = 'standard'
    S.solution.initialization.defaults = {'pressure': 0, 'x-velocity': 1, 'y-velocity': 0}
    S.solution.initialization.initialize()
    r = S.solution.run_calculation
    r.parameters.time_step_size = dt
    # simetriyi bozmak icin ilk 2 s silindir yuzeyi 1 rad/s doner, sonra durur
    w = S.setup.boundary_conditions.wall['silindir'].momentum
    w.wall_motion = 'Moving Wall'; w.rotating = True; w.rotation_speed.value = 1.0
    r.dual_time_iterate(time_step_count=round(2/dt), max_iter_per_step=ITER)
    w.rotation_speed.value = 0.0; w.wall_motion = 'Stationary Wall'
    yaz('duvar', json.dumps(w.get_state(), default=str))
    r.dual_time_iterate(time_step_count=round((Tson-2)/dt), max_iter_per_step=ITER)
    sakla(f'{ad}.cas.h5'); yaz('SURE', ad, time.time()-t0)
