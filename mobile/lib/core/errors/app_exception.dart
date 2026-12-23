import 'package:dio/dio.dart';

import '../../l10n/generated/app_localizations.dart';

enum AppErrorKind { timeout, connection, service, canceled, generic }

class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.kind});

  final String message;
  final int? statusCode;
  final AppErrorKind? kind;

  String localizedMessage(AppLocalizations l10n) => switch (kind) {
    AppErrorKind.timeout => l10n.errorRequestTimeout,
    AppErrorKind.connection => l10n.errorConnection,
    AppErrorKind.service => l10n.errorService,
    AppErrorKind.canceled => l10n.errorCanceled,
    AppErrorKind.generic => l10n.errorGeneric,
    null => message,
  };

  static AppException fromDioException(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const AppException(
        'The request timed out. Please try again.',
        kind: AppErrorKind.timeout,
      ),
      DioExceptionType.connectionError => const AppException(
        'Unable to connect. Check your internet connection and try again.',
        kind: AppErrorKind.connection,
      ),
      DioExceptionType.badResponse => AppException(
        'The service returned an error. Please try again later.',
        statusCode: exception.response?.statusCode,
        kind: AppErrorKind.service,
      ),
      DioExceptionType.cancel => const AppException(
        'The request was canceled.',
        kind: AppErrorKind.canceled,
      ),
      _ => const AppException(
        'Something went wrong. Please try again.',
        kind: AppErrorKind.generic,
      ),
    };
  }

  @override
  String toString() => message;
}
