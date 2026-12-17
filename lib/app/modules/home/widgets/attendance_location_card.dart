import '../../../shared/packages.dart';

import '../../attendance/services/office_geofence.dart';
import 'home_attendance_card.dart';

class AttendanceLocationCard extends StatelessWidget {
  const AttendanceLocationCard({
    super.key,
    required this.message,
    required this.address,
    required this.status,
    this.officeRadius,
    this.reading,
    this.isChecking = false,
    this.onOpenSettings,
    this.onRefreshLocation,
  });

  final String message;
  final String address;
  final OfficeLocationStatus? status;
  final double? officeRadius;
  final ({double distance, bool recent})? reading;
  final bool isChecking;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onRefreshLocation;

  @override
  Widget build(BuildContext context) {
    final needsSettings = onOpenSettings != null;
    final locationAction = onOpenSettings ?? onRefreshLocation;
    final radius = officeRadius;
    final estimate = reading;
    final primaryIconColor = AppTheme.iconColor(context);
    final (icon, iconColor) = switch (status) {
      _ when needsSettings => (
        Icons.location_disabled_outlined,
        AppColor.kErrorColor,
      ),
      _ when isChecking => (Icons.my_location_rounded, primaryIconColor),
      OfficeLocationStatus.inside => (
        Icons.check_circle_outline_rounded,
        AppColor.kSuccessColor,
      ),
      OfficeLocationStatus.outside => (
        Icons.wrong_location_outlined,
        AppColor.kErrorColor,
      ),
      OfficeLocationStatus.uncertain => (
        Icons.location_searching_rounded,
        primaryIconColor,
      ),
      null => (Icons.location_on_outlined, primaryIconColor),
    };

    return SizedBox(
      width: double.infinity,
      child: HomeAttendanceCard(
        child: Column(
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isChecking && !needsSettings)
                  SizedBox.square(
                    dimension: 16,
                    child: ExcludeSemantics(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: iconColor,
                      ),
                    ),
                  )
                else
                  Icon(icon, color: iconColor, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      isChecking && !needsSettings
                          ? 'Checking location…'
                          : message,
                      textAlign: TextAlign.center,
                      style: AppTheme.textStyle(
                        context: context,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (!needsSettings && !isChecking && radius != null) ...[
              const SizedBox(height: 4),
              Text(
                estimate == null
                    ? 'Office radius: ${radius.round()} m'
                    : "${estimate.recent ? 'Est.' : 'Last'} ${estimate.distance.round()} m"
                          ' · ${radius.round()} m radius',
                textAlign: TextAlign.center,
                style: AppTheme.textStyle(
                  context: context,
                  size: 12,
                  color: AppColor.kGrayTextColor,
                ),
              ),
            ],
            if (!needsSettings &&
                !isChecking &&
                status == OfficeLocationStatus.inside &&
                address.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                address,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTheme.textStyle(
                  context: context,
                  size: 12,
                  color: AppColor.kGrayTextColor,
                ),
              ),
            ],
            if (!isChecking && locationAction != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: locationAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryIconColor,
                  side: const BorderSide(
                    color: AppColor.kPrimaryColor,
                    width: 1.5,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: AppTheme.textStyle(
                    context: context,
                    size: 12,
                    weight: FontWeight.w700,
                    color: primaryIconColor,
                  ),
                ),
                child: Text(
                  needsSettings ? 'Open Location Settings' : 'Retry location',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
