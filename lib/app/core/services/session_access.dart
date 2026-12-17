import 'package:dio/dio.dart';

import '../../data/models/current_user.dart';
import '../../data/network/api_endpoints.dart';

enum SessionAccessFailure implements Exception {
  inactive('Your account is inactive. Please contact Admin.'),
  expired('Your session has expired. Please sign in again.'),
  unavailable(
    'Can’t load your account. Check your internet connection and try again.',
  );

  const SessionAccessFailure(this.message);

  final String message;
}

class SessionAccess {
  SessionAccess({Dio? dio}) : _dio = dio ?? Dio();

  static final instance = SessionAccess();
  final Dio _dio;

  Future<Data> verify(String token) async {
    if (token.trim().isEmpty) throw SessionAccessFailure.expired;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _request(token);
        final body = response.data;
        if (body is! Map<String, dynamic>)
          throw SessionAccessFailure.unavailable;
        _checkDenial(body['status_code'], body);
        if (body['success'] == false) throw SessionAccessFailure.unavailable;

        final employeeJson = CurrentUser.employeeRows(body['data']).firstOrNull;
        if (employeeJson == null) throw SessionAccessFailure.unavailable;
        final employee = Data.fromJson(employeeJson);
        if (employee.status.trim().isEmpty) {
          throw SessionAccessFailure.unavailable;
        }
        if (employee.isInactive) throw SessionAccessFailure.inactive;
        return employee;
      } on SessionAccessFailure {
        rethrow;
      } on DioException catch (error) {
        _checkDenial(error.response?.statusCode, error.response?.data);
        if (attempt == 0 && _isTransient(error)) continue;
        throw SessionAccessFailure.unavailable;
      } catch (_) {
        throw SessionAccessFailure.unavailable;
      }
    }
    throw SessionAccessFailure.unavailable;
  }

  Future<Response<dynamic>> _request(String token) {
    final cancel = CancelToken();
    return _dio
        .get<dynamic>(
          APIEndpoints.getUser,
          cancelToken: cancel,
          options: Options(
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            sendTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        )
        .timeout(
          const Duration(seconds: 12),
          onTimeout: () {
            cancel.cancel('Account verification timed out');
            throw DioException(
              requestOptions: RequestOptions(path: APIEndpoints.getUser),
              type: DioExceptionType.receiveTimeout,
            );
          },
        );
  }

  bool _isTransient(DioException error) {
    final status = error.response?.statusCode;
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse =>
        status == 408 || status == 502 || status == 503 || status == 504,
      _ => false,
    };
  }

  void _checkDenial(Object? status, Object? body) {
    final code = int.tryParse(status.toString());
    final message = body is Map
        ? (body['message'] ?? body['errormsg'] ?? body['error'])
              .toString()
              .toLowerCase()
        : '';
    if (message.contains('inactive') || message.contains('deactivated')) {
      throw SessionAccessFailure.inactive;
    }
    if (code == 401 || code == 403) throw SessionAccessFailure.expired;
  }
}
