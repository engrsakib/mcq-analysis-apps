import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Debug-mode NDJSON logger (file + console; no network).
class PdfDebugLog {
  PdfDebugLog._();

  static const _sessionId = 'f08b64';
  static const _logFileName = 'debug-f08b64.log';

  static void log({
    required String hypothesisId,
    required String location,
    required String message,
    Map<String, Object?> data = const {},
    String runId = 'post-fix-4',
  }) {
    final payload = <String, Object?>{
      'sessionId': _sessionId,
      'runId': runId,
      'hypothesisId': hypothesisId,
      'location': location,
      'message': message,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };

    // #region agent log
    final line = jsonEncode(payload);
    if (kDebugMode) {
      debugPrint('[pdf-debug] $line');
    }
    if (kIsWeb) return;

    try {
      File(_logFileName).writeAsStringSync('$line\n', mode: FileMode.append);
    } catch (_) {}

    getApplicationDocumentsDirectory().then((dir) {
      File('${dir.path}/$_logFileName').writeAsStringSync(
        '$line\n',
        mode: FileMode.append,
      );
    }).catchError((_) {});
    // #endregion
  }
}
