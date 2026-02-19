import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  ApiException({required this.message, this.statusCode, this.originalError});

  @override
  String toString() => 'ApiException: $message (StatusCode: $statusCode)';
}

class ApiClient {
  final http.Client _httpClient;
  final String baseUrl;

  ApiClient({http.Client? httpClient, required this.baseUrl})
    : _httpClient = httpClient ?? http.Client();

  Future<dynamic> get({
    required String endpoint,
    Map<String, String>? headers,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final mergedHeaders = _buildHeaders(headers, token);

      final response = await _httpClient
          .get(url, headers: mergedHeaders)
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw ApiException(message: 'Unexpected error: $e', originalError: e);
    }
  }

  Future<dynamic> post({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final mergedHeaders = _buildHeaders(headers, token);

      final response = await _httpClient
          .post(
            url,
            headers: mergedHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw ApiException(message: 'Unexpected error: $e', originalError: e);
    }
  }

  Future<dynamic> put({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final mergedHeaders = _buildHeaders(headers, token);

      final response = await _httpClient
          .put(
            url,
            headers: mergedHeaders,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw ApiException(message: 'Unexpected error: $e', originalError: e);
    }
  }

  Future<dynamic> delete({
    required String endpoint,
    Map<String, String>? headers,
    String? token,
  }) async {
    try {
      final url = Uri.parse('$baseUrl$endpoint');
      final mergedHeaders = _buildHeaders(headers, token);

      final response = await _httpClient
          .delete(url, headers: mergedHeaders)
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } on http.ClientException catch (e) {
      throw ApiException(
        message: 'Network error: ${e.message}',
        originalError: e,
      );
    } catch (e) {
      throw ApiException(message: 'Unexpected error: $e', originalError: e);
    }
  }

  dynamic _handleResponse(http.Response response) {
    try {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) {
          return <String, dynamic>{};
        }
        try {
          return jsonDecode(response.body) as Map<String, dynamic>;
        } catch (e) {
          return response.body;
        }
      } else {
        String errorMessage = 'Unknown error occurred';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          errorMessage =
              errorData['message'] ?? errorData['error'] ?? errorMessage;
        } catch (e) {
        }

        throw ApiException(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException(
        message: 'Error processing response: $e',
        statusCode: response.statusCode,
      );
    }
  }

  Map<String, String> _buildHeaders(
    Map<String, String>? customHeaders,
    String? token,
  ) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }

    return headers;
  }

  void close() {
    _httpClient.close();
  }
}
