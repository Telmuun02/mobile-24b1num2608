import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

const dummyJsonBaseUrl = 'https://dummyjson.com';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({
    http.Client? client,
    this.baseUrl = dummyJsonBaseUrl,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Uri uri(String path, [Map<String, Object?> query = const {}]) {
    final params = {
      for (final e in query.entries)
        if (e.value != null) e.key: '${e.value}',
    };
    return Uri.parse('$baseUrl$path').replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<dynamic> get(String path, {Map<String, Object?> query = const {}, String? token}) {
    return _send(() => _client.get(uri(path, query), headers: _headers(token)));
  }

  Future<dynamic> post(String path, {required Map<String, Object?> body, String? token}) {
    return _send(() => _client.post(
          uri(path),
          headers: {..._headers(token), 'Content-Type': 'application/json'},
          body: jsonEncode(body),
        ));
  }

  Map<String, String> _headers(String? token) => {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException('Сервер хариу өгсөнгүй. Дахин оролдоно уу.');
    } on http.ClientException {
      throw const ApiException('Интернэт холболтоо шалгана уу.');
    }

    final code = response.statusCode;
    final dynamic body;
    try {
      body = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      throw ApiException('Алдаа гарлаа ($code)', statusCode: code);
    }

    if (code >= 200 && code < 300) return body;

    final message = switch (body) {
      {'message': final String text} => text,
      _ => 'Алдаа гарлаа ($code)',
    };
    throw ApiException(message, statusCode: code);
  }
}
