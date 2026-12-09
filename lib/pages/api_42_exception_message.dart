import 'package:swifty_companion/exception/api_42_exception.dart';

/// The message shown to the user for each API error.
///
/// No `_` case on purpose: `Api42Exception` is sealed, so adding a new
/// exception without a message here is a compile error.
extension Api42ExceptionMessage on Api42Exception {
  String get userMessage => switch (this) {
    InvalidLoginException() =>
      'A login can only contain lowercase letters, digits, "-" and "_".',
    UserNotFoundException(:final login) =>
      'No student found with the login "$login".',
    NotFoundException() => 'The requested information could not be found.',
    NetworkException() =>
      'No internet connection. Check your network and try again.',
    ApiTimeoutException() =>
      'The 42 servers are taking too long to respond. Please try again.',
    AuthenticationException() =>
      'Could not connect to the 42 API. Please try again later.',
    RateLimitException() =>
      'Too many requests. Please wait a few seconds and try again.',
    ServerException(:final statusCode) =>
      'The 42 servers returned an error ($statusCode). Please try again later.',
    InvalidResponseException() =>
      'The 42 servers sent an unexpected response. Please try again later.',
  };
}
