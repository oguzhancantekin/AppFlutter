class ApiEndpoints {
  static const String baseUrl = 'https://api.scanmeapp.com';

  // Auth endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String verifyEmail = '/auth/verify-email';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/auth/change-password';

  // User endpoints
  static const String getMe = '/user/me';
  static const String updateProfile = '/user/profile';
  static const String uploadProfileImage = '/user/profile/image';
  static const String deleteAccount = '/user/delete';

  // Activity endpoints
  static const String activities = '/activities';
  static const String scans = '/scans';
  static const String userActivities = '/user/activities';
  static const String userScans = '/user/scans';

  // Progress endpoints
  static const String progress = '/progress';
  static const String userProgress = '/user/progress';
  static const String statistics = '/user/statistics';

  // Data endpoints
  static const String data = '/data';
  static const String userData = '/user/data';
  static const String dataExport = '/data/export';

  // Social endpoints
  static const String friends = '/social/friends';
  static const String challenges = '/social/challenges';
  static const String leaderboard = '/social/leaderboard';

  // Notification endpoints
  static const String notifications = '/notifications';
  static const String notificationSettings = '/notifications/settings';

  // Subscription endpoints
  static const String subscriptions = '/subscriptions';
  static const String premiumFeatures = '/subscriptions/premium-features';
}
