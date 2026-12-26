import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system/garden_icons.dart';
import '../../core/design_system/garden_v6_tokens.dart';
import '../../core/settings/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Theme-mode selector v9 — three preview cards, the pattern
/// Apple (iOS/macOS Appearance), GitHub Appearance and Linear
/// use: each option shows a miniature of the app in that mode
/// (light screen / dark screen / half-and-half for system),
/// label + professional glyph underneath, selected card ringed
/// with a filled check badge. Replaces the segmented pill the
/// owner rejected: at 390dp the preview itself says what the
/// choice does, no tiny icon needs decoding.
class ThemeModeCards extends ConsumerWidget {
  const ThemeModeCards({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppThemeMode selected;
  final ValueChanged<AppThemeMode> onChanged;

  static List<(AppThemeMode, String, GardenIconData)> _optionsFor(
    AppStrings s,
  ) => <(AppThemeMode, String, GardenIconData)>[
    (AppThemeMode.light, s.smThemeLight, GardenIcons.themeLightGarden),
    (AppThemeMode.dark, s.smThemeDark, GardenIcons.themeDarkGarden),
    (AppThemeMode.system, s.smThemeSystem, GardenIcons.themeSystemGarden),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _optionsFor(s).length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _ThemeCard(
              mode: _optionsFor(s)[i].$1,
              label: _optionsFor(s)[i].$2,
              icon: _optionsFor(s)[i].$3,
              selected: _optionsFor(s)[i].$1 == selected,
              onTap: () => onChanged(_optionsFor(s)[i].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.mode,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final String label;
  final GardenIconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final labelColor = selected ? v6.onCard : v6.quietText;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              if (!selected) HapticFeedback.selectionClick();
              onTap();
            },
            borderRadius: BorderRadius.circular(24),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      height: 108,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        // Selected ring is a deliberate 3dp
                        // affordance (Apple/GitHub selected
                        // thumbnail), never a hairline.
                        border: Border.all(
                          color: selected ? v6.cta : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: v6.softShadow,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: _Preview(mode: mode),
                      ),
                    ),
                    PositionedDirectional(
                      top: -8,
                      end: -8,
                      child: AnimatedScale(
                        scale: selected ? 1 : 0,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutBack,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: v6.cta,
                            shape: BoxShape.circle,
                          ),
                          child: GardenIcon(
                            GardenIcons.check,
                            size: 16,
                            color: v6.onCta,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GardenIcon(icon, size: 20, color: labelColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: labelColor,
                          fontSize: 15,
                          height: 1.25,
                          leadingDistribution: TextLeadingDistribution.even,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Miniature app screen in the mode's own palette, whatever the
/// current theme is — the thumbnail must preview the choice,
/// not echo the present. System is split light/dark (Apple
/// Auto thumbnail).
class _Preview extends StatelessWidget {
  const _Preview({required this.mode});

  final AppThemeMode mode;

  @override
  Widget build(BuildContext context) {
    return switch (mode) {
      AppThemeMode.light => const _MiniScreen(dark: false),
      AppThemeMode.dark => const _MiniScreen(dark: true),
      AppThemeMode.system => const Row(
        children: [
          Expanded(child: _MiniScreen(dark: false, half: true)),
          Expanded(child: _MiniScreen(dark: true, half: true)),
        ],
      ),
    };
  }
}

class _MiniScreen extends StatelessWidget {
  const _MiniScreen({required this.dark, this.half = false});

  final bool dark;
  final bool half;

  @override
  Widget build(BuildContext context) {
    // Dark preview sits a step above the dark page ground so
    // its silhouette survives on a dark settings page.
    final bg = dark ? const Color(0xFF2A2D24) : const Color(0xFFF2EEE3);
    final card = dark ? const Color(0xFF33302A) : const Color(0xFFFFFFFF);
    final lineStrong = dark ? const Color(0xFF8A8578) : const Color(0xFFB9B2A0);
    final lineSoft = dark ? const Color(0xFF4A463C) : const Color(0xFFE3DAC6);
    final dockDot = dark ? const Color(0xFFF4EEE3) : const Color(0xFF141412);
    final header = dark
        ? const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFF8A4B2A), Color(0xFF14565C)],
          )
        : const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Color(0xFFE08A5A), Color(0xFF2A9D9B)],
          );
    final pad = half ? 7.0 : 10.0;
    return Container(
      color: bg,
      padding: EdgeInsets.fromLTRB(pad, 9, pad, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mesh hero strip with the giant-number dot.
          Container(
            height: 28,
            decoration: BoxDecoration(
              gradient: header,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: Container(
              width: 18,
              height: 7,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 7),
          // Content card with skeleton lines.
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 6,
                  decoration: BoxDecoration(
                    color: lineStrong,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: lineSoft,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Floating dock pill.
          Center(
            child: Container(
              width: half ? 34 : 52,
              height: 14,
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == 1 ? dockDot : lineSoft,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
