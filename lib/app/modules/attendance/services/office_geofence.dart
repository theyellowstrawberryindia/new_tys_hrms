enum OfficeLocationStatus { inside, outside, uncertain }

OfficeLocationStatus assessOfficeLocation({
  required double distance,
  required double horizontalAccuracy,
  required double radius,
}) {
  if (!distance.isFinite ||
      distance < 0 ||
      !horizontalAccuracy.isFinite ||
      horizontalAccuracy <= 0 ||
      horizontalAccuracy > radius) {
    return OfficeLocationStatus.uncertain;
  }

  // Apply the radius to the measured position. Accuracy is a quality
  // estimate and should not reduce the configured office radius.
  if (distance <= radius) {
    return OfficeLocationStatus.inside;
  }
  if (distance - horizontalAccuracy > radius) {
    return OfficeLocationStatus.outside;
  }

  return OfficeLocationStatus.uncertain;
}

/// Requires separate reliable fixes before reporting an outside result.
class OfficeExitConfirmation {
  DateTime? _latest;
  DateTime? _firstOutside;
  bool isConfirmed = false;

  void observe(OfficeLocationStatus status, DateTime timestamp) {
    if (_latest?.isBefore(timestamp) == false) return;
    _latest = timestamp;

    if (status != OfficeLocationStatus.outside) {
      _firstOutside = null;
      isConfirmed = false;
      return;
    }

    final first = _firstOutside;
    if (first == null ||
        timestamp.difference(first) > const Duration(seconds: 15)) {
      _firstOutside = timestamp;
      isConfirmed = false;
    } else if (timestamp.difference(first) >= const Duration(seconds: 1)) {
      isConfirmed = true;
      _firstOutside = timestamp;
    }
  }

  void reset() {
    _latest = null;
    _firstOutside = null;
    isConfirmed = false;
  }
}
