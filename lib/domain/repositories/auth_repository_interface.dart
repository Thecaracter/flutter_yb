import '../entities/user.dart';

class AuthResult {
  final String token;
  final User user;
  final bool isEmailVerified;

  AuthResult({
    required this.token,
    required this.user,
    required this.isEmailVerified,
  });
}

class LoginResponse {
  final String? token;
  final User? user;
  final bool needsOtp;
  final String? userId;
  final bool? isFirstLogin;

  LoginResponse({
    this.token,
    this.user,
    required this.needsOtp,
    this.userId,
    this.isFirstLogin,
  });

  factory LoginResponse.success({required String token, required User user}) {
    return LoginResponse(token: token, user: user, needsOtp: false);
  }

  factory LoginResponse.requiresOtp({
    required String userId,
    required bool isFirstLogin,
  }) {
    return LoginResponse(
      needsOtp: true,
      userId: userId,
      isFirstLogin: isFirstLogin,
    );
  }
}

class AuthException implements Exception {
  final String message;
  final String? code;

  AuthException({required this.message, this.code});

  @override
  String toString() => 'AuthException: $message (Code: $code)';
}

abstract class IAuthRepository {
  ///
  Future<LoginResponse> login({
    required String email,
    required String password,
  });

  ///
  Future<AuthResult> signup({
    required String email,
    required String password,
    required String fullName,
    String? confirmPassword,
  });

  ///
  Future<AuthResult> verifyEmail({required String userId, required String otp});

  ///
  Future<void> resendOtp({required String userId, String type = 'login'});

  ///
  Future<void> forgotPassword({required String email});

  ///
  Future<void> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  });

  ///
  Future<void> logout();

  Future<bool> isUserLoggedIn();

  Future<User?> getCurrentUser();

  ///
  Future<String> refreshToken();

  ///
  Future<void> saveLoginSession({required String token, required User user});
}
