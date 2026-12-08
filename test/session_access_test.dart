import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/core/services/session_access.dart';
import 'package:hrms_ys/app/data/network/api_endpoints.dart';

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
      expect((await access.verify('session-token')).data.single.userid, 42);
    }
  });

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
