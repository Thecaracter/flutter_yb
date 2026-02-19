import 'package:equatable/equatable.dart';
import '../../../domain/repositories/auth_repository_interface.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  final String message;

  const AuthLoading({this.message = 'Loading...'});

  @override
  List<Object?> get props => [message];
}

class AuthSuccess extends AuthState {
  final AuthResult authResult;
  final String message;

  const AuthSuccess({required this.authResult, this.message = 'Success'});

  @override
  List<Object?> get props => [authResult, message];
}

class AuthError extends AuthState {
  final String message;
  final String? code;

  const AuthError({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

class EmailVerificationRequired extends AuthState {
  final String email;
  final String message;

  const EmailVerificationRequired({
    required this.email,
    this.message = 'Please verify your email',
  });

  @override
  List<Object?> get props => [email, message];
}

class OtpRequired extends AuthState {
  final String userId;
  final String email;
  final bool isFirstLogin;
  final String message;

  const OtpRequired({
    required this.userId,
    required this.email,
    required this.isFirstLogin,
    this.message = 'OTP has been sent to your email',
  });

  @override
  List<Object?> get props => [userId, email, isFirstLogin, message];
}

class AuthAuthenticated extends AuthState {
  final AuthResult authResult;

  const AuthAuthenticated({required this.authResult});

  @override
  List<Object?> get props => [authResult];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class OtpSent extends AuthState {
  final String email;
  final String message;

  const OtpSent({
    required this.email,
    this.message = 'OTP has been sent to your email',
  });

  @override
  List<Object?> get props => [email, message];
}

class PasswordResetSent extends AuthState {
  final String email;
  final String message;

  const PasswordResetSent({
    required this.email,
    this.message = 'Password reset link sent to your email',
  });

  @override
  List<Object?> get props => [email, message];
}

class LogoutSuccess extends AuthState {
  final String message;

  const LogoutSuccess({this.message = 'Logged out successfully'});

  @override
  List<Object?> get props => [message];
}

class RegistrationSuccess extends AuthState {
  final String message;
  final String email;

  const RegistrationSuccess({required this.message, required this.email});

  @override
  List<Object?> get props => [message, email];
}
