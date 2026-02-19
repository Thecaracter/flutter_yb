import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/auth_repository_interface.dart';
import '../../../domain/entities/user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final IAuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(const AuthInitial()) {
    on<LoginRequestedEvent>(_onLoginRequested);
    on<SignupRequestedEvent>(_onSignupRequested);
    on<VerifyEmailRequestedEvent>(_onVerifyEmailRequested);
    on<ResendOtpRequestedEvent>(_onResendOtpRequested);
    on<CheckAuthStatusRequestedEvent>(_onCheckAuthStatusRequested);
    on<LogoutRequestedEvent>(_onLogoutRequested);
    on<ForgotPasswordRequestedEvent>(_onForgotPasswordRequested);
    on<ResetPasswordRequestedEvent>(_onResetPasswordRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Logging in...'));

    try {
      final loginResponse = await authRepository.login(
        email: event.email,
        password: event.password,
      );

      if (loginResponse.needsOtp) {
        emit(
          OtpRequired(
            userId: loginResponse.userId ?? '',
            email: event.email,
            isFirstLogin: loginResponse.isFirstLogin ?? false,
            message: 'OTP has been sent to your email',
          ),
        );
      } else {
        if (loginResponse.token != null && loginResponse.user != null) {
          emit(
            AuthSuccess(
              authResult: AuthResult(
                token: loginResponse.token!,
                user: loginResponse.user!,
                isEmailVerified: true,
              ),
              message: 'Login successful',
            ),
          );
        } else {
          emit(
            AuthError(
              message: 'Invalid response from server',
              code: 'INVALID_RESPONSE',
            ),
          );
        }
      }
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onSignupRequested(
    SignupRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Creating account...'));

    try {
      await authRepository.signup(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
        confirmPassword: event.confirmPassword,
      );

      emit(
        RegistrationSuccess(
          message: 'Registration successful! Please log in.',
          email: event.email,
        ),
      );
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onVerifyEmailRequested(
    VerifyEmailRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Verifying OTP...'));

    try {
      final authResult = await authRepository.verifyEmail(
        userId: event.userId,
        otp: event.otp,
      );

      await authRepository.saveLoginSession(
        token: authResult.token,
        user: authResult.user,
      );

      emit(
        AuthSuccess(
          authResult: authResult,
          message: 'Email verified successfully',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onResendOtpRequested(
    ResendOtpRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (event.userId.isEmpty) {
      emit(
        AuthError(
          message: 'User ID is missing. Please try logging in again.',
          code: 'MISSING_USER_ID',
        ),
      );
      return;
    }

    emit(const AuthLoading(message: 'Resending OTP...'));

    try {
      await authRepository.resendOtp(userId: event.userId);

      emit(OtpSent(email: 'Your email', message: 'OTP has been resent'));
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onCheckAuthStatusRequested(
    CheckAuthStatusRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final isLoggedIn = await authRepository.isUserLoggedIn();

      if (isLoggedIn) {
        final currentUser = await authRepository.getCurrentUser();
        if (currentUser != null) {
          emit(
            AuthAuthenticated(
              authResult: AuthResult(
                token: '',
                user: currentUser,
                isEmailVerified: true,
              ),
            ),
          );
        } else {
          emit(const AuthUnauthenticated());
        }
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Logging out...'));

    try {
      await authRepository.logout();

      emit(const LogoutSuccess(message: 'Logged out successfully'));
      emit(const AuthUnauthenticated());
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onForgotPasswordRequested(
    ForgotPasswordRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Processing request...'));

    try {
      await authRepository.forgotPassword(email: event.email);

      emit(
        PasswordResetSent(
          email: event.email,
          message: 'Password reset link sent to your email',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> _onResetPasswordRequested(
    ResetPasswordRequestedEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(message: 'Resetting password...'));

    try {
      await authRepository.resetPassword(
        email: event.email,
        otp: event.otp,
        newPassword: event.newPassword,
      );

      final mockUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: 'user@example.com',
        fullName: 'User',
        createdAt: DateTime.now(),
      );

      emit(
        AuthSuccess(
          authResult: AuthResult(
            token: 'reset_token_${DateTime.now().millisecondsSinceEpoch}',
            user: mockUser,
            isEmailVerified: true,
          ),
          message: 'Password reset successfully',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthError(message: e.message, code: e.code));
    } catch (e) {
      emit(AuthError(message: 'Unexpected error: ${e.toString()}'));
    }
  }
}
