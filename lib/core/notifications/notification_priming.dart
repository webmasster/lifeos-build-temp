import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design_system/garden_components.dart';
import '../theme/garden_tokens.dart';
import 'notification_policy.dart';

/// Notification priming (competitor round, workstream 5;
/// DESIGN-RESEARCH pattern 10): the pre-permission screen shown
/// BEFORE any system permission dialog.
///
/// Trigger (documented, see [shouldOfferPriming]): offered once,
/// automatically, on the onboarding focus step — a moment of
/// value right before the first seed is planted — and afterwards
/// only when the user walks into the reminder-reliability page
/// themselves. «فعلاً نه» is final for automatic prompts; the app
/// never re-nags and never fires the system dialog unprompted
/// (the scheduling layer no longer auto-requests permission).
///
/// The preview cards render [GardenNotificationCopy] builders —
/// the exact strings real notifications carry — with the user's
/// garden name when set, and the cap + quiet-hours promise stated
/// in plain Persian. «فعال کن» is the only path to the system
/// prompt ([onEnable]); «فعلاً نه» ([onDecline]) exits respectfully
/// with no guilt copy and no second ask.
class NotificationPrimingStore {
  const NotificationPrimingStore();

  static const String seenKey = 'notification_priming_seen';

  Future<bool> seen() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      return prefs.getBool(seenKey) ?? false;
    } catch (_) {
      // Unreadable prefs: treat as seen — never nag on a guess.
      return true;
    }
  }

  Future<void> markSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      await prefs.setBool(seenKey, true).timeout(const Duration(seconds: 2));
    } catch (_) {
      // Best-effort; the in-flow state still prevents a re-ask
      // this session.
    }
  }
}

class NotificationPrimingCard extends StatelessWidget {
  const NotificationPrimingCard({
    super.key,
    required this.onEnable,
    required this.onDecline,
    this.gardenName,
    this.quietHours = QuietHours.fallback,
    this.maxPerDay = 2,
    this.busy = false,
    this.onDark = false,
  });

  /// «فعال کن» — the caller fires the system permission prompt.
  final VoidCallback onEnable;

  /// «فعلاً نه» — respectful exit; never re-asked automatically.
  final VoidCallback onDecline;

  final String? gardenName;
  final QuietHours quietHours;
  final int maxPerDay;
  final bool busy;

  /// True on the onboarding gradient backdrop, where quiet text
  /// must stay forest/sage for AA (see onboarding `_quiet`).
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final quiet = onDark
        ? (tokens.isDark ? tokens.sage200 : tokens.forest800)
        : tokens.mutedText;
    final previews = <({String title, String body, GardenIconData icon})>[
      (
        title: GardenNotificationCopy.morningPlan(gardenName: gardenName).title,
        body: GardenNotificationCopy.morningPlan(gardenName: gardenName).body,
        icon: GardenIcons.wbSunnyOutlined,
      ),
      (
        title: GardenNotificationCopy.watering(
          habitTitle: 'مطالعه',
          gardenName: gardenName,
        ).title,
        body: GardenNotificationCopy.watering(
          habitTitle: 'مطالعه',
          gardenName: gardenName,
        ).body,
        icon: GardenIcons.waterDropOutlined,
      ),
      (
        title: GardenNotificationCopy.taskReminder(
          taskTitle: 'تماس با یک دوست',
          gardenName: gardenName,
        ).title,
        body: GardenNotificationCopy.taskReminder(
          taskTitle: 'تماس با یک دوست',
          gardenName: gardenName,
        ).body,
        icon: GardenIcons.ecoOutlined,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'یادآوری‌ها دقیقاً این‌شکلی‌ان',
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.6,
            color: onDark ? quiet : tokens.onSurface,
          ),
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          'قبل از اینکه گوشی ازت اجازه بخواد، ببین چی قراره بیاد: '
          'روزی حداکثر ${_faInt(maxPerDay)} یادآوری، و توی ساعت '
          'خوابت (${quietHours.labelFa}) هیچ صدایی از باغ نمیاد؛ '
          'یادآوری اون ساعت‌ها میفته برای وقتی بیدار شدی. '
          'زنگ تمرکزی که خودت شروعش می‌کنی جداست و همیشه سر وقتشه.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: quiet, height: 1.8),
        ),
        SizedBox(height: tokens.spacingLg),
        for (final preview in previews) ...[
          _PreviewCard(
            icon: preview.icon,
            title: preview.title,
            body: preview.body,
          ),
          SizedBox(height: tokens.spacingSm),
        ],
        SizedBox(height: tokens.spacingSm),
        GardenPressable(
          enabled: !busy,
          child: FilledButton.icon(
            onPressed: busy ? null : onEnable,
            style: FilledButton.styleFrom(
              backgroundColor: tokens.primary,
              foregroundColor: tokens.onPrimary,
              minimumSize: const Size(48, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCapsule),
              ),
              textStyle: TextStyle(
                fontFamily: tokens.bodyFontFamily,
                fontFamilyFallback: tokens.bodyFontFamilyFallback,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: busy
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: tokens.onPrimary,
                    ),
                  )
                : const GardenIcon(GardenIcons.notificationsOutlined),
            label: const Text('فعال کن'),
          ),
        ),
        SizedBox(height: tokens.spacingXs),
        TextButton(
          onPressed: busy ? null : onDecline,
          style: TextButton.styleFrom(
            foregroundColor: quiet,
            minimumSize: const Size(48, 48),
            textStyle: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontFamilyFallback: tokens.bodyFontFamilyFallback,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          child: const Text('فعلاً نه'),
        ),
        Text(
          'اگه فعلاً نه گفتی، دیگه خودمون سراغت نمیایم؛ هر وقت '
          'خواستی از تنظیمات ← قابلیت اطمینان یادآورها فعالش کن.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: quiet, height: 1.8),
        ),
      ],
    );
  }
}

/// One notification preview, shaped like a system notification
/// card (app glyph + title + body) on garden glass.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final GardenIconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: 'پیش‌نمایش یادآوری: $title، $body',
      child: ExcludeSemantics(
        child: GardenGlassCard(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacingLg,
            vertical: tokens.spacingMd,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.primary.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: kGardenPreviewGlyph,
                  height: kGardenPreviewGlyph,
                  child: GardenIcon(icon, size: 20, color: tokens.successText),
                ),
              ),
              SizedBox(width: tokens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.6,
                        color: tokens.onSurface,
                      ),
                    ),
                    Text(
                      body,
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.mutedText,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Preview glyph disc (visual only; the card is not tappable).
const double kGardenPreviewGlyph = 40;

String _faInt(int value) {
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  return value.toString().split('').map((d) => fa[int.parse(d)]).join();
}
