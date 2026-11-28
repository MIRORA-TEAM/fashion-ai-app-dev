import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';

/// Typed exception representing an HTTP error or network unreachable state.
class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final dynamic details;

  const ApiException({
    this.statusCode,
    required this.message,
    this.details,
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isConnectionError => statusCode == null;

  @override
  String toString() => message;
}

/// A thin HTTP client that automatically attaches the Authorization Bearer header,
/// decodes JSON responses, and throws typed [ApiException]s.
class ApiClient {
  ApiClient({
    http.Client? client,
    FlutterSecureStorage? secureStorage,
    this._onUnauthorized,
  })  : _client = client ?? http.Client(),
        _storage = secureStorage ?? const FlutterSecureStorage();

  final http.Client _client;
  final FlutterSecureStorage _storage;
  void Function()? _onUnauthorized;

  static const String _tokenKey = 'mirora_auth_token';

  void setOnUnauthorized(void Function()? callback) {
    _onUnauthorized = callback;
  }

  Future<String?> getToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> setToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<Map<String, String>> _headers({Map<String, String>? extra}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (extra != null) {
      headers.addAll(extra);
    }
    return headers;
  }

  Uri _buildUri(String path, [Map<String, dynamic>? queryParameters]) {
    final base = ApiConfig.baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$base$cleanPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    final stringParams = <String, String>{};
    queryParameters.forEach((key, value) {
      if (value != null) {
        stringParams[key] = value.toString();
      }
    });
    return uri.replace(queryParameters: stringParams);
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return _send(() async {
      final uri = _buildUri(path, queryParameters);
      final headers = await _headers();
      return await _client.get(uri, headers: headers).timeout(const Duration(seconds: 15));
    });
  }

  Future<dynamic> post(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _send(() async {
      final uri = _buildUri(path, queryParameters);
      final headers = await _headers();
      return await _client
          .post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
    });
  }

  Future<dynamic> put(
    String path, {
    dynamic body,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _send(() async {
      final uri = _buildUri(path, queryParameters);
      final headers = await _headers();
      return await _client
          .put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));
    });
  }

  Future<dynamic> delete(String path, {Map<String, dynamic>? queryParameters}) async {
    return _send(() async {
      final uri = _buildUri(path, queryParameters);
      final headers = await _headers();
      return await _client.delete(uri, headers: headers).timeout(const Duration(seconds: 15));
    });
  }

  Future<dynamic> postMultipart(
    String path, {
    Map<String, String>? fields,
    List<http.MultipartFile>? files,
  }) async {
    return _send(() async {
      final uri = _buildUri(path);
      final req = http.MultipartRequest('POST', uri);
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        req.headers['Authorization'] = 'Bearer $token';
      }
      req.headers['Accept'] = 'application/json';
      if (fields != null) {
        req.fields.addAll(fields);
      }
      if (files != null) {
        req.files.addAll(files);
      }
      final streamedResponse =
          await req.send().timeout(const Duration(seconds: 45));
      return await http.Response.fromStream(streamedResponse);
    });
  }

  Future<dynamic> _send(Future<http.Response> Function() requestFn) async {
    try {
      final response = await requestFn();
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        statusCode: null,
        message: 'Cannot connect to server. Please ensure the backend is running.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: null,
        message: 'Network connection failed. Backend might be unreachable.',
      );
    } on TimeoutException {
      throw const ApiException(
        statusCode: null,
        message: 'Connection timed out. Please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(
        statusCode: null,
        message: 'Connection error: ${e.toString()}',
      );
    }
  }

  dynamic _handleResponse(http.Response response) {
    dynamic decoded;
    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String errorMessage = 'Request failed (${response.statusCode})';
    if (decoded is Map && decoded['detail'] != null) {
      final detail = decoded['detail'];
      if (detail is String) {
        errorMessage = detail;
      } else if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) {
          errorMessage = first['msg'].toString();
        } else {
          errorMessage = detail.toString();
        }
      }
    }

    if (response.statusCode == 401) {
      _onUnauthorized?.call();
    }

    throw ApiException(
      statusCode: response.statusCode,
      message: errorMessage,
      details: decoded,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
