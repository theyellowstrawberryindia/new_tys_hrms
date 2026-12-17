import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/core/services/session_access.dart';
import 'package:hrms_ys/app/data/network/api_endpoints.dart';
import 'package:hrms_ys/app/data/models/current_user.dart';

SessionAccess service(Object? body, {int status = 200}) {
  final dio = Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.uri.toString(), APIEndpoints.getUser);
          expect(options.headers['Authorization'], 'Bearer session-token');
          final response = Response<Object?>(
            requestOptions: options,
            statusCode: status,
            data: body,
          );
          if (status >= 400) {
            handler.reject(
              DioException.badResponse(
                statusCode: status,
                requestOptions: options,
                response: response,
              ),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
  addTearDown(dio.close);
  return SessionAccess(dio: dio);
}

void main() {
  test('permits the active employee status returned by get-user', () async {
    for (final status in [0, '0']) {
      final access = service({
        'data': [
          {'userid': 42, 'status': status},
        ],
      });
      expect((await access.verify('session-token')).userid, 42);
    }
  });

  test('account verification does not depend on profile sections', () async {
    final body = <String, dynamic>{
      'data': {'userid': 42, 'status': 0},
      'professionalDetails': {},
      'bankDetails': 'unavailable',
    };
    expect((await service(body).verify('session-token')).userid, 42);
    expect(CurrentUser.fromJson(body).data.single.userid, 42);
  });

  test(
    'retries a transient timeout and still checks the next account status',
    () async {
      var attempts = 0;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              if (++attempts == 1) {
                handler.reject(
                  DioException(
                    requestOptions: options,
                    type: DioExceptionType.receiveTimeout,
                  ),
                );
                return;
              }
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  data: {
                    'data': [
                      {'userid': 42, 'status': 1},
                    ],
                  },
                ),
              );
            },
          ),
        );
      addTearDown(dio.close);
      await expectLater(
        SessionAccess(dio: dio).verify('session-token'),
        throwsA(SessionAccessFailure.inactive),
      );
      expect(attempts, 2);
    },
  );

  test(
    'rejects an inactive employee even when the API returns HTTP 200',
    () async {
      final access = service({
        'data': [
          {'userid': 42, 'status': '1'},
        ],
      });
      await expectLater(
        access.verify('session-token'),
        throwsA(SessionAccessFailure.inactive),
      );
    },
  );

  test('handles revoked and explicitly deactivated sessions', () async {
    await expectLater(
      service({}, status: 401).verify('session-token'),
      throwsA(SessionAccessFailure.expired),
    );
    await expectLater(
      service({
        'message': 'Account deactivated',
      }, status: 403).verify('session-token'),
      throwsA(SessionAccessFailure.inactive),
    );
  });

  test('requires a known status and reports server unavailability', () async {
    await expectLater(
      service({
        'data': [
          {'userid': 42},
        ],
      }).verify('session-token'),
      throwsA(SessionAccessFailure.unavailable),
    );
    await expectLater(
      service({}, status: 503).verify('session-token'),
      throwsA(SessionAccessFailure.unavailable),
    );
  });
}
