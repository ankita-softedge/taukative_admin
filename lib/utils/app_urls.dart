class ApiUrls {
  static String baseUrl = "https://api.taukative.com/v1/";
}

class AuthUrls {
  static String verifyOtp = 'admin/verify-otp';
  static String sendOtp = 'admin/send-otp';
  static String refreshToken = 'users/refresh_token';
}

class UserUrls {
  static String getAllUsers = 'admin/users';
}

class TTPostUrls {
  static String getAllTTPosts = 'admin/posts';
  static String createTTPosts = 'admin/posts/create';
  static String getMyAdminTTPosts = 'admin/posts/my-tt-posts';
  static String getPendingTTPosts = 'admin/posts/requests';
  static String approveTTPosts = 'admin/posts/handle';
  static String areas = 'admin/areas';
  static String uploadImage = 'users/image-upload';
}
