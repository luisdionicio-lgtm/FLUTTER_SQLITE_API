# Mis notas — Semana 13

App Flutter de notas para Android y web basada en Semana13.docx.

Permite crear, consultar, editar y eliminar notas, marcar favoritas y buscar por título o contenido. Valida campos vacíos, confirma la eliminación y avisa al salir con cambios pendientes.

## Ejecutar

```sh
flutter pub get
flutter devices
flutter run -d ID_DEL_ANDROID
flutter run -d chrome --web-port 8080
```

## Compilar

```sh
flutter build apk --debug
flutter build web
```

APK: `build/app/outputs/flutter-apk/app-debug.apk`.
Web: servir la carpeta `build/web` mediante un servidor HTTP.

## Datos

Android usa SQLite (`notes.db`) con sqflite y path. Web guarda las notas en el almacenamiento local del navegador mediante shared_preferences. Los datos son independientes por dispositivo y por origen web; no hay sincronización. Borrar datos de la app o del navegador elimina las notas.

## Verificación

```sh
flutter analyze
flutter test --platform chrome
flutter test integration_test/notes_test.dart -d ID_DEL_ANDROID
```

La prueba verifica creación, validación, búsqueda, favoritas, edición, persistencia al reconstruir la app y eliminación en una pantalla móvil.
