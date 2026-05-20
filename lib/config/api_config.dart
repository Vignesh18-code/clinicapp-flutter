class ApiConfig {
  // ── Change this when deploying ────────────────────
  // For Android Emulator: use 10.0.2.2
  // For iOS Simulator:    use localhost
  // For Real Device:      use your computer's IP
  // For Production:       use api.bodyperfect.ae

  static const String _devBaseUrl = 'http://10.0.2.2:8080';
  // 10.0.2.2 = your computer's localhost from Android Emulator
  // If iOS simulator: change to 'http://localhost:8080'
  // If real phone: change to 'http://YOUR_COMPUTER_IP:8080'

  static const String _prodBaseUrl = 'https://api.bodyperfect.ae';

  // ── Toggle this for production ────────────────────
  static const bool isProduction = false;

  static String get baseUrl => isProduction ? _prodBaseUrl : _devBaseUrl;

  // ── Auth Endpoints ────────────────────────────────
  static String get register    => '$baseUrl/api/auth/register';
  static String get verifyOtp   => '$baseUrl/api/auth/verify-otp';
  static String get resendOtp   => '$baseUrl/api/auth/resend-otp';
  static String get login       => '$baseUrl/api/auth/login';
  static String get refresh     => '$baseUrl/api/auth/refresh';

  // ── Forgot Password Endpoints ──────────────────────
  static String get forgotPassword => '$baseUrl/api/auth/forgot-password';
  static String get resetPassword  => '$baseUrl/api/auth/reset-password';

  // ── Future Endpoints ──────────────────────────────
  // static String get profile     => '$baseUrl/api/profile';
  // static String get appointments => '$baseUrl/api/appointments';
}