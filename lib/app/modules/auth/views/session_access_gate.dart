import 'dart:async';

import '../../../core/services/session_access.dart';
import '../../../core/utils/app_storage.dart';
import '../../../shared/packages.dart';
import '../../dashboard/controllers/dashboard_controller.dart';
import '../bindings/auth_binding.dart';
import 'auth_screen.dart';

/// Covers every signed-in route while a resumed session is verified.
class SessionAccessGate extends StatefulWidget {
  const SessionAccessGate({required this.child, this.access, super.key});

  final Widget child;
  final SessionAccess? access;

  @override
  State<SessionAccessGate> createState() => _SessionAccessGateState();
}

class _SessionAccessGateState extends State<SessionAccessGate> {
  late final AppLifecycleListener _lifecycle;
  late final Timer _timer;
  bool _checking = false;
  bool _blocked = false;
  bool _unavailable = false;
  String? _checkingToken;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => _verify(block: true));
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(_verify());
      }
    });
  }

  Future<void> _verify({bool block = false}) async {
    if (!AppStorage.isLoggedIn() || !Get.isRegistered<DashboardController>()) {
      return;
    }
    final token = AppStorage.getUserToken();
    if (block && !_blocked) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _blocked = true);
    }
    if (_checking && _checkingToken == token) return;
    setState(() {
      _checking = true;
      _checkingToken = token;
    });
    try {
      await (widget.access ?? SessionAccess.instance).verify(token);
      if (!_isCurrent(token)) return;
      setState(() {
        _blocked = false;
        _unavailable = false;
      });
    } on SessionAccessFailure catch (failure) {
      if (!_isCurrent(token)) return;
      if (failure == SessionAccessFailure.unavailable) {
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() {
          _blocked = true;
          _unavailable = true;
        });
      } else {
        _signOut(message: failure.message);
      }
    } finally {
      if (mounted && _checkingToken == token) {
        setState(() {
          _checking = false;
          _checkingToken = null;
          if (!AppStorage.isLoggedIn()) _blocked = false;
        });
      }
    }
  }

  bool _isCurrent(String token) =>
      mounted && AppStorage.isLoggedIn() && AppStorage.getUserToken() == token;

  void _signOut({String? message}) {
    AppStorage.instance.clearAll();
    Get.offAll(() => AuthScreen(accessMessage: message), binding: AuthBinding());
    setState(() {
      _blocked = false;
      _unavailable = false;
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(
          excluding: _blocked,
          child: ExcludeSemantics(
            excluding: _blocked,
            child: AbsorbPointer(absorbing: _blocked, child: widget.child),
          ),
        ),
        if (_blocked)
          Material(
            child: _unavailable && !_checking
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            SessionAccessFailure.unavailable.message,
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: _verify,
                            child: const Text('Retry'),
                          ),
                          TextButton(
                            onPressed: _signOut,
                            child: const Text('Sign out'),
                          ),
                        ],
                      ),
                    ),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
