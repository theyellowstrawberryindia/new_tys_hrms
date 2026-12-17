import 'package:flutter_test/flutter_test.dart';
import 'package:hrms_ys/app/modules/attendance/services/office_wifi.dart';

void main() {
  test(
    'office Wi-Fi requires both the network name and approved access point',
    () {
      expect(OfficeWifi.matches('"TYS_5G"', '12:10:81:DA:AA:10'), isTrue);
      expect(OfficeWifi.matches('TYS_5G', '12:10:81:da:aa:10'), isTrue);
      expect(OfficeWifi.matches('TYS_5G', '02:00:00:00:00:00'), isFalse);
      expect(OfficeWifi.matches('Guest', '12:10:81:da:aa:10'), isFalse);
      expect(OfficeWifi.matches('TYS_5G', null), isFalse);
    },
  );
}
