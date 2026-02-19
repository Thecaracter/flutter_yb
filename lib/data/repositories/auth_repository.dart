import '../../domain/repositories/auth_repository_interface.dart';
import '../../domain/entities/user.dart';
import '../datasources/auth_remote_datasource.dart';
import '../../core/storage/local_storage_service.dart';

class AuthRepository implements IAuthRepository {
  final IAuthRemoteDataSource remoteDataSource;
  final LocalStorageService localStorageService;

  AuthRepository({
    required this.remoteDataSource,
    required this.localStorageService,
  });

  @override
  Future<LoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await remoteDataSource.login(
        email: email,
        password: password,
      );

      if (!response.needsOtp &&
          response.token != null &&
          response.user != null) {
        await localStorageService.saveToken(response.token!);
        await localStorageService.saveUser(response.user!);
        await localStorageService.setIsLoggedIn(true);
      }

      return response;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: 'Login failed: $e', code: 'LOGIN_EXCEPTION');
    }
  }

  @override
  Future<AuthResult> signup({
    required String email,
    required String password,
    required String fullName,
    String? confirmPassword,
  }) async {
    try {
      final resultData = await remoteDataSource.register(
        email: email,
        password: password,
        fullName: fullName,
        confirmPassword: confirmPassword,
      );

      // await _saveToken(resultData.token);

      return AuthResult(
        token: resultData.token,
        user: resultData.user,
        isEmailVerified: resultData.isEmailVerified,
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Signup failed: $e',
        code: 'SIGNUP_EXCEPTION',
      );
    }
  }

  @override
  Future<AuthResult> verifyEmail({
    required String userId,
    required String otp,
  }) async {
    try {
      final result = await remoteDataSource.verifyEmail(
        userId: userId,
        otp: otp,
      );
      return result;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Email verification failed: $e',
        code: 'VERIFY_EMAIL_EXCEPTION',
      );
    }
  }

  @override
  Future<void> resendOtp({
    required String userId,
    String type = 'login',
  }) async {
    try {
      await remoteDataSource.resendOtp(userId: userId, type: type);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Resend OTP failed: $e',
        code: 'RESEND_OTP_EXCEPTION',
      );
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await remoteDataSource.forgotPassword(email: email);
    } catch (e) {
      throw AuthException(
        message: 'Forgot password request failed: $e',
        code: 'FORGOT_PASSWORD_EXCEPTION',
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
      await remoteDataSource.resetPassword(
        email: email,
        otp: otp,
        newPassword: newPassword,
      );
    } catch (e) {
      throw AuthException(
        message: 'Password reset failed: $e',
        code: 'RESET_PASSWORD_EXCEPTION',
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await localStorageService.clearAuth();
    } catch (e) {
      throw AuthException(
        message: 'Logout failed: $e',
        code: 'LOGOUT_EXCEPTION',
      );
    }
  }

  @override
  Future<bool> isUserLoggedIn() async {
    return localStorageService.isLoggedIn();
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      return localStorageService.getUser();
    } catch (e) {
      throw AuthException(
        message: 'Failed to get current user: $e',
        code: 'GET_USER_EXCEPTION',
      );
    }
  }

  @override
  Future<String> refreshToken() async {
    try {
      return '';
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(
        message: 'Token refresh failed: $e',
        code: 'REFRESH_TOKEN_EXCEPTION',
      );
    }
  }

  Future<void> saveLoginSession({
    required String token,
    required User user,
  }) async {
    try {
      await localStorageService.saveToken(token);
      await localStorageService.saveUser(user);
      await localStorageService.setIsLoggedIn(true);
    } catch (e) {
      throw AuthException(
        message: 'Failed to save login session: $e',
        code: 'SAVE_SESSION_EXCEPTION',
      );
    }
  }
}
