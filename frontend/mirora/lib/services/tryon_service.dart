import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// Holds the latest generated image so the result screen can pick it up
/// without depending on the router.
class LastTryOnResult {
  static Uint8List? _bytes;
  static DateTime? _at;

  static void set(Uint8List bytes) {
    _bytes = bytes;
    _at = DateTime.now();
  }

  /// Returns the latest result once, then clears it.
  static Uint8List? take() {
    final bytes = _bytes;
    final at = _at;
    _bytes = null;
    _at = null;
    if (bytes == null || at == null) return null;
    if (DateTime.now().difference(at).inSeconds > 20) return null;
    return bytes;
  }
}

class TryOnService {
  /// Set to true only when testing on a REAL phone (same Wi-Fi as your PC),
  /// and put your PC's IPv4 address below (run `ipconfig` to find it).
  static const bool useRealPhone = false;
  static const String _pcIp = '192.168.8.154';

  static String get baseUrl {
    if (useRealPhone) return 'http://$_pcIp:8000';
    // Android emulator reaches your PC through 10.0.2.2.
    // Windows desktop (and iOS simulator) use localhost.
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000'
        : 'http://127.0.0.1:8000';
  }

  Future<Uint8List> generate({
    required Uint8List personBytes,
    required Uint8List garmentBytes,
    String? fit,
    String? mode,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/tryon'))
      ..files.add(
        http.MultipartFile.fromBytes(
          'person',
          personBytes,
          filename: 'person.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      )
      ..files.add(
        http.MultipartFile.fromBytes(
          'garment',
          garmentBytes,
          filename: 'garment.jpg',
          contentType: MediaType('image', 'jpeg'),
        ),
      );

    if (fit != null) {
      request.fields['fit'] = fit;
    }
    if (mode != null) {
      request.fields['mode'] = mode;
    }

    final response = await request.send().timeout(const Duration(seconds: 240));
    if (response.statusCode != 200) {
      throw Exception('Try-on failed (${response.statusCode})');
    }
    final bytes = await response.stream.toBytes();
    debugPrint('TRYON SERVICE: received ${bytes.length} bytes');
    LastTryOnResult.set(bytes);
    return bytes;
  }
}
