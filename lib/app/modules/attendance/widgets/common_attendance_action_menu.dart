/*
 *  Created by Yellow Strawberry LLP
 */

import '../../../core/utils/app_storage.dart';
import '../../../shared/packages.dart';
import '../../../shared/widgets/glass_menu.dart';
import '../../../shared/widgets/glass_surface.dart';
import '../../leave/services/leave_eligibility.dart';

class CommonAttendanceActionMenu extends StatelessWidget {
  const CommonAttendanceActionMenu({
    super.key,
    required this.onRegularize,
    required this.onApplyLeave,
    this.onMenuOpen,
  });

  final VoidCallback onRegularize;
  final VoidCallback onApplyLeave;
  final VoidCallback? onMenuOpen;

  bool get _canApplyLeave =>
      LeaveEligibility.canApply(AppStorage.instance.getUserData());

  @override
  Widget build(BuildContext context) {
    return GlassMenu(
      width: 220,
      onOpen: onMenuOpen,
      anchorBuilder: (context, open) => IconButton(
        tooltip: 'Show menu',
        onPressed: open,
        icon: const GlassIconTile(
          size: 27,
          child: Icon(Icons.more_horiz_rounded, size: 18),
        ),
      ),
      items: (context) => [
        GlassMenuItem(
          icon: Icons.edit_calendar_outlined,
          label: 'Regularise',
          onPressed: onRegularize,
        ),
        if (_canApplyLeave)
          GlassMenuItem(
            icon: Icons.event_available_outlined,
            label: 'Apply for Leave',
            onPressed: () {
              if (_canApplyLeave) onApplyLeave();
            },
          ),
      ],
    );
  }
}
