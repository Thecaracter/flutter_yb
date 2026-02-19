class AppConstants {
  static const String baseUrl = 'https://be-berita.vercel.app';
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;
  static const int requestTimeout = 30;

  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String userIdKey = 'user_id';

  static const int defaultPageSize = 20;
  static const int defaultPage = 1;

  static const String emailRegexPattern =
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  static const String passwordRegexPattern =
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d@$!%*?&]{8,}$';
  static const String phoneRegexPattern = r'^(\+62|0)[0-9]{9,12}$';

  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double mediumBorderRadius = 8.0;
  static const double smallBorderRadius = 4.0;

  static const int shortAnimationDuration = 300;
  static const int mediumAnimationDuration = 500;
  static const int longAnimationDuration = 800;

  static const int debounceDelay = 500;
}

class AuthErrorMessages {
  static const String invalidEmail = 'Format email tidak valid';
  static const String invalidPassword =
      'Password minimal 8 karakter dengan huruf besar, huruf kecil, dan angka';
  static const String passwordMismatch = 'Password tidak sesuai';
  static const String emptyEmail = 'Email tidak boleh kosong';
  static const String emptyPassword = 'Password tidak boleh kosong';
  static const String emptyFullName = 'Nama lengkap tidak boleh kosong';
  static const String emptyConfirmPassword =
      'Konfirmasi password tidak boleh kosong';
  static const String emptyOtp = 'Kode OTP tidak boleh kosong';
  static const String invalidOtp = 'Kode OTP tidak valid';
  static const String userNotFound = 'User tidak ditemukan';
  static const String wrongPassword = 'Password salah';
  static const String userAlreadyExists = 'Email sudah terdaftar';
  static const String networkError =
      'Kesalahan koneksi. Silakan coba lagi nanti';
  static const String serverError = 'Terjadi kesalahan pada server';
  static const String unknownError = 'Terjadi kesalahan yang tidak diketahui';
  static const String sessionExpired = 'Sesi Anda telah berakhir';
  static const String invalidToken = 'Token tidak valid';
  static const String tokenExpired = 'Token telah kadaluarsa';
}

class ArticleMessages {
  static const String noArticlesFound = 'Tidak ada artikel ditemukan';
  static const String failedLoadArticles = 'Gagal memuat artikel';
  static const String failedLoadArticleDetail = 'Gagal memuat detail artikel';
  static const String failedSearchArticles = 'Gagal mencari artikel';
  static const String emptySearchKeyword = 'Masukkan kata kunci pencarian';
}

class UiStrings {
  static const String appName = 'Berita';
  static const String appTitle = 'Berita App';
  static const String loading = 'Loading...';
  static const String error = 'Error';
  static const String retry = 'Coba Lagi';
  static const String cancel = 'Batal';
  static const String ok = 'OK';
  static const String yes = 'Ya';
  static const String no = 'Tidak';
  static const String logout = 'Logout';
  static const String login = 'Login';
  static const String signup = 'Daftar';
}
