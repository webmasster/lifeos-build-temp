import 'package:flutter/material.dart';
import '../design_system/garden_icons.dart';

/// Phase 1.4 — friendly Persian error page.
///
/// Shown instead of Flutter's red/grey error screen when a widget
/// fails to build (wired via ErrorWidget.builder in
/// global_error_handlers.dart), and as the full-screen fallback if
/// startup itself fails. Warm «تو» tone, no technical jargon, and
/// the underlying error is never displayed — it may contain data
/// that does not belong on screen.
///
/// The widget is deliberately self-contained (its own
/// [Directionality] and [Material], no MediaQuery dependency): an
/// error widget can end up in a subtree where the usual ancestors
/// are missing, and the error page itself must never throw.
class FriendlyErrorPage extends StatelessWidget {
  const FriendlyErrorPage({super.key, this.onRetry});

  /// Optional recovery action (in the app: return to the home
  /// page). When null, only the restart guidance is shown — a
  /// failed subtree cannot rebuild itself, so a fake "retry" that
  /// does nothing would be worse than honest guidance.
  final VoidCallback? onRetry;

  static const String title = 'اوه! یه چیزی درست پیش نرفت';
  static const String body =
      'نگران نباش، داده‌هایت سر جاشون هستن. '
      'یه بار برگرد به صفحهٔ اصلی و دوباره تلاش کن.';
  static const String restartHint =
      'اگه باز هم نشد، برنامه رو ببند و دوباره بازش کن.';
  static const String retryLabel = 'برگرد به صفحهٔ اصلی';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: theme.colorScheme.surface,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GardenIcon(
                  GardenIcons.spaOutlined,
                  size: 56,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  restartHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: onRetry,
                    child: const Text(retryLabel),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
