# Evidencias de TaskFlow Pro — 27/11/2026

[Descargar el Word con capturas completas](Evidencias_TaskFlow_Pro_Motorola.docx)

- `capturas/`: capturas completas del Motorola real y de Visual Studio Code.
- `resultados_pruebas.txt`: extractos de resultados reales, sin direcciones de depuración.
- `validacion.json`: comprobación de API, importación, persistencia y CRUD sin internet.
- Las consultas SQL están en `../consulta_tareas_academicas.sql` y `../consulta_fecha_y_api.sql`.

API pública: https://jsonplaceholder.typicode.com/todos

La API devuelve tareas genéricas; la tarea importada se adaptó localmente al ensayo de pretesis. Las tareas académicas y sus cambios se guardan en SQLite del Motorola, sin sincronización al servidor. VS Code consulta una copia actualizada por USB. No se publica la base de datos ni las copias privadas.

Las pruebas Android con `flutter test` utilizan `--no-uninstall`. Los recorridos con capturas usan `flutter drive --keep-app-running --driver=test_driver/evidence_driver.dart --target=integration_test/evidence_test.dart`. Para la prueba sin internet: `python3 scripts/run_offline_evidence.py`; restaura la conexión al terminar. El recorrido académico escribe en la base real del dispositivo: revisar el guion antes de repetirlo.
