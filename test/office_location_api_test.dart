import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/data/network/api_client.dart';
import 'package:hrms_ys/app/data/network/api_endpoints.dart';
import 'package:hrms_ys/app/modules/home/data/models/office_location.dart';
import 'package:hrms_ys/app/modules/home/data/repositories/home_repository.dart';

class _ConnectedApiClient extends ApiClient {
  _ConnectedApiClient(super.dio) : super.withDio();

  @override
  Future<bool> isConnected() async => true;
}

void main() {
  test(
    'attendance can request a selfie after explicit photo validation',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException.badResponse(
                statusCode: 422,
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 422,
                  data: {
                    'errors': {
                      'photo': ['The photo field is required.'],
                    },
                  },
                ),
              ),
            );
          },
        ),
      );
      final repository = HomeRepository(apiClient: ApiClient.withDio(dio));
      await expectLater(
        repository.createAttendance({'email': 'employee@example.com'}, null),
        throwsA(isA<AttendancePhotoRequired>()),
      );
    },
  );

  test('attendance sends a photo only when a selfie is provided', () async {
    final directory = await Directory.systemTemp.createTemp('hrms-attendance-');
    addTearDown(() => directory.delete(recursive: true));
    final selfie = await File('${directory.path}/selfie.jpg').writeAsBytes([1]);
    final dio = Dio();
    addTearDown(dio.close);
    final forms = <FormData>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.method, 'POST');
          expect(options.path, APIEndpoints.userAttendance);
          forms.add(options.data as FormData);
          handler.resolve(
            Response(requestOptions: options, data: {'success': true}),
          );
        },
      ),
    );
    final repository = HomeRepository(apiClient: ApiClient.withDio(dio));
    const fields = {'email': 'employee@example.com'};

    await repository.createAttendance(fields, null);
    await repository.createAttendance(fields, selfie);

    expect(Map.fromEntries(forms.first.fields), fields);
    expect(forms.first.files, isEmpty);
    expect(forms.last.files.single.key, 'photo');
    expect(forms.last.files.single.value.filename, 'selfie.jpg');
  });

  const office = {'id': 1, 'latitude': 19.0667374, 'longitude': 73.0082586};

  test('GET /get-office supplies the office coordinates', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final requests = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          requests.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'success': true,
                'status_code': 200,
                'data': [office],
              },
            ),
          );
        },
      ),
    );

    final location = await HomeRepository(
      apiClient: _ConnectedApiClient(dio),
    ).getOffice();

    expect(requests.single.method, 'GET');
    expect(requests.single.path, APIEndpoints.getOffice);
    expect(requests.single.uri.path, '/api/v1/get-office');
    expect(location.latitude, office['latitude']);
    expect(location.longitude, office['longitude']);
  });

  test('accepts coordinates serialized as numeric strings', () {
    final location = OfficeLocation.fromResponse({
      'success': true,
      'data': [
        {'latitude': '19.0667374', 'longitude': '73.0082586'},
      ],
    });
    expect(location.latitude, 19.0667374);
    expect(location.longitude, 73.0082586);
  });

  test('rejects missing, failed, and invalid office responses', () {
    for (final response in [
      {
        'success': false,
        'data': [office],
      },
      {'success': true, 'data': []},
      {
        'success': true,
        'data': [
          <String, Object?>{'longitude': 73},
        ],
      },
      {
        'success': true,
        'data': [
          {'latitude': 91, 'longitude': 73},
        ],
      },
      {
        'success': true,
        'data': [
          {'latitude': 19, 'longitude': 'NaN'},
        ],
      },
    ]) {
      expect(
        () => OfficeLocation.fromResponse(response),
        throwsFormatException,
      );
    }
  });
}
