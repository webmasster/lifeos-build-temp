import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart'
    show BlackPillButton, GardenDirectionalIcon, GardenV6Tokens;
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart'
    show ClayAssets, ClayImage, V6QuietPillButton;
import 'onboarding_gate.dart' show onboardingSeenKey;
import 'personalization_page.dart';
import '../../core/design_system/garden_icons.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// One-time gentle personalization prompt for existing users
/// (Track A2), shown at the top of settings.
///
/// Existing users are never forced into re-onboarding. If they
/// finished onboarding before personalization existed (or skipped
/// it), this card appears once in settings: «شروع» opens
/// «شخصی‌سازی باغ», «بعداً» dismisses it, and either way — even
/// just leaving settings — it never shows again (the seen flag is
/// written on first display). The permanent settings entry below
/// it ([PersonalizationSettingsEntry]) always remains.
class PersonalizationPrompt extends ConsumerStatefulWidget {
  const PersonalizationPrompt({super.key});

  @override
  ConsumerState<PersonalizationPrompt> createState() =>
      _PersonalizationPromptState();
}

class _PersonalizationPromptState extends ConsumerState<PersonalizationPrompt> {
  AppStrings get s => ref.read(appStringsProvider);

  bool? _show;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final prefs = await SharedPreferences.getInstance();
    final onboardingSeen = prefs.getBool(onboardingSeenKey) == true;
    // Wait for the controller's own load so done/promptSeen are
    // real values, not defaults.
    await ref.read(personalizationProvider.notifier).ensureLoaded();
    if (!mounted) return;
    final state = ref.read(personalizationProvider);
    final show = onboardingSeen && !state.done && !state.promptSeen;
    if (!mounted) return;
    setState(() => _show = show);
    if (show) {
      // Shown once: record it now, keep the card for this visit.
      await ref.read(personalizationProvider.notifier).markPromptSeen();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    if (_show != true) return const SizedBox.shrink();
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.cardGap),
      child: GardenGlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const ClayImage(ClayAssets.sproutPot, size: 48),
                SizedBox(width: tokens.spacingSm),
                Expanded(
                  child: Text(
                    s.smPersonalizeYourGarden,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              s.smItTakesAMinuteChangeItWhenever,
              style: textTheme.bodyMedium?.copyWith(height: 1.8),
            ),
            const SizedBox(height: GardenSpace.s16),
            // Equal-height pair: starting and deferring carry the
            // same prominence geometry; only the fill differs.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: BlackPillButton(
                      label: s.smStart,
                      radius: GardenV6Tokens.radiusButton,
                      onPressed: () {
                        setState(() => _show = false);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const PersonalizationPage(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: GardenSpace.cardGap),
                  Expanded(
                    child: V6QuietPillButton(
                      label: s.smLater,
                      radius: GardenV6Tokens.radiusButton,
                      onPressed: () => setState(() => _show = false),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Permanent «شخصی‌سازی باغ» settings entry: name, wake/sleep
/// and module visibility/order, editable any time.
class PersonalizationSettingsEntry extends ConsumerWidget {
  const PersonalizationSettingsEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: ListTile(
        minTileHeight: 56,
        leading: const ClayImage(ClayAssets.leaf, size: 44),
        title: Text(s.smPersonalizeGarden),
        subtitle: Text(s.smNameAndSectionsYouSee),
        trailing: const GardenDirectionalIcon(icon: GardenIcons.chevronRight),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const PersonalizationPage(),
          ),
        ),
      ),
    );
  }
}
