/*
 *  Created by Yellow Strawberry LLP on 06/06/26, 2:05 pm
 *  Copyright (c) 2026 . All rights reserved.
 *  Last modified 06/06/26, 2:05 pm
 *
 */

import 'package:intl/intl.dart';

import '../../../core/firebase/notification_payload_handler.dart';
import '../../attendance/services/attendance_reminder_inbox.dart';
import '../../attendance/services/attendance_reminder_service.dart';
import '../controllers/update_controller.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/common_app_bar.dart';

class NotificationScreen extends GetView<UpdateController> {
  final bool showAppBar;

  const NotificationScreen({super.key, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    final valueColor = Theme.of(context).colorScheme.onSurface;

    final body = GetBuilder<UpdateController>(
      builder: (controller) => Obx(() {
        final reminders = AttendanceReminderInbox.instance.visible;
        return RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              controller.refreshUpdates(),
              AttendanceReminderService.instance.refresh(),
            ]);
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),

            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.paddingOf(context).bottom,
            ),

            itemCount: reminders.length + controller.notificationList.length,

            itemBuilder: (context, index) {
              if (index < reminders.length) {
                return _ReminderTile(entry: reminders[index]);
              }
              final item =
                  controller.notificationList[index - reminders.length];

              return InkWell(
                onTap: () {
                  controller.openNotificationDetail(item);
                },

                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),

                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColor.kBorderColor),
                    ),
                  ),

                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Container(
                        width: 22,
                        height: 22,

                        decoration: BoxDecoration(
                          color: _iconColor(item.label),
                          shape: BoxShape.circle,
                        ),

                        child: Icon(
                          _iconData(item.label),
                          color: Colors.white,
                          size: 14,
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              _title(item),

                              style: AppTheme.textStyle(
                                size: 14,
                                weight: FontWeight.w600,
                                color: valueColor,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              item.reason ?? "-",

                              maxLines: 2,

                              overflow: TextOverflow.ellipsis,

                              style: AppTheme.textStyle(
                                size: 10,
                                color: AppColor.kGrayTextColor,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      Text(
                        _formatDate(item.createdAt),

                        style: AppTheme.textStyle(
                          size: 10,
                          color: AppColor.kGrayTextColor,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );

    if (!showAppBar) {
      return body;
    }

    return Scaffold(
      appBar: const CommonAppBar(title: "Notifications"),
      body: body,
    );
  }

  Color _iconColor(String? label) {
    switch (label) {
      case "LV":
        return Colors.green;
      case "RG":
        return Colors.blueAccent;
      case "BD":
        return Colors.deepPurpleAccent;
      case "HD":
        return AppColor.kPrimaryColor;
      default:
        return AppColor.kPrimaryColor;
    }
  }

  IconData _iconData(String? label) {
    switch (label) {
      case "LV":
        return Icons.arrow_outward_rounded;
      case "RG":
        // return Icons.edit_calendar_outlined;
        return Icons.refresh_outlined;
      case "BD":
        return Icons.cake_outlined;
      case "HD":
        return Icons.calendar_month_rounded;
      default:
        return Icons.notifications_none;
    }
  }

  String _title(dynamic item) {
    if (item.label == "LV") {
      return "Leave";
    }

    if (item.label == "RG") {
      return "Regularization ";
    }

    if (item.label == "BD") {
      return "Birthday Reminder";
    }

    if (item.label == "HD") {
      return "Holiday Reminder";
    }

    return "Notification";
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) {
      return "-";
    }

    try {
      final parsed = DateTime.parse(date);

      return DateFormat("MMM dd, yyyy").format(parsed);
    } catch (_) {
      return date;
    }
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.entry});

  final AttendanceReminderEntry entry;

  Future<void> _clear() async {
    try {
      if (await AttendanceReminderInbox.instance.clear(
        entry.employee,
        entry.key,
      )) {
        await AttendanceReminderService.instance.dismissSystemNotification(
          entry.key,
        );
      }
    } catch (_) {
      Toast.error(message: 'Couldn’t clear the reminder. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final period = entry.type == AttendanceReminderType.monthEnd
        ? DateFormat('MMMM yyyy').format(entry.date)
        : DateFormat('d MMM yyyy').format(entry.date);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColor.kBorderColor)),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          Icons.event_note_outlined,
          color: theme.colorScheme.primary,
        ),
        title: Text(
          entry.title,
          style: AppTheme.textStyle(
            size: 14,
            weight: entry.isRead ? FontWeight.w500 : FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          '$period · ${entry.body}',
          style: AppTheme.textStyle(
            size: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: IconButton(
          tooltip: 'Clear ${entry.title.toLowerCase()} reminder',
          icon: const Icon(Icons.close, size: 18),
          onPressed: _clear,
        ),
        onTap: () => NotificationPayloadHandler.instance.handle(entry.payload),
      ),
    );
  }
}
