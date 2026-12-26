/// Prominent voice-planning entry («برنامه‌ریزی با صدا»).
///
/// Sits directly under the quick-add bar on امروز and برنامه —
/// thumb zone, full width, 56dp, aligned with the quick-add pill
/// row above it. Tapping opens [VoicePlanPage]; nothing else
/// happens until the user confirms a plan there.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_voice_assistant.dart';
import '../../core/theme/garden_tokens.dart';
import 'voice_plan_page.dart';

class VoicePlanButton extends ConsumerWidget {
  const VoicePlanButton({super.key});

  void _open(BuildContext context, AppStrings strings) {
    // Debug-only screenshot seed: ?voice_demo=listening|review
    // on web opens the page with a sample transcript so the
    // listening/review states can be captured without a real
    // microphone. Compiled out of release builds (kDebugMode),
    // and the release path never seeds anything.
    String? seed;
    VoicePlanSeedPhase? seedPhase;
    if (kDebugMode && kIsWeb) {
      final demo = Uri.base.queryParameters['voice_demo'];
      if (demo == 'listening' || demo == 'review') {
        seed = strings.vaDemoSeed;
        seedPhase = demo == 'review'
            ? VoicePlanSeedPhase.review
            : VoicePlanSeedPhase.listening;
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            VoicePlanPage(seedTranscript: seed, seedPhase: seedPhase),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final strings = ref.watch(appStringsProvider);
    return Semantics(
      button: true,
      label: strings.vaVoicePlanButton,
      child: GardenPressable(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _open(context, strings),
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
            splashColor: v6.onCard.withValues(alpha: 0.06),
            highlightColor: Colors.transparent,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: v6.tileGround,
                borderRadius: BorderRadius.circular(
                  GardenV6Tokens.radiusCapsule,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedGardenIcon(
                    icon: GardenIcons.micOutlined,
                    filledIcon: GardenIcons.micFilled,
                    moment: GardenIconMoment.focus,
                    size: GardenIcon.medium,
                    color: v6.onCard,
                  ),
                  const SizedBox(width: GardenSpace.s8),
                  Flexible(
                    child: Text(
                      strings.vaVoicePlanButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens
                          .bodyStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
