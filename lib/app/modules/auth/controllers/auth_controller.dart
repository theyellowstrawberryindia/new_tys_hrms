import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:hrms_ys/app/core/core.dart';
import 'package:hrms_ys/app/modules/dashboard/bindings/dashboard_binding.dart';
import 'package:hrms_ys/app/modules/dashboard/views/dashboard_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/utils/app_storage.dart';
import '../../../core/services/session_access.dart';
import '../../../shared/packages.dart';
import '../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  AuthController({AuthRepository? repository, SessionAccess? sessionAccess})
    : authRepository = repository ?? AuthRepository(),
      _sessionAccess = sessionAccess ?? SessionAccess.instance;

  final AuthRepository authRepository;
  final SessionAccess _sessionAccess;
  bool _signingIn = false;

  final loginKey = GlobalKey<FormState>();

  /// CONTROLLERS
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  /// FOCUS NODES
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  /// PASSWORD VISIBILITY
  bool isPasswordVisible = false;

  /// FOCUS STATES
  bool isEmailFocused = false;
  bool isPasswordFocused = false;

  @override
  void onInit() {
    loadAppVersion();
    super.onInit();

    emailFocus.addListener(() {
      isEmailFocused = emailFocus.hasFocus;
      update();
    });

    passwordFocus.addListener(() {
      isPasswordFocused = passwordFocus.hasFocus;
      update();
    });
  }

  @override
  void onReady() {
    super.onReady();

    ///Get Firebase Token
    FirebaseMessaging.instance.getToken().then((value) {
      AppStorage.instance.setValue(StorageKey.firebaseToken, value);
      AppUtils.printMessage("Firebase Token -- $value");
    });
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    emailFocus.dispose();
    passwordFocus.dispose();

    super.onClose();
  }

  /// APP VERSION
  String appVersion = "";

  Future<void> loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();

    appVersion = "Version ${info.version}(${info.buildNumber})";
    update();
  }

  /// TOGGLE PASSWORD
  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    update();
  }

  /// EMAIL VALIDATION
  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your Username/Work Email";
    }

    if (value.length > 50) {
      return "Maximum 50 characters allowed";
    }

    if (!GetUtils.isEmail(value.trim())) {
      return "Enter valid email address";
    }

    return null;
  }

  /// PASSWORD VALIDATION
  String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter your Password";
    }

    if (value.trim().length < 8) {
      return "Password must contain at least 8 characters";
    }

    return null;
  }

  /// LOGIN
  Future<void> login() async {
    if (_signingIn || !(loginKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _signingIn = true;
    Loader.showLoader();

    String? error;
    try {
      final value = await authRepository.login({
        'email': emailController.text.trim(),
        'password': passwordController.text.trim(),
      });
      final data = value is Map ? value['data'] : null;
      final token = data is Map ? data['token'] : null;
      if (value is! Map ||
          value['status_code'].toString() != '200' ||
          token is! String ||
          token.trim().isEmpty) {
        error = _loginMessage(value);
      } else {
        await _sessionAccess.verify(token);
        if (isClosed) return;
        AppStorage.setUserToken(token);
        AppStorage.setIsLoggedIn(true);
      }
    } on SessionAccessFailure catch (failure) {
      error = failure.message;
    } on DioException catch (failure) {
      error = _loginMessage(failure.response?.data);
    } catch (_) {
      error = 'Couldn’t sign in. Try again.';
    } finally {
      _signingIn = false;
      Loader.hideLoader();
    }

    if (isClosed) return;
    if (error != null) {
      Toast.error(message: error);
    } else {
      Get.offAll(() => const DashboardScreen(), binding: DashboardBinding());
    }
  }

  String _loginMessage(Object? body) {
    final message = body is Map
        ? body['errormsg'] ?? body['message'] ?? body['error']
        : null;
    return message is String && message.trim().isNotEmpty
        ? message
        : 'Couldn’t sign in. Check your details and try again.';
  }
}
