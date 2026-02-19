import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginRequestedEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginRequestedEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class SignupRequestedEvent extends AuthEvent {
  final String email;
  final String password;
  final String fullName;
  final String? confirmPassword;

  const SignupRequestedEvent({
    required this.email,
    required this.password,
    required this.fullName,
    this.confirmPassword,
  });

  @override
  List<Object?> get props => [email, password, fullName, confirmPassword];
}

class VerifyEmailRequestedEvent extends AuthEvent {
  final String userId;
  final String otp;

  const VerifyEmailRequestedEvent({required this.userId, required this.otp});

  @override
  List<Object?> get props => [userId, otp];
}

class ResendOtpRequestedEvent extends AuthEvent {
  final String userId;

  const ResendOtpRequestedEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CheckAuthStatusRequestedEvent extends AuthEvent {
  const CheckAuthStatusRequestedEvent();
}

class LogoutRequestedEvent extends AuthEvent {
  const LogoutRequestedEvent();
}

class ForgotPasswordRequestedEvent extends AuthEvent {
  final String email;

  const ForgotPasswordRequestedEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class ResetPasswordRequestedEvent extends AuthEvent {
  final String email;
  final String otp;
  final String newPassword;

  const ResetPasswordRequestedEvent({
    required this.email,
    required this.otp,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [email, otp, newPassword];
}
