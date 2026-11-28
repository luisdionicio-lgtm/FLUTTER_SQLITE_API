#!/usr/bin/env python3
"""Prueba offline en Android y restaura siempre la conectividad anterior."""
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
adb = str(Path.home()/'Library/Android/sdk/platform-tools/adb')
device = os.environ.get('ANDROID_SERIAL') or subprocess.check_output([adb,'get-serialno'],text=True).strip()
def shell(*args):
    return subprocess.check_output([adb,'-s',device,'shell',*args],text=True).strip()
wifi = shell('settings','get','global','wifi_on')
data = shell('settings','get','global','mobile_data')
airplane = shell('settings','get','global','airplane_mode_on')
out = Path(os.environ.get('TASKFLOW_EVIDENCE_DIR','build/evidence')).resolve()
(out/'logs').mkdir(parents=True,exist_ok=True)
commands = [
 ('06_crud_offline_motorola.txt',['flutter','test','--no-pub','integration_test/offline_test.dart','-d',device,'--no-uninstall']),
 ('07_capturas_offline_motorola.txt',['flutter','drive','--no-pub','--keep-app-running','--driver','test_driver/evidence_driver.dart','--target','integration_test/offline_evidence_test.dart','-d',device]),
]
if '--capture-only' in sys.argv:
    commands=commands[1:]
result=0
try:
    shell('cmd','connectivity','airplane-mode','enable')
    shell('svc','wifi','disable');shell('svc','data','disable')
    import time
    time.sleep(3)
    print(f'Conectividad temporalmente desactivada. Ejecutando {len(commands)} verificaciones en Motorola.',flush=True)
    for filename,command in commands:
        env=dict(os.environ,TASKFLOW_EVIDENCE_REPORT='resultados_offline.json')
        with (out/'logs'/filename).open('w') as log:
            code=subprocess.run(command,cwd=ROOT,env=env,stdout=log,stderr=subprocess.STDOUT).returncode
        print(filename, 'APROBADO' if code==0 else 'FALLÓ',flush=True)
        if code: result=code;break
finally:
    if airplane=='0':shell('cmd','connectivity','airplane-mode','disable')
    shell('svc','wifi','enable' if wifi in ('1','2') else 'disable')
    shell('svc','data','enable' if data=='1' else 'disable')
    print('Conectividad anterior restaurada. wifi='+shell('settings','get','global','wifi_on')+' datos='+shell('settings','get','global','mobile_data'),flush=True)
sys.exit(result)
