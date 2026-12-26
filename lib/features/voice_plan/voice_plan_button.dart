/// Prominent voice-planning entry («برنامه‌ریزی با صدا»).
///
/// Sits directly under the quick-add bar on امروز and برنامه —
/// thumb zone, full width, 56dp, aligned with the quick-add pill
/// row above it. Tapping opens [VoicePlanPage]; nothing else
/// happens until the user confirms a plan there.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/theme/garden_tokens.dart';
import 'voice_plan_page.dart';

class VoicePlanButton extends StatelessWidget {
  const VoicePlanButton({super.key});

  void _open(BuildContext context) {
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
        seed =
            'فردا ساعت هشت صبح بیدار بشم ساعت نه و نیم کلاس دارم '
            'ساعت ده یه جای دیگه برم دوشنبه این کار رو دارم '
            'پس‌فردا مهمونی دارم';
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
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Semantics(
      button: true,
      label: Fa.voicePlanButton,
      child: GardenPressable(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => _open(context),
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
                      Fa.voicePlanButton,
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
