class APIEndpoin{
  // static const String baseUrl = "https://mcq-analysis.vercel.app/api/v1/";
  static const String baseUrl = "https://api.mcqanalysis.com/api/v1/";

  // Authentication Endpoints //
  static const String login = "${baseUrl}user/login";
  static const String refreshToken = "user/refresh-token";
  static const String register = "${baseUrl}user";

  // Search //
  static const String globalSearch = "search";

  // User //
  static const String changePassword = "user/change-password";
  static const String forgetPasswordUser = "forget-password/user";
  static const String otpVerify = "otp/validate/verify";
  static const String otpRateLimitConfig = "otp/validate/rate-limit-config";
  static const String resetPassword = "user/reset-password";
  static const String saveFcmToken = "user/save-token";
}