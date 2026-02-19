import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/validators/input_validator.dart';
import '../../../core/theme/app_colors.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';
import '../../widgets/auth_widgets.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({Key? key}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _fullNameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleSignup() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        SignupRequestedEvent(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          fullName: _fullNameController.text.trim(),
          confirmPassword: _confirmPasswordController.text,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is RegistrationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil('/login', (route) => false);
          } else if (state is AuthError) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Registration Failed'),
                  ],
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.message,
                      style: TextStyle(color: Colors.grey[800], height: 1.6),
                    ),
                    SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _getHintMessage(state.code),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('OK'),
                  ),
                ],
              ),
            );
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello!\nSignup to get Started',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.black,
                                ),
                          ),
                          const SizedBox(height: 32),
                          if (state is AuthError) ...[
                            AuthErrorWidget(message: state.message),
                            const SizedBox(height: 16),
                          ],
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: 'Full Name*',
                                  hint: 'Enter your full name',
                                  controller: _fullNameController,
                                  validator: InputValidator.validateFullName,
                                  prefixIcon: Icon(
                                    Icons.person_outlined,
                                    color: AppColors.grey600,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                CustomTextField(
                                  label: 'Email*',
                                  hint: 'Enter your email',
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: InputValidator.validateEmail,
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: AppColors.grey600,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                CustomTextField(
                                  label: 'Password*',
                                  hint: 'Enter your password',
                                  controller: _passwordController,
                                  isPassword: true,
                                  validator: InputValidator.validatePassword,
                                  prefixIcon: Icon(
                                    Icons.lock_outlined,
                                    color: AppColors.grey600,
                                  ),
                                  onChanged: (value) => setState(() {}),
                                ),
                                const SizedBox(height: 12),
                                PasswordStrengthIndicator(
                                  password: _passwordController.text,
                                ),
                                const SizedBox(height: 20),
                                CustomTextField(
                                  label: 'Confirm Password*',
                                  hint: 'Confirm your password',
                                  controller: _confirmPasswordController,
                                  isPassword: true,
                                  validator: (value) {
                                    return InputValidator.validateConfirmPassword(
                                      value,
                                      _passwordController.text,
                                    );
                                  },
                                  prefixIcon: Icon(
                                    Icons.lock_outlined,
                                    color: AppColors.grey600,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                CustomButton(
                                  label: 'Sign Up',
                                  onPressed: _handleSignup,
                                  isLoading: state is AuthLoading,
                                  isEnabled: state is! AuthLoading,
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.borderColor,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      child: Text(
                                        'or continue with',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.borderColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: isMobile ? 44 : 48,
                                  child: OutlinedButton(
                                    onPressed: () {},
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(
                                        color: AppColors.borderColor,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          FontAwesomeIcons.google,
                                          color: Color(0xFF4285F4),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          'Google',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: isMobile ? 14 : 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'already have an account? ',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(0, 0),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Sign In',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
        ),
      ),
    );
  }

  String _getHintMessage(String? code) {
    switch (code) {
      case 'EMAIL_ERROR':
        return '📧 Periksa kembali email Anda:\n• Format email harus benar (contoh: user@gmail.com)\n• Email mungkin sudah terdaftar di sistem';
      case 'PASSWORD_ERROR':
        return '🔐 Periksa kembali password Anda:\n• Minimal 8 karakter\n• Harus mengandung huruf besar, kecil, dan angka';
      case 'NAME_ERROR':
        return '👤 Periksa kembali nama Anda:\n• Nama minimal 3 karakter\n• Jangan gunakan karakter khusus';
      case 'VALIDATION_ERROR':
        return '⚠️ Ada kesalahan pada input Anda.\nPerbaiki kesalahan di atas dan coba lagi.';
      case 'NETWORK_ERROR':
        return '🌐 Tidak bisa terhubung ke server.\nPastikan:\n• Internet Anda aktif\n• Server backend berjalan\n• URL server benar';
      default:
        return '❓ Terjadi kesalahan saat mendaftar.\nSilakan coba lagi nanti.';
    }
  }
}
