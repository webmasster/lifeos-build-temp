import 'package:flutter/material.dart';
import '../theme/garden_tokens.dart';
import 'garden_liquid_glass.dart';

/// Living Garden shell chrome (DESIGN_SYSTEM.md 3 and 7, v3
/// Liquid Glass): the app bar (theme mode lives in Settings since v5).
///
/// Blur budget (max two live BackdropFilters per screen, dock
/// included): the header deliberately spends NONE. It is fake
/// chrome — the chrome-glass gradient recipe without blur, a
/// specular bottom hairline, and a soft scroll-edge fade below
/// it so content dissolves under the bar. The two live blurs
/// stay reserved for the floating dock and one modal
/// (sheet/dialog). Chrome fill keeps onSurface/mutedText AA
/// over worst-case content in both modes.
AppBar gardenAppBar({
  required BuildContext context,
  required Widget title,
  Widget? leading,
  List<Widget>? actions,
  bool centerTitle = true,
}) {
  final tokens = context.garden;
  return AppBar(
    title: title,
    leading: leading,
    actions: actions,
    centerTitle: centerTitle,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    foregroundColor: tokens.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
    flexibleSpace: const _GardenAppBarBackground(),
  );
}

/// Fake-chrome app-bar background (v3): chrome gradient +
/// specular edge, no blur, plus a soft scroll-edge fade hanging
/// below the bar. Wrapped in a [RepaintBoundary] so scrolling
/// content under the bar never repaints it.
class _GardenAppBarBackground extends StatelessWidget {
  const _GardenAppBarBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GardenLiquidSurface(
            level: GardenMaterialLevel.chrome,
            liveBlur: false,
            radius: BorderRadius.zero,
            shadowLevel: 0,
            child: const SizedBox.expand(),
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: -24,
          child: GardenScrollEdgeFade(),
        ),
      ],
    );
  }
}
