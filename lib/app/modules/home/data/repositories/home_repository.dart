/*
 *  Created by Yellow Strawberry LLP on 25/05/26, 5:42 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 25/05/26, 5:42 pm
 *
 */

import 'dart:io';

import 'package:dio/dio.dart';
import '../../../../data/network/api_client.dart';
import '../../../../data/network/api_endpoints.dart';
import '../models/office_location.dart';

class HomeRepository {
  HomeRepository({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient.client;

  final ApiClient _apiClient;

  Future<OfficeLocation> getOffice() async {
    final response = await _apiClient
        .get(APIEndpoints.getOffice)
        .timeout(const Duration(seconds: 10));
    return OfficeLocation.fromResponse(response);
  }

  /// GET USER
  Future<dynamic> getUser() async {
    try {
      final response = await _apiClient.get(APIEndpoints.getUser);
      return response;
    } catch (e) {
      return Future.error(e);
    }
  }

  ///Create Attendance
  Future<dynamic> createAttendance(Map<String, String> body, File? file) async {
    try {
      final response = await _apiClient.multipart(
        APIEndpoints.userAttendance,
        body: body,
        files: {if (file != null) "photo": file.path},
        sensitive: true,
      );
      if (file == null &&
          response is Map &&
          response['success'] == false &&
          _requiresPhoto(response)) {
        throw const AttendancePhotoRequired();
      }
      return response;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      if (file == null &&
          (status == 400 || status == 422) &&
          data is Map &&
          _requiresPhoto(data)) {
        throw const AttendancePhotoRequired();
      }
      final message = data is Map ? data['message'] ?? data['error'] : null;
      throw Exception(
        message is String && message.isNotEmpty
            ? message
            : 'Couldn’t mark attendance. Please try again.',
      );
    }
  }

  bool _requiresPhoto(Map response) {
    final errors = response['errors'];
    if (errors is Map && errors.containsKey('photo')) return true;
    final message = response['message'] ?? response['error'];
    if (message is! String) return false;
    final text = message.toLowerCase();
    return (text.contains('photo') || text.contains('selfie')) &&
        (text.contains('required') || text.contains('missing'));
  }

  /// GET USER
  Future<dynamic> getTodaysAttendance() async {
    try {
      final response = await _apiClient.get(APIEndpoints.getTodaysAttendance);
      return response;
    } catch (e) {
      return Future.error(e);
    }
  }

  ///Post token
  Future<dynamic> postToken(Map<String, String> body) async {
    try {
      final response = await _apiClient.post(APIEndpoints.postToken, body);
      return response;
    } catch (e) {
      return Future.error(e);
    }
  }
}

class AttendancePhotoRequired implements Exception {
  const AttendancePhotoRequired();
}
