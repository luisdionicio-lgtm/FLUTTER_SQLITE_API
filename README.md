# TaskFlow Pro

Gestor de tareas Flutter para Android, con SQLite local y consumo de la API REST
pública de JSONPlaceholder. Actualiza el proyecto original de Semana 13.

## Cómo funciona cada pantalla

| Pantalla | Acción y respuesta de la app |
| --- | --- |
| Inicio | Lee las tareas locales y muestra totales, progreso y próximos vencimientos. Los indicadores se actualizan después de guardar un cambio. |
| Mis tareas | Lista los registros de SQLite. La búsqueda y los filtros muestran las coincidencias; completar una tarea actualiza su estado y las estadísticas. |
| Nueva tarea y edición | Valida el título y guarda título, descripción, categoría, prioridad y fecha opcional. Al guardar, vuelve a consultar SQLite y muestra la información actualizada. |
| Detalle | Muestra los datos guardados y permite editar, completar o eliminar. Eliminar pide confirmación y retira el registro de la base y la lista. |
| Importar | Al pulsar Consultar API, ejecuta `GET https://jsonplaceholder.typicode.com/todos`. Con HTTP 200 convierte el JSON en tareas; guarda solo las seleccionadas y evita duplicados por `api_id`. Si no hay conexión, muestra un error y permite reintentar. |
| Estadísticas | Calcula los totales, el progreso y la actividad a partir de las tareas locales. |

El recorrido de datos es **pantalla → ApiService → respuesta JSON → Task.fromApi → selección → SQLite → actualización de la interfaz**. Las tareas creadas manualmente se guardan directamente en SQLite. El CRUD funciona sin internet; consultar tareas nuevas de la API requiere conexión. En Android la base es SQLite; en web los datos se guardan en el navegador y son independientes del celular.

El código está en `lib/services/api_service.dart` (petición y errores), `lib/models/task.dart` (conversión JSON), `lib/database/database_helper.dart` (base y CRUD) y `lib/providers/task_provider.dart` (actualización del estado).

## Funciones

- Inicio con saludo, fecha, totales, progreso y próximos vencimientos.
- Crear, consultar, editar, completar y eliminar tareas sin internet.
- Búsqueda por título y filtros combinables por estado, categoría y prioridad.
- Formulario con validación, fecha, hora, descripción y confirmación al descartar.
- Consulta HTTP GET, selección individual/múltiple e importación de tareas.
- Prevención de importaciones duplicadas mediante `api_id UNIQUE`.
- Estadísticas calculadas con los registros reales, sin datos precargados.
- Tema oscuro Material 3, paleta azul de la referencia, paisaje de montañas e icono generado con IA.
- Cambios reflejados en la interfaz después de completar cada operación SQLite.

La importación consulta [JSONPlaceholder](https://jsonplaceholder.typicode.com/).
La API no proporciona categorías ni vencimiento: se asigna categoría Otros,
prioridad Media y fecha opcional. Se conserva el estado recibido y todo puede
editarse localmente. No se envían creaciones, cambios ni eliminaciones al servidor.

## Requisitos

Flutter compatible con Dart 3.13.4 o posterior, Android SDK, Java 17 y un teléfono
con depuración USB. El proyecto se verificó con Flutter 3.47.5 y un Motorola Edge
50 Fusion con Android 16. Las dependencias exactas están en `pubspec.lock`.

```sh
flutter doctor
flutter pub get
flutter devices
```

## Instalación desde el repositorio

Instalar Git, Flutter, Android SDK y Java 17. Después, descargar el proyecto y sus dependencias:

```sh
git clone https://github.com/luisdionicio-lgtm/FLUTTER_SQLITE_API.git
cd FLUTTER_SQLITE_API
flutter doctor
flutter pub get
flutter devices
flutter run -d ID_DEL_ANDROID
```

Reemplazar `ID_DEL_ANDROID` por el identificador mostrado en `flutter devices`. El teléfono debe estar desbloqueado, conectado por USB y autorizado para depuración. La base se crea automáticamente al abrir la app; no requiere instalar un servidor ni configurar claves API.

Para instalar un APK de demostración en el teléfono conectado:

```sh
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Abrir **TaskFlow Pro** desde el teléfono. `-r` actualiza la instalación existente conservando sus datos. Desinstalar la app borra su almacenamiento local.

## Ejecutar desde Visual Studio Code

1. Abrir esta carpeta como proyecto en VS Code e instalar las extensiones Flutter y Dart.
2. Activar Opciones de desarrollador y Depuración USB en Android.
3. Conectar el teléfono con un cable que transfiera datos y aceptar la autorización RSA.
4. Seleccionar el teléfono en la barra de dispositivos de Flutter y pulsar F5.

También se puede ejecutar desde la terminal, reemplazando el ID por el mostrado
por `flutter devices`:

```sh
flutter run -d ID_DEL_ANDROID
```

La tarea de VS Code **TaskFlow: ejecutar en Motorola** permite iniciar Flutter.
El modo debug facilita inspeccionar la base con `run-as`; el teléfono puede seguir
usando datos móviles para la API. El CRUD funciona sin Wi-Fi, datos móviles ni USB.

## SQLite del teléfono en VS Code

La app Android crea `taskflow.db`, tabla `tasks`, dentro de su almacenamiento privado.
No se recrea al iniciar. Los campos son `id`, `title`, `description`, `due_date`,
`category`, `priority`, `completed`, `api_id`, `created_at` y `updated_at`.
Las fechas se guardan en ISO 8601 y `completed` como 0 o 1.

Para consultar la base del teléfono con tu extensión SQLite:

```sh
python3 scripts/watch_sqlite.py
```

Si hay más de un dispositivo:

```sh
python3 scripts/watch_sqlite.py --device ID_DEL_ANDROID
```

Abrir `database_export/taskflow.db` y seleccionar `tasks`. El script consulta el
móvil por USB aproximadamente cada dos segundos y actualiza la copia cuando hay
cambios. Usa una copia temporal con los archivos auxiliares de SQLite, comprueba
su integridad y realiza un backup SQLite hacia el archivo local. Si la base está
ocupada o el teléfono se desconecta, reintenta.

La tarea **TaskFlow: SQLite del móvil en vivo** inicia este seguimiento desde
Terminal → Ejecutar tarea. Pulsa Actualizar en tu extensión si el visor conserva
resultados anteriores. La copia es para consulta: editarla en VS Code no modifica
el móvil. El flujo es teléfono → computadora; no es sincronización bidireccional.
No se necesita internet para copiar la base.

Para obtener una sola captura:

```sh
python3 scripts/watch_sqlite.py --once
```

`database_export/` está excluido de Git para proteger tus datos. El código original
se conserva localmente en `backups/semana13/`; `notes.db` pertenece a la aplicación
anterior y no se importa automáticamente como tareas.

## Pruebas

```sh
flutter analyze
flutter test
flutter test integration_test/taskflow_test.dart -d ID_DEL_ANDROID --no-uninstall
```

- `test/`: CRUD con SQLite real mediante FFI, persistencia, restricciones, estadísticas,
  doble pulsación, servicio HTTP, fallos/timeout y flujos de interfaz.
- `integration_test/taskflow_test.dart`: SQLite del Android, API real, importación,
  edición y eliminación de tarea importada, cierre/reapertura de la base.
- `integration_test/full_mobile_test.dart`: interfaz en el Android, validación,
  creación, búsqueda, cambio de estado, edición, confirmación de eliminación,
  importación múltiple desde la API real y tratamiento de errores simulados.
- `integration_test/offline_test.dart`: ejecutar con Wi-Fi y datos desactivados;
  verifica error de conexión real y CRUD SQLite con persistencia.

Para probar la interfaz y la API **con datos móviles**, conectar un solo Android,
activar sus datos y ejecutar:

```sh
python3 scripts/run_mobile_tests.py
```

Ese script apaga temporalmente Wi-Fi y restaura su estado anterior al terminar;
no modifica los datos móviles. Las pruebas de interfaz usan una base temporal de
SQLite para no mezclar registros de prueba con tus tareas. La prueba de importación
y persistencia limpia únicamente los registros que crea.

### Verificación realizada el 25 de noviembre de 2026

Se ejecutaron análisis estático, nueve pruebas locales, pruebas de SQLite/API real
en el Motorola, prueba de CRUD sin conexión con Wi-Fi y datos apagados y pruebas
nativas de interfaz/API con datos móviles. Ver el resultado de cada comando al
repetir la verificación: no se requiere internet para el CRUD, pero sí para las
pruebas que consultan la API real.

## Generar APK

```sh
flutter build apk --debug
flutter build apk --release
```

Resultados en `build/app/outputs/flutter-apk/`. El APK debug permite la demostración
y el visor SQLite por USB. La configuración release usa actualmente la firma de
desarrollo; para publicar en Google Play hay que configurar una clave propia fuera
del repositorio. Ningún APK contiene datos personales de la base del teléfono.

## Versión web

```sh
flutter run -d chrome
flutter build web --no-web-resources-cdn
```

Servir `build/web` con un servidor HTTP. En web se conserva el CRUD usando el
almacenamiento local del navegador mediante shared_preferences. SQLite con sqflite
se usa en Android. Los datos web son independientes de los del teléfono; no hay
sincronización por red ni cuentas de usuario.

## Organización

`lib/core` contiene tema y colores; `models`, el modelo Task; `database`, la conexión
y CRUD; `services`, el cliente REST; `repositories`, el acceso a datos; `providers`,
el estado con ChangeNotifier; `screens`, las vistas; `widgets`, componentes comunes.
`assets/branding` incluye el icono original de IA y su prompt.

## Datos y configuración privada

No se guardan claves API ni credenciales en el código. No se usa Firebase ni un
servidor propio. La base permanece en el dispositivo; las consultas a la API no
transmiten tus tareas. Están excluidos de Git bases de datos, copias del teléfono,
`.env`, claves de firma, `local.properties`, cachés y compilaciones.

## Evidencias académicas

El [documento Word con capturas completas](docs/evidencias/Evidencias_TaskFlow_Pro_Motorola.docx) y las capturas seleccionadas están en `docs/evidencias/`. El recorrido se ejecutó en el Motorola real con su conexión móvil. Los guiones `integration_test/evidence_test.dart` y `integration_test/offline_evidence_test.dart` generan capturas con `test_driver/evidence_driver.dart` mediante `flutter drive`. El recorrido académico escribe las tareas solicitadas en la base real, por lo que debe ejecutarse únicamente para esa demostración.

Se utiliza `--no-uninstall` al ejecutar `flutter test` en Android para conservar la aplicación y sus datos al terminar. El visor SQLite sigue siendo una copia por USB, no una sincronización hacia la base del teléfono.

En los recorridos con `flutter drive` se utiliza `--keep-app-running` para evitar desinstalar la app y perder sus datos al finalizar.
