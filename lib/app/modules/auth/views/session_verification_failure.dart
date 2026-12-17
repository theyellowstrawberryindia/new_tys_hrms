import '../../../shared/packages.dart';
import '../../../shared/widgets/common_button.dart';

class SessionVerificationFailure extends StatelessWidget {
  const SessionVerificationFailure({
    required this.onRetry,
    required this.onSignOut,
    super.key,
  });

  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onSurface;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Material(
              color: AppTheme.cardColor(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(color: scheme.primary.withValues(alpha: .25)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Image.asset(
                        theme.brightness == Brightness.dark
                            ? AssetPath.logoDarkMode
                            : AssetPath.logo,
                        width: 200,
                        semanticLabel: 'TYS HRMS',
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Can’t load your account',
                      textAlign: TextAlign.center,
                      style: AppTheme.textStyle(
                        size: 20,
                        color: foreground,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Check your internet connection and try again.',
                      textAlign: TextAlign.center,
                      style: AppTheme.textStyle(
                        size: 14,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    CommonButton(text: 'Retry', onTap: onRetry),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: onSignOut,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: foreground,
                        side: BorderSide(color: scheme.primary),
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(
                        'Sign out',
                        style: AppTheme.textStyle(
                          color: foreground,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
