import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;

    if (exception.type == DioExceptionType.connectionTimeout) {
      return const ApiException('Connection timed out. Please try again.');
    }

    if (exception.type == DioExceptionType.sendTimeout) {
      return const ApiException('Sending the request took too long.');
    }

    if (exception.type == DioExceptionType.receiveTimeout) {
      return const ApiException('The server took too long to respond.');
    }

    if (exception.type == DioExceptionType.connectionError) {
      return const ApiException('No internet connection.');
    }

    if (exception.type == DioExceptionType.cancel) {
      return const ApiException('Request was cancelled.');
    }

    if (exception.type == DioExceptionType.badCertificate) {
      return const ApiException('Secure connection failed.');
    }

    if (statusCode != null) {
      return ApiException._fromResponse(statusCode, exception.response?.data);
    }

    return const ApiException('Something went wrong. Please try again.');
  }

  factory ApiException._fromResponse(int statusCode, dynamic responseData) {
    String? detail;

    if (responseData is Map) {
      final errors = responseData['errors'];

      if (errors is List && errors.isNotEmpty) {
        final firstError = errors.first;

        if (firstError is Map) {
          detail = firstError['detail']?.toString();
        }
      }
    }

    if (detail != null && detail.isNotEmpty) {
      return ApiException(detail, statusCode: statusCode);
    }

    switch (statusCode) {
      case 400:
        return ApiException('Bad request.', statusCode: statusCode);

      case 401:
        return ApiException(
          'Unauthorized. Please log in again.',
          statusCode: statusCode,
        );

      case 403:
        return ApiException(
          "You don't have permission to do this.",
          statusCode: statusCode,
        );

      case 404:
        return ApiException(
          'Requested data was not found.',
          statusCode: statusCode,
        );

      case 406:
        return ApiException(
          'The server cannot accept this request format.',
          statusCode: statusCode,
        );

      case 429:
        return ApiException(
          'Too many requests. Please try again later.',
          statusCode: statusCode,
        );

      case 500:
      case 502:
      case 503:
        return ApiException(
          'Server error. Please try again later.',
          statusCode: statusCode,
        );

      default:
        return ApiException(
          'Unexpected error ($statusCode).',
          statusCode: statusCode,
        );
    }
  }

  @override
  String toString() => message;
}
