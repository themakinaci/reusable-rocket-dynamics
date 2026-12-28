"""Fluent'i arayuzsuz calistirir, 'KOSU_BITTI' gorunce ya da hata olunca yalniz kendi surec agacini kapatir.
Kullanim: python kos.py klasor dosya.py [cekirdek=4] [boyut=2ddp] [zaman_siniri_s] ['degisken=deger'] [kayit_adi]"""
import sys, os, subprocess, time
F = r"C:\Program Files\ANSYS Inc\v261\fluent\ntbin\win64\fluent.exe"
kl, py = sys.argv[1], sys.argv[2]
n = sys.argv[3] if len(sys.argv) > 3 else '4'
boy = sys.argv[4] if len(sys.argv) > 4 else '2ddp'
sinir = float(sys.argv[5]) if len(sys.argv) > 5 else 6*3600
os.chdir(kl); ad = sys.argv[7] if len(sys.argv) > 7 else os.path.splitext(py)[0]
ek = sys.argv[6] if len(sys.argv) > 6 else ''
open(ad+'_gunluk.py', 'w').write("import traceback\n"
    "S = solver.settings if hasattr(solver, 'settings') else solver\nT = solver.tui if hasattr(solver, 'tui') else None\n"
    f"{ek}\ntry:\n    exec(open({py!r}, encoding='utf-8').read(), globals())\n    print('KOSU'+'_TAMAM', flush=True)\n"
    "except BaseException:\n    print('KOSU'+'_HATA', traceback.format_exc(), flush=True)\n"
    "for f in (lambda: solver.exit(), lambda: solver.tui.exit('yes'), lambda: tui.exit('yes')):\n"
    "    try: f(); break\n    except BaseException as e: print('cikis', repr(e)[:200], flush=True)\n"
    "print('KOSU'+'_BITTI', flush=True)\n")
t0 = time.time()
with open(ad+'.log', 'w') as lg:
    p = subprocess.Popen([F, boy, *os.environ.get('GRAFIK', '-g').split(), '-t'+n, '-wait', '-py', '-i', ad+'_gunluk.py'], stdout=lg, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL)
son = 'zaman siniri'
while time.time()-t0 < sinir:
    m = open(ad+'.log', errors='replace').read()
    if 'KOSU_TAMAM' in m: son = 'bitti'; break
    if 'KOSU_HATA' in m: son = 'HATA'; break
    if 'An error or interrupt occurred' in m or 'license problem' in m: son = 'HATA'; break
    if p.poll() is not None: son = 'surec kapandi'; break
    time.sleep(1)
time.sleep(4)
subprocess.run(['taskkill', '/F', '/T', '/PID', str(p.pid)], capture_output=True)
print(f'{ad}: {son}, {time.time()-t0:.0f} s')
sys.exit(0 if son == 'bitti' else 1)
