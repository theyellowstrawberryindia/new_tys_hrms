/*
 *  Created by Yellow Strawberry LLP on 29/05/26, 1:07 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 29/05/26, 1:07 pm
 *
 */

class Attendance {
  int? id;

  String? date;

  String? inTime;

  String? outTime;

  String? totalHours;

  int? isLate;

  String? attStatus;

  bool get hasCheckIn => _hasRecordedTime(inTime);

  bool get hasCheckOut => hasCheckIn && _hasRecordedTime(outTime);

  static bool _hasRecordedTime(String? value) {
    final time = value?.trim() ?? '';
    if (time == '00:00' || time == '00:00:00') return false;
    return RegExp(r'^(?:[01]?[0-9]|2[0-3]):[0-5][0-9](?::[0-5][0-9])?$')
        .hasMatch(time);
  }

  Attendance.fromJson(Map<String, dynamic> json) {
    id = json["id"];

    date = json["att_date"]?.toString();

    inTime = json["in_time"];

    outTime = json["out_time"];

    totalHours = json["total_hours"];

    isLate = json["is_late"];

    attStatus = json["att_status"];
  }
}
