#!/usr/bin/env python3
"""Prueba la interfaz y la API en el Motorola, con Wi-Fi apagado y datos activos."""
import subprocess
from pathlib import Path
adb = str(Path.home() / 'Library/Android/sdk/platform-tools/adb')
device = subprocess.check_output([adb, 'get-serialno'], text=True).strip()
if device in ('unknown', ''):
    raise SystemExit('Conecta un solo Android autorizado por USB.')
def shell(*args):
    return subprocess.check_output([adb, '-s', device, 'shell', *args], text=True).strip()
wifi = shell('settings', 'get', 'global', 'wifi_on')
if shell('settings', 'get', 'global', 'mobile_data') != '1':
    raise SystemExit('Activa los datos móviles antes de ejecutar esta prueba.')
try:
    shell('svc', 'wifi', 'disable')
    print('Pruebas reales en Motorola con datos móviles y Wi-Fi apagado.', flush=True)
    result = subprocess.run(['flutter', 'test', 'integration_test/full_mobile_test.dart', '-d', device, '--no-uninstall'],
        cwd=Path(__file__).resolve().parents[1])
finally:
    if wifi in ('1', '2'):
        shell('svc', 'wifi', 'enable')
    print('Wi-Fi restaurado al estado anterior; datos móviles sin modificar.', flush=True)
raise SystemExit(result.returncode)
