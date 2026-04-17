enum AuthErrorType {
  badCredentials,
  userNotVerified,
  networkError,
  unknownError,
}

class AuthResult {
  final bool success;
  final String? token;
  final String? userId;
  final AuthErrorType? errorType;
  final String? errorMessage;

  AuthResult.success({
    required this.token,
    required this.userId,
  })  : success = true,
        errorType = null,
        errorMessage = null;

  AuthResult.failure({
    required this.errorType,
    this.errorMessage,
  })  : success = false,
        token = null,
        userId = null;
}


