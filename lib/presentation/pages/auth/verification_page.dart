import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/validators/input_validator.dart';
import '../../../core/theme/app_colors.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/numeric_keypad.dart';

class VerificationPage extends StatefulWidget {
  final String email;
  final String userId;

  const VerificationPage({Key? key, required this.email, required this.userId})
    : super(key: key);

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  late List<TextEditingController> _otpControllers;
  late FocusNode _focusNode;
  final int _otpLength = 4;
  Timer? _resendTimer;
  int _resendCountdown = 0;
  bool _canResend = true;

  @override
  void initState() {
    super.initState();
    _otpControllers = List.generate(_otpLength, (_) => TextEditingController());
    _focusNode = FocusNode();
  }

  void _startResendTimer({int? secondsFromServer}) {
    _resendCountdown = secondsFromServer ?? 60;
    _canResend = false;

    _resendTimer?.cancel();

    _resendTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _resendCountdown--;
          if (_resendCountdown <= 0) {
            _canResend = true;
            timer.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    _focusNode.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  String _getOtpCode() {
    return _otpControllers.map((c) => c.text).join();
  }

  void _onKeypadPressed(String digit) {
    final otpCode = _getOtpCode();
    if (otpCode.length < _otpLength) {
      for (int i = 0; i < _otpLength; i++) {
        if (_otpControllers[i].text.isEmpty) {
          _otpControllers[i].text = digit;
          break;
        }
      }
      setState(() {});
    }
  }

  void _onBackspace() {
    for (int i = _otpLength - 1; i >= 0; i--) {
      if (_otpControllers[i].text.isNotEmpty) {
        _otpControllers[i].clear();
        break;
      }
    }
    setState(() {});
  }

  void _handleVerifyEmail() {
    final otp = _getOtpCode();

    if (InputValidator.validateOtp(otp) == null) {
      context.read<AuthBloc>().add(
        VerifyEmailRequestedEvent(userId: widget.userId, otp: otp),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(InputValidator.validateOtp(otp)!),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleResendOtp() {
    if (_canResend) {
      if (widget.userId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Error: User ID is missing. Please try logging in again.',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      for (var controller in _otpControllers) {
        controller.clear();
      }

      _startResendTimer();

      context.read<AuthBloc>().add(
        ResendOtpRequestedEvent(userId: widget.userId),
      );
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.grey800),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
            Navigator.of(context).pushReplacementNamed('/home');
          } else if (state is AuthError) {
            if (state.code == 'RESEND_RATE_LIMIT') {
              final regex = RegExp(r'Wait (\d+)s');
              final match = regex.firstMatch(state.message);
              if (match != null) {
                final secondsFromServer =
                    int.tryParse(match.group(1) ?? '60') ?? 60;
                _startResendTimer(secondsFromServer: secondsFromServer);
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isMobile ? double.infinity : 500,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(isMobile ? 20 : 24),
                            child: BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'OTP Verification',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.black,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Enter the OTP sent to ${widget.email}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                    const SizedBox(height: 32),
                                    if (state is AuthError) ...[
                                      AuthErrorWidget(message: state.message),
                                      const SizedBox(height: 16),
                                    ],
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Enter OTP Code',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: List.generate(
                                            _otpLength,
                                            (index) => SizedBox(
                                              width: isMobile ? 48 : 56,
                                              height: isMobile ? 48 : 56,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color:
                                                        _otpControllers[index]
                                                            .text
                                                            .isNotEmpty
                                                        ? AppColors.primary
                                                        : AppColors.borderColor,
                                                    width: 2,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    _otpControllers[index].text,
                                                    style: TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 24),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: state is AuthLoading
                                            ? null
                                            : _handleVerifyEmail,
                                        child: state is AuthLoading
                                            ? SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              )
                                            : Text('Verify OTP'),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Center(
                                      child: TextButton(
                                        onPressed: _canResend
                                            ? _handleResendOtp
                                            : null,
                                        child: Text(
                                          'Resend code',
                                          style: TextStyle(
                                            color: _canResend
                                                ? AppColors.primary
                                                : AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!_canResend)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Resend code in ',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${_resendCountdown}s',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          child: NumericKeypad(
                            onKeyPressed: _onKeypadPressed,
                            onBackspace: _onBackspace,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
