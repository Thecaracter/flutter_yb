class NetworkConfig {
  static const String baseUrl = 'https://be-berita.vercel.app/api';

  static const int requestTimeout = 30;

  static const int connectionTimeout = 30;

  static const int receiveTimeout = 30;
}

class ApiEndpoints {
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  static const String verifyEmail = '/auth/verify-email';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resendOtp = '/auth/resend-otp';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String getCurrentUser = '/auth/me';

  static const String articles = '/news';
  static const String articlesSearch = '/news/search';
  static const String articlesCategories = '/news/categories';
  static const String articlesByCategory = '/news/category/:category';

  static const String likeArticle = '/articles/:id/like';

  static const String comments = '/comments';
}
