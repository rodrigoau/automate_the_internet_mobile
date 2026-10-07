import 'dart:convert';

enum HttpMethod { get, post, put, delete }

extension HttpMethodLabel on HttpMethod {
  String get label => name.toUpperCase();
}

class ApiRequest {
  const ApiRequest(this.method, this.path, {this.body, this.query = const {}});

  final HttpMethod method;
  final String path;
  final Map<String, dynamic>? body;
  final Map<String, String> query;

  String get url {
    if (query.isEmpty) return path;
    final params = query.entries.map((e) => '${e.key}=${e.value}').join('&');
    return '$path?$params';
  }

  @override
  String toString() => '${method.label} $url';
}

class ApiResponse {
  const ApiResponse(this.statusCode, this.body, {this.latency = Duration.zero});

  final int statusCode;
  final Map<String, dynamic> body;
  final Duration latency;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  String get reasonPhrase => switch (statusCode) {
    0 => 'Network Error',
    200 => 'OK',
    201 => 'Created',
    202 => 'Accepted',
    204 => 'No Content',
    400 => 'Bad Request',
    401 => 'Unauthorized',
    402 => 'Payment Required',
    403 => 'Forbidden',
    404 => 'Not Found',
    408 => 'Request Timeout',
    409 => 'Conflict',
    422 => 'Unprocessable Entity',
    423 => 'Locked',
    429 => 'Too Many Requests',
    500 => 'Internal Server Error',
    502 => 'Bad Gateway',
    503 => 'Service Unavailable',
    _ => 'Unknown',
  };

  String get statusLine => '$statusCode $reasonPhrase';

  String get prettyBody => const JsonEncoder.withIndent('  ').convert(body);

  ApiResponse withLatency(Duration value) =>
      ApiResponse(statusCode, body, latency: value);
}

/// Thrown by repositories when the backend answers with a non-2xx status.
class ApiException implements Exception {
  const ApiException(this.response);

  final ApiResponse response;

  int get statusCode => response.statusCode;

  String get message =>
      response.body['error'] as String? ?? response.reasonPhrase;

  @override
  String toString() => 'ApiException(${response.statusLine}): $message';
}

class ApiLogEntry {
  const ApiLogEntry({
    required this.request,
    required this.response,
    required this.timestamp,
  });

  final ApiRequest request;
  final ApiResponse response;
  final DateTime timestamp;
}
