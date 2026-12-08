import 'package:dio/dio.dart';

import '../../data/models/current_user.dart';
import '../../data/network/api_endpoints.dart';

enum SessionAccessFailure implements Exception {
  inactive('Your account is inactive. Please contact Admin.'),
  expired('Your session has expired. Please sign in again.'),
  unavailable(
    'Couldn’t verify your account. Check your connection and try again.',
  );

  const SessionAccessFailure(this.message);

  final String message;
}

class SessionAccess {
  SessionAccess({Dio? dio}) : _dio = dio ?? Dio();

  static final instance = SessionAccess();
  final Dio _dio;

  Future<CurrentUser> verify(String token) async {
    if (token.trim().isEmpty) throw SessionAccessFailure.expired;
    try {
      final response = await _dio
          .get<dynamic>(
            APIEndpoints.getUser,
            options: Options(
              headers: {
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
              sendTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          )
          .timeout(const Duration(seconds: 12));
      final body = response.data;
      if (body is! Map<String, dynamic>) throw SessionAccessFailure.unavailable;
      _checkDenial(body['status_code'], body);
      if (body['success'] == false) throw SessionAccessFailure.unavailable;

      final user = CurrentUser.fromJson(body);
      final employee = user.data.firstOrNull;
      if (employee == null || employee.status.trim().isEmpty) {
        throw SessionAccessFailure.unavailable;
      }
      if (employee.isInactive) throw SessionAccessFailure.inactive;
      return user;
    } on SessionAccessFailure {
      rethrow;
    } on DioException catch (error) {
      _checkDenial(error.response?.statusCode, error.response?.data);
      throw SessionAccessFailure.unavailable;
    } catch (_) {
      throw SessionAccessFailure.unavailable;
    }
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
