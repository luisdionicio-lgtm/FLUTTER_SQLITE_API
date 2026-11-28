import 'dart:io';
import 'dart:convert';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final root = Directory(
    Platform.environment['TASKFLOW_EVIDENCE_DIR'] ?? 'build/evidence',
  );
  await root.create(recursive: true);
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      await File('${root.path}/capturas/$name.png')
          .create(recursive: true)
          .then((file) => file.writeAsBytes(bytes));
      return true;
    },
    responseDataCallback: (data) async {
      final summary = Map<String, dynamic>.from(data ?? {})
        ..remove('screenshots');
      await File(
        '${root.path}/${Platform.environment['TASKFLOW_EVIDENCE_REPORT'] ?? 'resultados_capturas.json'}',
      ).writeAsString(const JsonEncoder.withIndent('  ').convert(summary));
    },
    writeResponseOnFailure: true,
  );
}
