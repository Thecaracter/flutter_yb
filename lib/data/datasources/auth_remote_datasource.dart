import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/network_config.dart';
import '../../domain/repositories/auth_repository_interface.dart';
import '../../domain/entities/user.dart';

abstract class IAuthRemoteDataSource {
  Future<LoginResponse> login({
    required String email,
    required String password,
  });

  Future<AuthResult> register({
    required String email,
    required String password,
    required String fullName,
    String? confirmPassword,
  });

  Future<void> logout({required String token});

  Future<AuthResult> verifyEmail({required String userId, required String otp});

  Future<void> resendOtp({required String userId, String type = 'login'});

  Future<void> forgotPassword({required String email});

  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  Future<User> getCurrentUser({required String token});

  Future<String> refreshToken({required String token});
}

class AuthRemoteDataSource implements IAuthRemoteDataSource {
  final String baseUrl;
  late final http.Client _httpClient;

  AuthRemoteDataSource({String? baseUrl, http.Client? httpClient})
    : baseUrl = baseUrl ?? NetworkConfig.baseUrl {
    _httpClient = httpClient ?? http.Client();
  }

  @override
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.login}');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final response = await _httpClient
          .post(
            url,
            headers: headers,
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (data['needsOtp'] == true) {
          return LoginResponse.requiresOtp(
            userId: data['userId'] as String? ?? '',
            isFirstLogin: data['isFirstLogin'] as bool? ?? false,
          );
        } else {
          return LoginResponse.success(
            token: data['accessToken'] as String? ?? '',
            user: User.fromJson(data['user'] as Map<String, dynamic>),
          );
        }
      } else {
        String errorMessage = 'Login failed';
        String errorCode = 'LOGIN_ERROR';

        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;

          if (errorData['message'] != null) {
            errorMessage = errorData['message'] as String;

            final msg = errorMessage.toLowerCase();
            if (msg.contains('email') || msg.contains('not found')) {
              errorCode = 'USER_NOT_FOUND';
            } else if (msg.contains('password') || msg.contains('salah')) {
              errorCode = 'PASSWORD_ERROR';
            }
          }
        } catch (e) {}

        throw AuthException(message: errorMessage, code: errorCode);
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message:
            '❌ Network error: ${e.message}\n\nPastikan server berjalan dan URL benar.',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: 'Login error: $e', code: 'LOGIN_ERROR');
    }
  }

  @override
  Future<AuthResult> register({
    required String email,
    required String password,
    required String fullName,
    String? confirmPassword,
  }) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.register}');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final requestBody = {
        'full_name': fullName,
        'email': email,
        'password': password,
        if (confirmPassword != null) 'confirm_password': confirmPassword,
      };

      final response = await _httpClient
          .post(url, headers: headers, body: jsonEncode(requestBody))
          .timeout(const Duration(seconds: 30));

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResult(
          token:
              data['token'] as String? ?? data['accessToken'] as String? ?? '',
          user: User.fromJson(data['user'] as Map<String, dynamic>),
          isEmailVerified: data['isEmailVerified'] as bool? ?? false,
        );
      } else {
        String errorMessage = 'Registration failed';
        String errorCode = 'REGISTER_ERROR';

        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;

          if (errorData['errors'] != null && errorData['errors'] is Map) {
            final errors = errorData['errors'] as Map<String, dynamic>;
            final errorList = <String>[];

            if (errors['full_name'] != null) {
              errorList.add('Nama: ${errors['full_name']}');
            }
            if (errors['fullName'] != null) {
              errorList.add('Nama: ${errors['fullName']}');
            }
            if (errors['email'] != null) {
              errorList.add('Email: ${errors['email']}');
            }
            if (errors['password'] != null) {
              errorList.add('Password: ${errors['password']}');
            }

            if (errorList.isNotEmpty) {
              errorMessage = errorList.join('\n');
              errorCode = 'VALIDATION_ERROR';
            }
          } else if (errorData['message'] != null) {
            errorMessage = errorData['message'] as String;

            final msg = errorMessage.toLowerCase();
            if (msg.contains('email')) {
              errorCode = 'EMAIL_ERROR';
            } else if (msg.contains('password')) {
              errorCode = 'PASSWORD_ERROR';
            } else if (msg.contains('name')) {
              errorCode = 'NAME_ERROR';
            }
          }
        } catch (e) {}

        throw AuthException(message: errorMessage, code: errorCode);
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message:
            '❌ Network error: ${e.message}\n\nPastikan server berjalan dan URL benar.',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        message: 'Registration failed: $e',
        code: 'REGISTER_ERROR',
      );
    }
  }

  @override
  Future<void> logout({required String token}) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.logout}');
      final headers = <String, String>{'Authorization': 'Bearer $token'};

      final response = await _httpClient
          .post(url, headers: headers)
          .timeout(const Duration(seconds: 30));

      if (response.body.isNotEmpty) {
        if (response.body.length > 500) {
        } else {}
      }

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw AuthException(message: 'Logout failed', code: 'LOGOUT_ERROR');
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(message: 'Logout error: $e', code: 'LOGOUT_ERROR');
    }
  }

  @override
  Future<AuthResult> verifyEmail({
    required String userId,
    required String otp,
  }) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.verifyOtp}');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final response = await _httpClient
          .post(
            url,
            headers: headers,
            body: jsonEncode({'userId': userId, 'otp': otp, 'type': 'login'}),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResult(
          token:
              data['accessToken'] as String? ?? data['token'] as String? ?? '',
          user: User.fromJson(data['user'] as Map<String, dynamic>),
          isEmailVerified: true,
        );
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw AuthException(
          message: errorData['message'] as String? ?? 'OTP tidak valid',
          code: 'INVALID_OTP',
        );
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        message: 'Verify OTP error: $e',
        code: 'VERIFY_ERROR',
      );
    }
  }

  @override
  Future<void> resendOtp({
    required String userId,
    String type = 'login',
  }) async {
    if (userId.isEmpty) {
      throw AuthException(
        message: 'userId is required.',
        code: 'INVALID_USER_ID',
      );
    }

    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.resendOtp}');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final requestBody = {'userId': userId, 'type': type};

      final response = await _httpClient
          .post(url, headers: headers, body: jsonEncode(requestBody))
          .timeout(const Duration(seconds: 30));

      if (response.body.length > 500) {
      } else {}

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        final errorMessage =
            errorData['message'] as String? ?? 'Failed to resend OTP';
        final remainingSeconds = errorData['remainingSeconds'] as int? ?? 0;

        if (response.statusCode == 429 && remainingSeconds > 0) {
          throw AuthException(
            message: '$errorMessage (Wait ${remainingSeconds}s)',
            code: 'RESEND_RATE_LIMIT',
          );
        }

        throw AuthException(message: errorMessage, code: 'RESEND_OTP_ERROR');
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        message: 'Resend OTP error: $e',
        code: 'RESEND_OTP_ERROR',
      );
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.forgotPassword}');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      final body = {'email': email};

      print('=== FORGOT PASSWORD REQUEST ===');
      print('URL: $url');
      print('Headers: $headers');
      print('Body: $body');
      print('================================');

      final response = await _httpClient
          .post(url, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw AuthException(
          message:
              errorData['message'] as String? ??
              'Failed to process forgot password',
          code: 'FORGOT_PASSWORD_ERROR',
        );
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        message: 'Forgot password error: $e',
        code: 'FORGOT_PASSWORD_ERROR',
      );
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final url = Uri.parse('$baseUrl${ApiEndpoints.resetPassword}');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
      final body = {
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      };

      print('=== RESET PASSWORD REQUEST ===');
      print('URL: $url');
      print('Headers: $headers');
      print('Body: $body');
      print('================================');

      final response = await _httpClient
          .post(url, headers: headers, body: jsonEncode(body))
          .timeout(const Duration(seconds: 30));

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw AuthException(
          message:
              errorData['message'] as String? ?? 'Failed to reset password',
          code: 'RESET_PASSWORD_ERROR',
        );
      }
    } on http.ClientException catch (e) {
      throw AuthException(
        message: 'Network error: ${e.message}',
        code: 'NETWORK_ERROR',
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException(
        message: 'Reset password error: $e',
        code: 'RESET_PASSWORD_ERROR',
      );
    }
  }

  @override
  Future<User> getCurrentUser({required String token}) async {
    final url = '$baseUrl${ApiEndpoints.getCurrentUser}';
    final response = await _httpClient.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final user = data['user'] as Map<String, dynamic>? ?? data;
      return User.fromJson(user);
    } else {
      throw AuthException(
        message: 'Failed to get user',
        code: 'USER_NOT_FOUND',
      );
    }
  }

  @override
  Future<String> refreshToken({required String token}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'refreshed_token_${DateTime.now().millisecondsSinceEpoch}';
  }
}
