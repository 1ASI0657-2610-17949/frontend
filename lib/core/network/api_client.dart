import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// Returns the current bearer token, or `null` when there is no active
/// session. Kept as a callback so [ApiClient] doesn't depend on the session
/// layer directly (the session provides it at wiring time).
typedef TokenProvider = String? Function();

/// Thin authenticated wrapper over `http.Client` and the single API Gateway.
///
/// Centralizes what every feature repository would otherwise duplicate:
/// - base URL from [ApiConfig.gatewayBaseUrl],
/// - `Authorization: Bearer <token>` + `Content-Type: application/json`,
/// - JSON (de)serialization,
/// - error mapping to [ApiException] / [NetworkException].
///
/// Repositories depend on this class and call [get]/[post]/[patch], keeping
/// them free of transport concerns — mirroring the repository pattern already
/// used in `features/auth/`.
class ApiClient {
  ApiClient({
    required TokenProvider tokenProvider,
    http.Client? client,
    String? baseUrl,
  })  : _tokenProvider = tokenProvider,
        _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.gatewayBaseUrl;

  final TokenProvider _tokenProvider;
  final http.Client _client;
  final String _baseUrl;

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _send('GET', path, query: query);
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) {
    return _send('POST', path, body: body, extraHeaders: headers);
  }

  Future<dynamic> patch(String path, {Object? body}) {
    return _send('PATCH', path, body: body);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('$_baseUrl$path').replace(
      queryParameters: query == null || query.isEmpty ? null : query,
    );

    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    final token = _tokenProvider();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }

    final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) {
        request.body = jsonEncode(body);
      }
      final streamed = await _client.send(request);
      response = await http.Response.fromStream(streamed);
    } on Exception {
      throw const NetworkException();
    }

    return _decode(response);
  }

  /// Returns the decoded JSON body (`Map`, `List`, or `null` for empty
  /// 2xx bodies) or throws [ApiException] on non-2xx.
  dynamic _decode(http.Response response) {
    final status = response.statusCode;
    final hasBody = response.body.isNotEmpty;

    if (status >= 200 && status < 300) {
      return hasBody ? jsonDecode(response.body) : null;
    }

    // Backend validation errors come back as a flat {field: message} map.
    Map<String, String>? fieldErrors;
    String message = 'Error del servidor ($status).';
    if (hasBody) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded['message'] is String) {
            message = decoded['message'] as String;
          } else {
            fieldErrors = decoded.map(
              (key, value) => MapEntry(key, value.toString()),
            );
            if (fieldErrors.isNotEmpty) {
              message = fieldErrors.values.join('\n');
            }
          }
        } else {
          message = response.body;
        }
      } catch (_) {
        message = response.body;
      }
    }

    throw ApiException(
      statusCode: status,
      message: message,
      fieldErrors: fieldErrors,
    );
  }
}
