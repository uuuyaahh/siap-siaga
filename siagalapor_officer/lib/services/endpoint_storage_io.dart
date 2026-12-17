import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<String?> readStoredEndpoint(String fileName) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    if (await file.exists()) {
      final text = (await file.readAsString()).trim();
      return text.isEmpty ? null : text;
    }
  } catch (_) {}
  return null;
}

Future<void> writeStoredEndpoint(String fileName, String? value) async {
  try {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    if (value == null || value.trim().isEmpty) {
      if (await file.exists()) await file.delete();
    } else {
      await file.writeAsString(value.trim());
    }
  } catch (_) {}
}
