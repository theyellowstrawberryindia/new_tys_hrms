import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../core/utils/app_storage.dart';

enum AttendanceReminderType { missed, monthEnd, late }

class AttendanceReminderEntry {
  const AttendanceReminderEntry({
    required this.employee,
    required this.type,
    required this.date,
    required this.body,
    required this.availableAt,
    this.attendanceId,
    this.isRead = false,
    this.isCleared = false,
  });

  static const notificationLabel = 'attendance_reminder';

  final int employee;
  final AttendanceReminderType type;
  final DateTime date;
  final String body;
  final DateTime availableAt;
  final int? attendanceId;
  final bool isRead;
  final bool isCleared;

  String get key => keyFor(employee, type, date);
  String get title => switch (type) {
    AttendanceReminderType.missed => 'Missed attendance',
    AttendanceReminderType.monthEnd => 'Month-end attendance',
    AttendanceReminderType.late => 'Late attendance',
  };

  static String keyFor(
    int employee,
    AttendanceReminderType type,
    DateTime date,
  ) {
    final month =
        '$employee:${date.year}-${date.month.toString().padLeft(2, '0')}';
    final day = date.day.toString().padLeft(2, '0');
    return switch (type) {
      AttendanceReminderType.monthEnd => month,
      AttendanceReminderType.missed => '$month-$day',
      AttendanceReminderType.late => 'late:$month-$day',
    };
  }

  Map<String, dynamic> get payload => {
    'label': notificationLabel,
    'employee': employee,
    'year': date.year,
    'month': date.month,
    'reminder_type': type.name,
    if (type != AttendanceReminderType.monthEnd) 'day': date.day,
    if (attendanceId != null) 'attendance_id': attendanceId,
  };

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'date': date.toIso8601String(),
    'body': body,
    'availableAt': availableAt.millisecondsSinceEpoch,
    'attendanceId': attendanceId,
    'isRead': isRead,
    'isCleared': isCleared,
  };

  static AttendanceReminderEntry? fromJson(int employee, Map raw) {
    final type = AttendanceReminderType.values
        .where((type) => type.name == raw['type'])
        .firstOrNull;
    final date = DateTime.tryParse(raw['date']?.toString() ?? '');
    final availableAt = raw['availableAt'];
    if (type == null || date == null || availableAt is! int) return null;
    return AttendanceReminderEntry(
      employee: employee,
      type: type,
      date: date,
      body: raw['body']?.toString() ?? '',
      availableAt: DateTime.fromMillisecondsSinceEpoch(availableAt),
      attendanceId: raw['attendanceId'] is int
          ? raw['attendanceId'] as int
          : null,
      isRead: raw['isRead'] == true,
      isCleared: raw['isCleared'] == true,
    );
  }
}

class AttendanceReminderInbox {
  AttendanceReminderInbox._();

  static final instance = AttendanceReminderInbox._();
  static const _container = 'attendance_reminder_inbox';

  GetStorage? _storage;
  final _revision = 0.obs;

  Future<void> initialize() async {
    await GetStorage.init(_container);
    _storage = GetStorage(_container);
    AppStorage.instance.listenForSignOut(refresh);
  }

  int? get employee => AppStorage.isLoggedIn()
      ? AppStorage.instance.getUserData().data.firstOrNull?.userid
      : null;

  List<AttendanceReminderEntry> get visible {
    _revision.value;
    final owner = employee;
    if (owner == null) return [];
    final now = DateTime.now();
    return _entries(owner).values
        .whereType<Map>()
        .map((raw) => AttendanceReminderEntry.fromJson(owner, raw))
        .nonNulls
        .where((entry) => !entry.isCleared && !entry.availableAt.isAfter(now))
        .toList()
      ..sort((left, right) => right.availableAt.compareTo(left.availableAt));
  }

  void refresh() => _revision.value++;

  bool isHandled(AttendanceReminderEntry entry) {
    final row = _entries(entry.employee)[entry.key];
    return row is Map && (row['isRead'] == true || row['isCleared'] == true);
  }

  Future<void> save(AttendanceReminderEntry entry) async {
    if (employee != entry.employee) return;
    final entries = _entries(entry.employee);
    final old = entries[entry.key];
    if (old is Map) {
      final existing = AttendanceReminderEntry.fromJson(entry.employee, old);
      if (existing != null &&
          (existing.isRead ||
              existing.isCleared ||
              !existing.availableAt.isAfter(DateTime.now()))) {
        return;
      }
    }
    entries[entry.key] = entry.toJson();
    await _write(entry.employee, entries);
  }

  Future<void> removeIfScheduled(int owner, String key) async {
    if (employee != owner) return;
    final entries = _entries(owner);
    final row = entries[key];
    final entry = row is Map
        ? AttendanceReminderEntry.fromJson(owner, row)
        : null;
    if (entry == null || !entry.availableAt.isAfter(DateTime.now())) return;
    entries.remove(key);
    await _write(owner, entries);
  }

  Future<bool> markRead(int owner, String key) => _setState(owner, key);
  Future<bool> clear(int owner, String key) =>
      _setState(owner, key, clear: true);

  Future<bool> _setState(int owner, String key, {bool clear = false}) async {
    if (employee != owner) return false;
    final entries = _entries(owner);
    final row = entries[key];
    if (row is! Map || row['isCleared'] == true) return false;
    if (!clear && row['isRead'] == true) return false;
    entries[key] = {...row, 'isRead': true, 'isCleared': clear};
    await _write(owner, entries);
    return true;
  }

  Map<String, dynamic> _entries(int owner) =>
      Map<String, dynamic>.from(_storage?.read<Map>('employee_$owner') ?? {});

  Future<void> _write(int owner, Map<String, dynamic> entries) async {
    final storage = _storage;
    if (storage == null) return;
    final write = storage.write('employee_$owner', entries);
    refresh();
    await write;
  }
}
