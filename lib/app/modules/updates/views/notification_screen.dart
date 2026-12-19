/*
 *  Created by Yellow Strawberry LLP
 */

import 'package:intl/intl.dart';

import '../../../core/firebase/notification_payload_handler.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';
import '../../attendance/services/attendance_reminder_inbox.dart';
import '../../attendance/services/attendance_reminder_service.dart';
import '../controllers/update_controller.dart';
import '../widgets/notification_appearance.dart';

class NotificationScreen extends GetView<UpdateController> {
  const NotificationScreen({super.key, this.showAppBar = false});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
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
          child: reminders.isEmpty && controller.notificationList.isEmpty
              ? const EmptyState(
                  scrollable: true,
                  title: 'No notifications',
                  icon: Icons.notifications_none_rounded,
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    16 + MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount:
                      reminders.length + controller.notificationList.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index < reminders.length) {
                      return _ReminderTile(entry: reminders[index]);
                    }
                    final item =
                        controller.notificationList[index - reminders.length];
                    final appearance = NotificationAppearance.forLabel(
                      item.label,
                    );
                    final date = DateTime.tryParse(item.createdAt ?? '');
                    return _NotificationTile(
                      appearance: appearance,
                      message: item.reason ?? '-',
                      date: date == null
                          ? item.createdAt ?? '-'
                          : DateFormat('MMM dd, yyyy').format(date),
                      onTap: () => controller.openNotificationDetail(item),
                      maxMessageLines: 2,
                    );
                  },
                ),
        );
      }),
    );

    return showAppBar
        ? ScrollAwareAppBarScaffold(
            glassHeader: true,
            appBar: const CommonAppBar(title: 'Notifications'),
            body: body,
          )
        : body;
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
    final period = entry.type == AttendanceReminderType.monthEnd
        ? DateFormat('MMMM yyyy').format(entry.date)
        : DateFormat('d MMM yyyy').format(entry.date);
    return _NotificationTile(
      appearance: NotificationAppearance(
        entry.title,
        Icons.event_note_outlined,
        Theme.of(context).colorScheme.primary,
      ),
      message: entry.body,
      date: period,
      unread: !entry.isRead,
      onTap: () => NotificationPayloadHandler.instance.handle(entry.payload),
      trailing: IconButton(
        tooltip: 'Clear ${entry.title.toLowerCase()} reminder',
        icon: GlassIconTile(
          size: 28,
          tint: Theme.of(context).colorScheme.primary,
          child: const Icon(Icons.close_rounded, size: 16),
        ),
        onPressed: _clear,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.appearance,
    required this.message,
    required this.date,
    required this.onTap,
    this.unread = false,
    this.trailing,
    this.maxMessageLines,
  });

  final NotificationAppearance appearance;
  final String message;
  final String date;
  final VoidCallback onTap;
  final bool unread;
  final Widget? trailing;
  final int? maxMessageLines;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassSurface(
      radius: const BorderRadius.all(Radius.circular(18)),
      tint: appearance.color,
      emphasized: unread,
      child: Semantics(
        label: unread ? 'Unread notification' : null,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassIconTile(
                  size: 36,
                  tint: appearance.color,
                  child: Icon(
                    appearance.icon,
                    color: appearance.color,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appearance.title,
                        style: AppTheme.textStyle(
                          context: context,
                          size: 14,
                          weight: unread ? FontWeight.w700 : FontWeight.w600,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        message,
                        maxLines: maxMessageLines,
                        overflow: maxMessageLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: AppTheme.textStyle(
                          context: context,
                          size: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        date,
                        style: AppTheme.textStyle(
                          context: context,
                          size: 11,
                          color: colors.onSurfaceVariant,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
