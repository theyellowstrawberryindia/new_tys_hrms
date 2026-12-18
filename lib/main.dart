import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:hrms_ys/app/shared/packages.dart';
import 'package:hrms_ys/app/modules/splash/views/splash_screen.dart';
import 'app/core/configs/app_configs.dart';
import 'app/modules/auth/views/session_access_gate.dart';
import 'app/core/firebase/firebase_message.dart';
import 'app/core/firebase/firebase_options.dart';
import 'app/core/services/notification_service.dart';
import 'app/modules/attendance/services/attendance_reminder_service.dart';
import 'app/modules/attendance/services/attendance_reminder_inbox.dart';
import 'package:firebase_core/firebase_core.dart' show Firebase;


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(AppConfig.appStorageName);
  await AttendanceReminderInbox.instance.initialize();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Local, no network — safe to await directly.
  await NotificationService.service.init();
  AttendanceReminderService.instance.initialize();

  // Network-dependent — must never block or crash app startup.
  unawaited(_initFirebaseMessaging());

  FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(false);
  FirebaseAnalytics.instance.logAppOpen();

  runApp(const MyApp());
}

Future<void> _initFirebaseMessaging() async {
  try {
    await AppFirebaseMessage.instance
        .permission()
        .timeout(const Duration(seconds: 8));
  } catch (e) {
    debugPrint('FCM permission/token setup failed: $e');
  }

  try {
    await AppFirebaseMessage.instance
        .receiveMessage()
        .timeout(const Duration(seconds: 8));
  } catch (e) {
    debugPrint('FCM receiveMessage/subscribeToTopic failed: $e');
  }
}




class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'HRMS YS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
      builder: (context, child) => SessionAccessGate(child: child!),
    );
  }
}
