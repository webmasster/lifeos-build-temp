import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/garden_tokens.dart';
import 'garden_dock.dart';
import 'garden_icons.dart';
import '../l10n/app_locale.dart';
import '../l10n/strings_shell_misc.dart';

/// How long the Undo affordance stays on screen. Matches the
/// existing TaskTile swipe-delete/defer pattern (6 seconds).
const gardenUndoDuration = Duration(seconds: 6);

/// Shows the garden delete+Undo SnackBar: [message] says what was
/// deleted, the action restores it via [onUndo].
///
/// This is the one shared pattern for every single-item delete in
/// the app (the redesign's TaskTile undo, generalised): the delete
/// happens immediately — no confirmation dialog — and Undo brings
/// the exact row back. Confirmation dialogs remain only for bulk /
/// irreversible wipes and security actions.
///
/// [onUndo] failures are surfaced honestly with a follow-up
/// SnackBar instead of failing silently. Callers that pop their
/// own route right after deleting should capture the messenger
/// first (see [showGardenUndoSnackBarOnMessenger]).
void showGardenUndoSnackBar(
  BuildContext context, {
  required String message,
  required Future<void> Function() onUndo,
  AppStrings? strings,
}) {
  showGardenUndoSnackBarOnMessenger(
    ScaffoldMessenger.of(context),
    message: message,
    onUndo: onUndo,
    strings: strings,
    // Float above the dock overlay, never across its tabs.
    bottomMargin: gardenDockClearance(context),
  );
}

/// Messenger-capturing variant of [showGardenUndoSnackBar], for
/// delete flows that close a sheet/page before showing the bar.
/// [bottomMargin] defaults to the dock clearance read from the
/// messenger's own context (always mounted, unlike a popped
/// sheet's), so the bar floats above the dock overlay on shell
/// pages without every caller threading it through.
void showGardenUndoSnackBarOnMessenger(
  ScaffoldMessengerState messenger, {
  required String message,
  required Future<void> Function() onUndo,
  double? bottomMargin,
  AppStrings? strings,
}) {
  final s = strings ?? _stringsOf(messenger.context);
  final margin = EdgeInsets.fromLTRB(
    16,
    16,
    16,
    bottomMargin ?? gardenDockClearance(messenger.context),
  );
  final tokens = messenger.context.garden;
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(tokens.radiusCard),
  );
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        // v3: icon disc + card-radius floating bar above the dock.
        // No live blur — a snackbar over the dock would spend a
        // third BackdropFilter.
        content: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.warningContainer,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: GardenSpace.s32,
                height: GardenSpace.s32,
                child: GardenIcon(
                  GardenIcons.undoRounded,
                  size: GardenIcon.small,
                  color: tokens.onWarningContainer,
                ),
              ),
            ),
            SizedBox(width: tokens.spacingMd),
            Expanded(child: Text(message)),
          ],
        ),
        duration: gardenUndoDuration,
        margin: margin,
        shape: shape,
        action: SnackBarAction(
          label: s.smUndo,
          onPressed: () {
            unawaited(() async {
              try {
                await onUndo();
              } catch (_) {
                messenger
                  ..clearSnackBars()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(s.smUndoFailedMessage),
                      margin: margin,
                      shape: shape,
                    ),
                  );
              }
            }());
          },
        ),
      ),
    );
}

AppStrings _stringsOf(BuildContext context) {
  try {
    return ProviderScope.containerOf(context).read(appStringsProvider);
  } catch (_) {
    return const AppStrings(AppLanguage.fa);
  }
}
