import '../../../shared/packages.dart';
import '../../attendance/services/background_office_exit.dart';

class AttendanceHelp extends StatefulWidget {
  const AttendanceHelp({
    required this.automaticCheckoutAvailable,
    this.checkedInEmployeeId,
    super.key,
  });

  final int? checkedInEmployeeId;
  final bool automaticCheckoutAvailable;

  @override
  State<AttendanceHelp> createState() => _AttendanceHelpState();
}

class _AttendanceHelpState extends State<AttendanceHelp> {
  static final _storage = GetStorage('attendance_help');
  Future<bool>? _showTip;

  @override
  void initState() {
    super.initState();
    _loadTip();
  }

  @override
  void didUpdateWidget(covariant AttendanceHelp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.checkedInEmployeeId != widget.checkedInEmployeeId) _loadTip();
  }

  String _tipKey(int employeeId) => 'attendance_help_seen_$employeeId';

  void _loadTip() {
    final employeeId = widget.checkedInEmployeeId;
    _showTip = employeeId == null ? null : _hasUnseenTip(employeeId);
  }

  Future<bool> _hasUnseenTip(int employeeId) async {
    await _storage.initStorage;
    return _storage.read<bool>(_tipKey(employeeId)) != true;
  }

  void _dismissTip() {
    final employeeId = widget.checkedInEmployeeId;
    if (employeeId == null) return;
    setState(() => _showTip = null);
    _storage.write(_tipKey(employeeId), true);
  }

  void _openHelp() {
    _dismissTip();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How attendance works',
                style: AppTheme.textStyle(size: 20, weight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              const _HelpItem(
                icon: Icons.login,
                title: 'Check-in',
                description: 'For office attendance, confirm your location on Home and tap Check-in to record your arrival.',
              ),
              const _HelpItem(
                icon: Icons.schedule_outlined,
                title: 'Work Hours',
                description: 'Your nine-hour period starts at your recorded check-in. Lunch from 1:00 PM to 1:30 PM is included.',
              ),
              const _HelpItem(
                icon: Icons.logout,
                title: 'Early Departure',
                description: 'If you leave before completing nine hours, tap Check-out before leaving the office.',
              ),
              _HelpItem(
                icon: Icons.location_on_outlined,
                title: 'Automatic Checkout',
                description: widget.automaticCheckoutAvailable
                    ? 'After nine hours, leaving the office starts a five-minute grace period. Returning within that period cancels checkout.'
                    : 'Automatic checkout is currently unavailable. Tap Check-out before leaving the office.',
              ),
              if (widget.automaticCheckoutAvailable) ...[
                const _HelpItem(
                  icon: Icons.sync,
                  title: 'Offline Sync',
                  description: 'An offline checkout stays pending until it reaches the server. The original checkout time is retained.',
                ),
                FutureBuilder<bool>(
                  future: BackgroundOfficeExit.hasAccess(),
                  builder: (context, snapshot) {
                    if (snapshot.data != false) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Allow background location to detect office exits while your phone is locked.',
                        ),
                        TextButton(
                          onPressed: BackgroundOfficeExit.requestAccess,
                          child: const Text('Allow background location'),
                        ),
                      ],
                    );
                  },
                ),
              ],
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _showTip,
      builder: (context, snapshot) {
        final showTip = _showTip != null && snapshot.data == true;
        return Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            tooltip: 'Attendance help',
            onPressed: _openHelp,
            color: AppColor.kPrimaryColor,
            style: showTip
                ? IconButton.styleFrom(
                    backgroundColor: AppColor.kPrimaryColor.withValues(
                      alpha: .12,
                    ),
                  )
                : null,
            icon: const Icon(Icons.help_outline),
          ),
        );
      },
    );
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColor.kPrimaryColor),
      title: Text(title, style: AppTheme.textStyle(weight: FontWeight.w600)),
      subtitle: Text(description, style: AppTheme.textStyle(size: 14)),
    );
  }
}
