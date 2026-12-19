/*
 *  Created by Yellow Strawberry LLP
 */

import '../../../shared/packages.dart';
import '../../../shared/widgets/common_app_bar.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../../shared/widgets/scroll_aware_app_bar_scaffold.dart';
import '../data/models/update_item_model.dart';
import '../widgets/notification_appearance.dart';

class ApprovalDetailScreen extends StatelessWidget {
  const ApprovalDetailScreen({super.key, required this.item});

  final UpdateItem item;

  bool get _isRequest =>
      item.isLeave || item.isRegularization || item.isReimbursement;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final appearance = NotificationAppearance.forLabel(item.label);
    final title = item.isLeave ? 'Leave Type' : appearance.title;
    final (value, caption) = switch (item.label) {
      'LV' => (
        [item.startDate, item.endDate].nonNulls.join(' – '),
        item.comment,
      ),
      'RM' => ('₹ ${item.totalAmt ?? item.sum ?? '0'}', item.expenseItem),
      'RG' => (item.attDate ?? '', appearance.title),
      _ => (item.createdAt ?? '', null),
    };

    return ScrollAwareAppBarScaffold(
      glassHeader: true,
      appBar: const CommonAppBar(title: 'Details'),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GlassIconTile(
                tint: appearance.color,
                size: 44,
                child: Icon(appearance.icon, color: appearance.color, size: 22),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTheme.textStyle(
                context: context,
                size: 22,
                weight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            if (value.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                value,
                style: AppTheme.textStyle(
                  context: context,
                  size: _isRequest ? 16 : 13,
                  weight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (caption != null && caption.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                caption,
                style: AppTheme.textStyle(
                  context: context,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 22),
            GlassSurface(
              frosted: true,
              subtleShadow: true,
              tint: appearance.color,
              radius: const BorderRadius.all(Radius.circular(18)),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isRequest ? 'Reason' : 'Message',
                    style: AppTheme.textStyle(
                      context: context,
                      weight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.reason ?? '-',
                    style: AppTheme.textStyle(
                      context: context,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (_isRequest) ...[
              const SizedBox(height: 24),
              Text(
                'Activity',
                style: AppTheme.textStyle(
                  context: context,
                  size: 18,
                  weight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _timeline(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _timeline() {
    final resolved = item.isApproved || item.isRejected;
    return Column(
      children: [
        _TimelineStep(
          title: 'Request raised by You',
          date: item.createdAt ?? '',
          icon: Icons.send_rounded,
          active: true,
          showLine: true,
        ),
        _TimelineStep(
          title: 'Waiting for Approval',
          date: resolved ? item.updatedAt ?? '-' : '-',
          icon: Icons.schedule_rounded,
          active: resolved,
          showLine: resolved,
        ),
        if (resolved)
          _TimelineStep(
            title: item.isApproved
                ? 'Approved by Manager'
                : 'Rejected by Manager',
            date: item.updatedAt ?? '',
            icon: item.isApproved ? Icons.check_rounded : Icons.close_rounded,
            active: true,
            showLine: false,
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.title,
    required this.date,
    required this.icon,
    required this.active,
    required this.showLine,
  });

  final String title;
  final String date;
  final IconData icon;
  final bool active;
  final bool showLine;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tint = active ? colors.primary : colors.onSurfaceVariant;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Column(
              children: [
                GlassIconTile(
                  size: 30,
                  tint: tint,
                  child: Icon(icon, size: 15, color: tint),
                ),
                if (showLine)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: tint.withValues(alpha: .35),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 3, bottom: showLine ? 19 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.textStyle(
                      context: context,
                      size: 14,
                      weight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: AppTheme.textStyle(
                        context: context,
                        size: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
