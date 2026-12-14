/// Errors thrown by a [SentenceRepository]. Carries no user-facing text; the UI
/// maps each case to a localized message.
sealed class SentenceRepositoryException implements Exception {
  const SentenceRepositoryException();
}

/// No connection, DNS failure, TLS error, etc.
class NetworkException extends SentenceRepositoryException {
  const NetworkException();
}

/// The request took longer than the configured timeout.
class RequestTimeoutException extends SentenceRepositoryException {
  const RequestTimeoutException();
}

/// HTTP 429.
class RateLimitException extends SentenceRepositoryException {
  final Duration? retryAfter;

  const RateLimitException({this.retryAfter});
}

/// HTTP 404: the sentence does not exist or has been deleted.
class SentenceNotFoundException extends SentenceRepositoryException {
  const SentenceNotFoundException();
}

/// HTTP 4xx other than 404 and 429, usually a bug in the filter or parameters.
class BadRequestException extends SentenceRepositoryException {
  final int statusCode;

  const BadRequestException(this.statusCode);
}

/// HTTP 5xx.
class ServerException extends SentenceRepositoryException {
  final int statusCode;

  const ServerException(this.statusCode);
}

/// Status was 200 but the body did not have the expected shape.
class InvalidResponseException extends SentenceRepositoryException {
  final Object? cause;

  const InvalidResponseException([this.cause]);
}
