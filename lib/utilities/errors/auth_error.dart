// All error classes will have a code enum, and a handler class.

// Codes
enum AuthErrorCode {
  SUCCESS,
  WEAK_PASSWORD,
  EMAIL_IN_USE,
  USER_NOT_FOUND,
  WRONG_PASSWORD,
  INVALID_CREDENTIALS,
  UNKNOWN
}

// Handler
class AuthErrorHandler{
  // To simply the formating of error messages
  static String formatError (AuthErrorCode code){
    switch (code) {
      case AuthErrorCode.SUCCESS:
        return 'Success';
      case AuthErrorCode.WEAK_PASSWORD:
        return 'The password is weak.';
      case AuthErrorCode.EMAIL_IN_USE:
        return 'The email already exists.';
      case AuthErrorCode.USER_NOT_FOUND:
        return 'The user does not exist.';
      case AuthErrorCode.WRONG_PASSWORD:
      case AuthErrorCode.INVALID_CREDENTIALS:
        return 'The credentials are invalid. ';
      default:
        return 'Error: Something went wrong. ';
    }
  }
}