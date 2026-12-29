import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:do_x/model/response/my_life_error_res.dart';
import 'package:do_x/repository/client/dio_exception.dart';
import 'package:do_x/services/supabase_service.dart';
import 'package:do_x/utils/logger.dart';
import 'package:flutter/foundation.dart';

const requestTimeOutMessage = "The semaphore timeout period has expired.";
const connectionCloseMessage =
    "Connection closed before full header was received";

enum ApiErrorType {
  networkError, //
  requestTimeout,
  maintenance,
  cancel,
  sessionTimeout,
  businessError,
  badRequest,
  unauthorized,
  other,
}

class ConnectionError {
  ConnectionError({
    this.type,
    this.message,
    this.statusCode,
    this.resultString,
    this.clientType,
  });
  final ApiErrorType? type;
  final String? message;
  final int? statusCode;
  final String? resultString;

  /// Which API answered, when one did: signing in again only helps if it is to
  /// the service that refused.
  final ClientType? clientType;
}

class Result<T> {
  const Result({this.data, this.error});
  final T? data;
  final ConnectionError? error;
  bool get isError => error != null;
  bool get isCancelByUser => error?.type == ApiErrorType.cancel;

  static Future<Result<T>> guardFuture<T>(Future<T> Function() request) {
    return _classify(() => _retryOnExpiredSession(request));
  }

  /// Runs [request] again if the only thing wrong with it was the session.
  ///
  /// Sits in front of the classifying below rather than inside it, so a
  /// failure that survives the retry is reported exactly as it always was.
  static Future<T> _retryOnExpiredSession<T>(
    Future<T> Function() request,
  ) async {
    try {
      return await request();
    } on Object catch (e) {
      if (!isExpiredSessionError(e)) rethrow;
      logger.d('Api retrying after an expired session');
      if (!await recoverExpiredSupabaseSession()) rethrow;
      return await request();
    }
  }

  static Future<Result<T>> _classify<T>(Future<T> Function() request) async {
    try {
      return Result(data: await request());
    } on DioException catch (e) {
      logger.e(
        'guardFuture DioException[${e.response?.statusCode}] => URL: ${e.requestOptions.uri}; res: ${e.response}',
        error: e.error,
      );
      switch (e.type) {
        case DioExceptionType.cancel:
          debugPrint('Request canceled: ${e.message}');
          return Result(error: ConnectionError(type: ApiErrorType.cancel));
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          return Result(
            error: ConnectionError(type: ApiErrorType.requestTimeout),
          );
        case DioExceptionType.badResponse:
          final response = e.response;
          final statusCode = response?.statusCode;
          final error = e.error;
          if (error is FXDioError) {
            switch (error.clientType) {
              case ClientType.myLife:
                switch (statusCode) {
                  case 200:
                    {
                      final errorRes = MyLifeErrorResponse.fromJson(
                        error.response.data,
                      ).result;
                      if (errorRes.errors != null) {
                        return Result(
                          error: ConnectionError(
                            type: ApiErrorType.other,
                            statusCode: errorRes.status,
                            message: errorRes.errors
                                ?.map((e) => e.toString())
                                .join(","),
                          ),
                        );
                      }
                    }
                }
              default:
                break;
            }
          }
          switch (statusCode) {
            case HttpStatus.badRequest: // 400
              return Result(
                error: ConnectionError(
                  type: ApiErrorType.badRequest, //
                  message: response?.statusMessage,
                  statusCode: statusCode,
                ),
              );
            case HttpStatus.movedPermanently: // 301
            case HttpStatus.serviceUnavailable: // 503
              return Result(
                error: ConnectionError(
                  type: ApiErrorType.maintenance, //
                  message: response?.statusMessage,
                  statusCode: statusCode,
                ),
              );
            case HttpStatus.forbidden: // 403
            case HttpStatus.unauthorized: // 401
              return Result(
                error: ConnectionError(
                  type: ApiErrorType.unauthorized, //
                  message: response?.statusMessage,
                  statusCode: statusCode,
                  clientType: error is FXDioError ? error.clientType : null,
                ),
              );
            default:
              return Result(
                error: ConnectionError(
                  type: ApiErrorType.other, //
                  message: response?.statusMessage,
                  statusCode: statusCode,
                ),
              );
          }
        case DioExceptionType.badCertificate:
        case DioExceptionType.connectionError:
          return Result(
            error: ConnectionError(type: ApiErrorType.networkError),
          );
        case DioExceptionType.unknown:
          if (e.error is SocketException) {
            final message = (e.error as SocketException).message;
            if (message.contains(requestTimeOutMessage) ||
                message.contains(connectionCloseMessage)) {
              return Result(
                error: ConnectionError(type: ApiErrorType.requestTimeout),
              );
            }
          }
          if (e.error is HttpException) {
            final message = (e.error as HttpException).message;
            if (message.contains(requestTimeOutMessage) ||
                message.contains(connectionCloseMessage)) {
              return Result(
                error: ConnectionError(type: ApiErrorType.requestTimeout),
              );
            }
          }
          return Result(error: ConnectionError(type: ApiErrorType.other));
      }
    } catch (e) {
      logger.e('Api Unknown error', error: e);
      return Result(error: ConnectionError(type: ApiErrorType.other));
    }
  }
}
