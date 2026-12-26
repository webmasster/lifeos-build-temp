import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system/garden_components.dart'
    show GardenPressable, GardenV6Context;
import '../../core/lock/app_lock.dart' show normalizePinDigits;
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/design_system/garden_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Persian-numeral PIN pad shared by the lock screen and the
/// settings flows (set / confirm / authorize).
///
/// Keys are exactly 64dp on a strict 12dp-gap grid (3×64 + 2×12
/// = 216dp wide, every row/column aligned), every key is a
/// labelled semantic button («رقم ۱»), the dots row announces
/// how many digits are in, and a hardware keyboard works too
/// (ASCII, Persian and Arabic-Indic digits + backspace) for
/// desktop/windowed use. v6 keys are borderless card/tile discs
/// with filled/outline dots — never a live blur, so the lock
/// screen spends none of the blur budget. [onDark] picks the
/// charcoal-card pairing the lock screen needs over its
/// scrimmed backdrop, otherwise the settings-sheet pairing.
class PinPad extends ConsumerStatefulWidget {
  const PinPad({
    super.key,
    required this.onChanged,
    this.expectedLength,
    this.maxLength = 6,
    this.enabled = true,
    this.onDark = false,
    this.onBiometric,
    this.biometricLabel,
    this.autofocus = false,
  });

  /// Called with the normalised (ASCII) digits on every change.
  final ValueChanged<String> onChanged;

  /// When set, the dots row shows exactly this many slots and
  /// input stops there (unlock / confirm / authorize).
  final int? expectedLength;
  final int maxLength;
  final bool enabled;
  final bool onDark;

  /// Shows the biometric key when non-null.
  final VoidCallback? onBiometric;
  final String? biometricLabel;
  final bool autofocus;

  @override
  ConsumerState<PinPad> createState() => PinPadState();
}

class PinPadState extends ConsumerState<PinPad> {
  AppStrings get s => ref.read(appStringsProvider);

  String _digits = '';
  final FocusNode _focusNode = FocusNode(debugLabel: 'pin-pad');

  String get digits => _digits;

  void clear() {
    if (_digits.isEmpty) return;
    setState(() => _digits = '');
    widget.onChanged(_digits);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  int get _limit => widget.expectedLength ?? widget.maxLength;

  void _press(String digit) {
    if (!widget.enabled || _digits.length >= _limit) return;
    setState(() => _digits = '$_digits$digit');
    widget.onChanged(_digits);
  }

  void _backspace() {
    if (!widget.enabled || _digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
    widget.onChanged(_digits);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace ||
        event.logicalKey == LogicalKeyboardKey.delete) {
      _backspace();
      return KeyEventResult.handled;
    }
    final character = event.character;
    if (character != null) {
      final normalized = normalizePinDigits(character);
      if (normalized.length == 1) {
        _press(normalized);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final effects = GardenEffects.of(context);
    final dotCount = widget.expectedLength ?? widget.maxLength;
    return Focus(
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: s.smDigitsEnteredOf.smArgs([
              s.digits(_digits.length.toString()),
              s.digits(dotCount.toString()),
            ]),
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Fixed 16dp slots with a 12dp gap: a dot
                  // filling never shifts its neighbours.
                  for (var i = 0; i < dotCount; i++) ...[
                    if (i > 0) const SizedBox(width: GardenSpace.s12),
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: Center(
                        child: AnimatedContainer(
                          duration: effects.animationsEnabled
                              ? tokens.motionFast
                              : Duration.zero,
                          curve: tokens.motionCurve,
                          width: i < _digits.length ? 16 : 12,
                          height: i < _digits.length ? 16 : 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            // v6 dots, borderless: filled = solid
                            // CTA disc (16dp), empty = smaller
                            // quiet wash disc (12dp) — state reads
                            // by fill and size, no outline ring.
                            color: i < _digits.length
                                ? context.gardenV6.cta
                                : context.gardenV6.quietText.withValues(
                                    alpha: 0.35,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: GardenSpace.s24),
          // RTL: the pad is laid out ۱-۲-۳ from the right, the
          // way a Persian phone dialler reads. Directionality is
          // inherited (rtl), so the first key lands rightmost.
          // Strict grid: 64dp keys, 12dp gaps both axes.
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ]) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var c = 0; c < row.length; c++) ...[
                  if (c > 0) const SizedBox(width: GardenSpace.s12),
                  _PinKey(
                    label: s.digits(row[c]),
                    semanticLabel: s.smDigit.smArgs([s.digits(row[c])]),
                    onDark: widget.onDark,
                    enabled: widget.enabled,
                    onTap: () => _press(row[c]),
                  ),
                ],
              ],
            ),
            const SizedBox(height: GardenSpace.s12),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.onBiometric != null)
                _PinKey(
                  icon: GardenIcons.fingerprint,
                  semanticLabel:
                      widget.biometricLabel ?? s.smUnlockWithFingerprintOrFace2,
                  onDark: widget.onDark,
                  enabled: widget.enabled,
                  onTap: widget.onBiometric,
                  accent: true,
                )
              else
                const SizedBox(width: 64, height: 64),
              const SizedBox(width: GardenSpace.s12),
              _PinKey(
                label: s.digits('0'),
                semanticLabel: s.smDigit.smArgs([s.digits('0')]),
                onDark: widget.onDark,
                enabled: widget.enabled,
                onTap: () => _press('0'),
              ),
              const SizedBox(width: GardenSpace.s12),
              _PinKey(
                icon: GardenIcons.backspaceOutlined,
                semanticLabel: s.smDeleteLastDigit,
                onDark: widget.onDark,
                enabled: widget.enabled && _digits.isNotEmpty,
                onTap: _backspace,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    this.label,
    this.icon,
    required this.semanticLabel,
    required this.onDark,
    required this.enabled,
    required this.onTap,
    this.accent = false,
  });

  final String? label;
  final GardenIconData? icon;
  final String semanticLabel;
  final bool onDark;
  final bool enabled;
  final VoidCallback? onTap;

  /// Biometric key: amber glyph + wash so the affordance reads
  /// at a glance without becoming a second primary action.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    // v6: borderless card disc (tile ground for the biometric
    // accent), glyph in onCard — no rim, no live blur.
    final foreground = v6.onCard;
    final effective = enabled ? foreground : foreground.withValues(alpha: 0.4);
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? onTap : null,
      child: ExcludeSemantics(
        child: GardenPressable(
          enabled: enabled,
          pressedScale: 0.94,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent ? v6.tileGround : v6.card,
              boxShadow: v6.softShadow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: enabled ? onTap : null,
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: Center(
                    child: icon != null
                        ? GardenIcon(icon, size: 28, color: effective)
                        : Text(
                            label!,
                            style: TextStyle(
                              fontFamily: tokens.bodyFontFamily,
                              fontFamilyFallback: tokens.bodyFontFamilyFallback,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              fontFeatures: GardenType.tabular,
                              color: effective,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
