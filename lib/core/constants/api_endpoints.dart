/// API Endpoints for Aspiron Backend Services
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.aspiron.app/v1';

  // Auth & Session
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String profile = '/auth/profile';
  static const String heartbeat = '/sessions/heartbeat';
  static const String verifySession = '/sessions/verify';

  // Batches & Content
  static const String enrolledBatches = '/batches/enrolled';
  static const String batchDetails = '/batches';
  static const String moduleLectures = '/modules';
  static const String lectureProgress = '/lectures/progress';
  static const String lectureSignedHls = '/lectures';

  // Kerala PSC Quizzes
  static const String quizList = '/quizzes';
  static const String quizDetails = '/quizzes';
  static const String quizSubmit = '/quizzes/submit';
}

/// Standardized Error Codes for Aspiron
class ApiErrorCodes {
  ApiErrorCodes._();

  static const String sessionTerminatedConcurrentLogin =
      'SESSION_TERMINATED_CONCURRENT_LOGIN';
  static const String sessionExpired = 'SESSION_EXPIRED';
  static const String unauthorized = 'UNAUTHORIZED';
  static const String accountSuspended = 'ACCOUNT_SUSPENDED';
  static const String invalidCredentials = 'INVALID_CREDENTIALS';
}
