import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/config/network_config.dart';
import 'core/network/connectivity_service.dart';
import 'core/storage/local_storage_service.dart';
import 'core/utils/page_transitions.dart';
import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/article_remote_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/article_repository.dart';
import 'domain/repositories/auth_repository_interface.dart';
import 'domain/repositories/article_repository.dart' as article_interface;
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/bloc/auth/auth_state.dart';
import 'presentation/bloc/article_bloc.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/auth/signup_page.dart';
import 'presentation/pages/auth/verification_page.dart';
import 'presentation/pages/auth/forgot_password_page.dart';
import 'presentation/pages/auth/reset_password_page.dart';
import 'presentation/pages/main_page.dart';
import 'presentation/pages/article_detail_page.dart';
import 'data/models/article.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();
  runApp(MyApp(sharedPreferences: sharedPreferences));
}

class MyApp extends StatefulWidget {
  final SharedPreferences sharedPreferences;

  const MyApp({super.key, required this.sharedPreferences});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final RouteObserver<ModalRoute<void>> _routeObserver =
      RouteObserver<ModalRoute<void>>();

  @override
  Widget build(BuildContext context) {
    final localStorageService = LocalStorageService(
      prefs: widget.sharedPreferences,
    );

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<IConnectivityService>(
          create: (context) => ConnectivityService(),
        ),
        RepositoryProvider<LocalStorageService>(
          create: (context) => localStorageService,
        ),
        RepositoryProvider<IAuthRemoteDataSource>(
          create: (context) =>
              AuthRemoteDataSource(baseUrl: NetworkConfig.baseUrl),
        ),
        RepositoryProvider<IArticleRemoteDataSource>(
          create: (context) =>
              ArticleRemoteDataSource(baseUrl: NetworkConfig.baseUrl),
        ),
        RepositoryProvider<IAuthRepository>(
          create: (context) => AuthRepository(
            remoteDataSource: context.read<IAuthRemoteDataSource>(),
            localStorageService: context.read<LocalStorageService>(),
          ),
        ),
        RepositoryProvider<article_interface.IArticleRepository>(
          create: (context) => ArticleRepository(
            remoteDataSource: context.read<IArticleRemoteDataSource>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) =>
                AuthBloc(authRepository: context.read<IAuthRepository>())
                  ..add(const CheckAuthStatusRequestedEvent()),
          ),
          BlocProvider<ArticleBloc>(
            create: (context) => ArticleBloc(
              articleRepository: context
                  .read<article_interface.IArticleRepository>(),
              connectivityService: context.read<IConnectivityService>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Berita App',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(),
          home: const AuthWrapper(),
          navigatorObservers: [_routeObserver],
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/login':
                return PageTransitions.slideFromRight(const LoginPage());
              case '/signup':
                return PageTransitions.slideFromRight(const SignupPage());
              case '/forgot-password':
                return PageTransitions.slideFromRight(
                  const ForgotPasswordPage(),
                );
              case '/reset-password':
                final args = settings.arguments as Map<String, dynamic>? ?? {};
                final email = args['email'] as String? ?? '';
                return PageTransitions.slideFromRight(
                  ResetPasswordPage(email: email),
                );
              case '/verify-email':
                final args = settings.arguments as Map<String, dynamic>?;
                final email = args?['email'] ?? '';
                final userId = args?['userId'] ?? '';
                return PageTransitions.scaleAndFade(
                  VerificationPage(email: email, userId: userId),
                );
              case '/home':
                return PageTransitions.slideFromRight(const MainPage());
              case '/article-detail':
                final article = settings.arguments as Article;
                return PageTransitions.slideFromRight(
                  ArticleDetailPage(article: article),
                );
              default:
                return null;
            }
          },
        ),
      ),
    );
  }

  static ThemeData _buildTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (state is AuthAuthenticated || state is AuthSuccess) {
          return const MainPage();
        } else if (state is OtpRequired) {
          return VerificationPage(email: state.email, userId: state.userId);
        } else if (state is EmailVerificationRequired) {
          return VerificationPage(email: state.email, userId: 'temp-user-id');
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
