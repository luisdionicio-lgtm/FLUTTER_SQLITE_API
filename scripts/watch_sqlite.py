#!/usr/bin/env python3
"""Refleja SQLite Android en VS Code. Solo lectura del móvil; nunca sube archivos."""
import argparse
import hashlib
import io
import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import tarfile
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--device', default=os.environ.get('ANDROID_SERIAL'))
parser.add_argument('--interval', type=float, default=2)
parser.add_argument('--once', action='store_true')
args = parser.parse_args()
sdk_adb = Path.home() / 'Library/Android/sdk/platform-tools/adb'
adb = shutil.which('adb') or str(sdk_adb)
command = [adb] + (['-s', args.device] if args.device else [])
destination = ROOT / 'database_export/taskflow.db'
destination.parent.mkdir(exist_ok=True)
last_hash = None
last_error = None
print(f'SQLite Android → {destination}\nAbre la tabla tasks y refresca tu visor SQLite. Ctrl+C para detener.', flush=True)
while True:
    try:
        archive = subprocess.run(command + ['exec-out',
            "run-as com.example.app_13 sh -c 'cd databases && tar -cf - taskflow.db*'"],
            check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=12).stdout
        if archive.startswith(b'run-as:') or not archive:
            raise RuntimeError('Instala y abre TaskFlow Pro en modo debug; revisa la conexión USB autorizada.')
        digest = hashlib.sha256(archive).hexdigest()
        if digest != last_hash:
            with tempfile.TemporaryDirectory(prefix='taskflow-snapshot-') as folder:
                with tarfile.open(fileobj=io.BytesIO(archive), mode='r:') as bundle:
                    for member in bundle.getmembers():
                        if member.name not in ('taskflow.db','taskflow.db-wal','taskflow.db-shm','taskflow.db-journal'):
                            continue
                        source = bundle.extractfile(member)
                        if source is not None:
                            (Path(folder) / member.name).write_bytes(source.read())
                with sqlite3.connect(Path(folder) / 'taskflow.db', timeout=2) as source:
                    if source.execute('PRAGMA quick_check').fetchone()[0] != 'ok':
                        raise RuntimeError('La captura está ocupada; se volverá a intentar.')
                    count = source.execute('SELECT COUNT(*) FROM tasks').fetchone()[0]
                    with sqlite3.connect(destination, timeout=2) as target:
                        source.backup(target)
            last_hash = digest
            print(f'{time.strftime("%H:%M:%S")} · copia actualizada · {count} tareas', flush=True)
        last_error = None
        if args.once:
            break
    except KeyboardInterrupt:
        break
    except Exception as exc:
        message = str(exc)
        if last_error != message:
            print(f'Esperando al móvil/base disponible: {message}', flush=True)
        last_error = message
        if args.once:
            raise SystemExit(1)
    time.sleep(max(args.interval, 1))
