import 'package:dlna_dart/dlna.dart';

/// Treat legacy Lebo control URLs as relative paths, not URI schemes.
void normalizeLegacyDlnaControlUrls(DLNADevice device) {
  for (final service in device.info.serviceList) {
    final path = service['controlURL'];
    if (path is! String) continue;
    const prefix = '_urn:schemas-upnp-org:service:';
    // An explicit root-relative path avoids URI scheme ambiguity and the
    // literal /./ segment emitted by newer dlna_dart releases.
    if (path.startsWith(prefix)) {
      service['controlURL'] = '/$path';
    } else if (path.startsWith('./$prefix')) {
      service['controlURL'] = path.substring(1);
    }
  }
}
