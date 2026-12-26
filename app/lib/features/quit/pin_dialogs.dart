import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/quit/quit_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../garden_growth/clay_art.dart';
import 'quit_controller.dart';

Widget _pinTitle(BuildContext context, String title) {
  final tokens = context.garden;
  final v6 = context.gardenV6;
  return Row(
    children: [
      const ClayArt(
        asset: GardenClay.quitShield,
        fallbackIcon: GardenIcons.lockOutlined,
        size: 48,
      ),
      const SizedBox(width: GardenSpace.s12),
      Expanded(
        child: Text(title, style: tokens.headlineStyle(color: v6.onCard)),
      ),
    ],
  );
}

ShapeBorder _pinShape(BuildContext context) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
);

/// PIN dialogs for the quit module (used from Settings).
/// The PIN is stored only as a salted iterated hash — never plaintext.

/// Sets (or changes) the module PIN: two 4-digit fields.
Future<void> showSetPinDialog(BuildContext context, WidgetRef ref) async {
  final strings = ref.read(appStringsProvider);
  final first = TextEditingController();
  final second = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: context.gardenV6.card,
        shape: _pinShape(context),
        title: _pinTitle(context, strings.quitPinSet),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: first,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: strings.quitPinNew,
                counterText: '',
              ),
            ),
            const SizedBox(height: GardenSpace.s16),
            TextField(
              controller: second,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: strings.quitPinConfirm,
                counterText: '',
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: GardenSpace.s8),
                child: Text(
                  error!,
                  style: context.garden.bodySmallStyle(
                    color: context.garden.errorText,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          GardenButton(
            label: strings.cancel,
            kind: GardenButtonKind.ghost,
            // Same-row law: match the 56dp save pill.
            height: GardenV6Tokens.ctaHeight,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          BlackPillButton(
            label: strings.save,
            expand: false,
            onPressed: () {
              if (!isValidPin(first.text.trim()) ||
                  !isValidPin(second.text.trim())) {
                setState(() => error = strings.quitPinEnter);
                return;
              }
              if (first.text.trim() != second.text.trim()) {
                setState(() => error = strings.quitPinMismatch);
                return;
              }
              Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    ),
  );
  if (ok == true && context.mounted) {
    await ref.read(quitControllerProvider.notifier).setPin(first.text.trim());
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitPinSetDone)));
  }
}

/// Verifies the current PIN, then removes it.
Future<void> showRemovePinDialog(BuildContext context, WidgetRef ref) async {
  final strings = ref.read(appStringsProvider);
  final pin = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        backgroundColor: context.gardenV6.card,
        shape: _pinShape(context),
        title: _pinTitle(context, strings.quitPinRemove),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pin,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: strings.quitPinEnter,
                counterText: '',
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: GardenSpace.s8),
                child: Text(
                  error!,
                  style: context.garden.bodySmallStyle(
                    color: context.garden.errorText,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          GardenButton(
            label: strings.cancel,
            kind: GardenButtonKind.ghost,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          GardenButton(
            label: strings.delete,
            kind: GardenButtonKind.danger,
            onPressed: () async {
              final verified = await ref
                  .read(quitControllerProvider.notifier)
                  .unlock(pin.text.trim());
              if (!verified) {
                setState(() => error = strings.quitPinWrong);
                return;
              }
              if (context.mounted) Navigator.of(context).pop(true);
            },
          ),
        ],
      ),
    ),
  );
  if (ok == true && context.mounted) {
    await ref.read(quitControllerProvider.notifier).clearPin();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitPinRemoved)));
  }
}
