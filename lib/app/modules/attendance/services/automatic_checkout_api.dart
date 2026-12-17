import 'package:dio/dio.dart';

import '../../../data/network/api_client.dart';
import '../../../data/network/api_endpoints.dart';
import 'automatic_checkout.dart';

class AutomaticCheckoutApi {
  AutomaticCheckoutApi({ApiClient? client})
    : _client = client ?? ApiClient.client;

  final ApiClient _client;

  Future<CheckoutSyncResult> submit(AutomaticCheckoutEvent event) async {
    try {
      final eventFields = event.toJson()..remove('employee_id');
      final response = await _client.multipart(
        APIEndpoints.userAttendance,
        body: {
          'action': 'checkout',
          ...eventFields.map((key, value) => MapEntry(key, value.toString())),
        },
        sensitive: true,
      );
      if (response is Map && response['success'] == true) {
        final data = response['data'];
        if (data is Map &&
            data['attendance_id'] == event.session.attendanceId) {
          switch (data['outcome']) {
            case 'recorded':
            case 'already_recorded':
              return CheckoutSyncResult.accepted;
            case 'already_checked_out':
              return CheckoutSyncResult.alreadyCheckedOut;
          }
        }
      }
      throw const FormatException('Unexpected automatic checkout response');
    } on DioException catch (error) {
      if (error.response?.statusCode == 422) return CheckoutSyncResult.rejected;
      rethrow;
    }
  }
}
