import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/google_account/google_account.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'profile_identity.dart';
import 'profile_repository.dart';
import '../../core/time/jalali.dart';

/// Profile identity header + Google account rows — big-app
/// pattern (owner orders 2026-12-15: «قسمت پروفایل مثل
/// اپ‌های خیلی بزرگ», then the circled duplicate removed).
///
/// Research (sources read 2026-12-15): Spotify profile =
/// avatar + display name + plan, account actions below
/// (newsroom.spotify.com, support.spotify.com); Instagram/
/// YouTube/Google = ONE identity header (avatar, name,
/// email/handle, bio), then quiet grouped rows — the email
/// is never repeated in a second «account» row, and
/// sign-out is a plain row inside the account/edit area,
/// never a big button (help.instagram.com,
/// support.google.com).
///
/// So [ProfileIdentityHeader] shows identity exactly once:
/// avatar (own photo → Google photo → placeholder), name
/// (the name the user set wins over the Google name),
/// email, bio when written, plan chip. Signed out it keeps
/// the one «ورود با گوگل» button so sign-in stays
/// discoverable. The account management itself — which
/// Google account is connected + quiet sign-out — lives in
/// [GoogleAccountRows] on the edit-profile page.
///
/// Backup/sync runs silently in the background (see
/// google_account.dart); there are no backup buttons or
/// toggles. Phase 4: the sync key lives only on this phone,
/// so account settings carries the recovery-key export/import
/// rows — the one explicit action a new phone needs. Login
/// failures and a missing recovery key are shown. The session persists across app close/reboot
/// until explicit sign-out. Deliberately does NOT call
/// refresh() on open: the app shell triggers the one silent
/// restore at start and the controller single-flights +
/// backs off — opening this page must never re-attempt
/// Google login.
class ProfileIdentityHeader extends ConsumerWidget {
  const ProfileIdentityHeader({
    super.key,
    required this.onRestored,
    this.planLabel,
  });

  /// Called after a silent background restore replaced local
  /// data, so the profile page can refresh its providers.
  final Future<void> Function() onRestored;

  /// Current plan («رایگان» / «هفتهٔ آزمایشی» / «پریمیوم» …),
  /// shown as a quiet chip in the profile header.
  final String? planLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(googleAccountControllerProvider);
    final controller = ref.read(googleAccountControllerProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final account = state.account;
    final identity = ref.watch(profileIdentityProvider);
    final localName = ref
        .watch(localProfileProvider)
        .valueOrNull
        ?.displayName
        .trim();
    // The name the user set in edit-profile wins; the Google
    // name is only the starting point (Spotify/YouTube rule).
    final displayName = (localName != null && localName.isNotEmpty)
        ? localName
        : account?.label;

    ref.listen(
      googleAccountControllerProvider.select((s) => s.restoreGeneration),
      (previous, next) {
        if (previous != null && next > previous) {
          onRestored();
        }
      },
    );

    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Identity, once: avatar + name + email + bio +
          // plan chip. No second account row repeating it.
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacingLg,
              tokens.spacingLg,
              tokens.spacingLg,
              tokens.spacingLg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ProfileAvatar(size: 64),
                SizedBox(width: tokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName ?? strings.yourAccount,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.titleStyle().copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (account != null)
                        Text(
                          account.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.right,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedText,
                          ),
                        )
                      else
                        Text(
                          strings.googleAccount,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.mutedText,
                          ),
                        ),
                      if (identity.bio.isNotEmpty) ...[
                        SizedBox(height: tokens.spacingXs),
                        Text(
                          identity.bio,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: tokens.onSurface,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (planLabel != null) ...[
                  SizedBox(width: tokens.spacingSm),
                  Semantics(
                    label: '${strings.subscriptionStatus}: $planLabel',
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacingMd,
                        vertical: tokens.spacingXs,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.secondaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        planLabel!,
                        style: textTheme.labelLarge?.copyWith(
                          color: tokens.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!state.configured) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.googleNotConfigured,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                      height: 1.8,
                    ),
                  ),
                  SizedBox(height: tokens.spacingMd),
                  GardenButton(
                    label: strings.googleSignIn,
                    expand: true,
                    onPressed: null,
                  ),
                ],
              ),
            ),
          ] else if (account == null) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.googleSignInExplain,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                      height: 1.8,
                    ),
                  ),
                  SizedBox(height: tokens.spacingMd),
                  GardenButton(
                    label: strings.googleSignIn,
                    expand: true,
                    loading: state.busy,
                    onPressed: state.busy ? null : controller.signIn,
                  ),
                ],
              ),
            ),
          ],
          if (state.message != null) ...[
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  strings.text(state.message!),
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.warningText,
                    height: 1.8,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The account group for the edit-profile page: which
/// Google account is connected, and the quiet sign-out row
/// (big-app placement — inside account/edit, last, plain).
/// Signed out, it offers the same one «ورود با گوگل» action.
class GoogleAccountRows extends ConsumerWidget {
  const GoogleAccountRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(googleAccountControllerProvider);
    final controller = ref.read(googleAccountControllerProvider.notifier);
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final account = state.account;

    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (account != null) ...[
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: const _GoogleMark(size: 36),
              title: Text(strings.googleAccount),
              subtitle: Text(
                account.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
            ),
            // Backup state is explicit, never a guess: where the
            // copy lives, that it is encrypted, and when the last
            // successful sync happened on this phone.
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                tokens.spacingSm,
                tokens.spacingLg,
                tokens.spacingSm,
              ),
              child: Text(
                state.lastSyncAt == null
                    ? strings.backupNoSyncYet
                    : '${strings.lastBackupPrefix}: '
                          '${strings.language == AppLanguage.fa ? formatJalali(state.lastSyncAt!) : strings.date(state.lastSyncAt!)} — '
                          '${strings.backupEncryptedKeyHere}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
              ),
            ),
            if (state.accountSwitchBlocked) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacingLg,
                  tokens.spacingSm,
                  tokens.spacingLg,
                  0,
                ),
                child: Text(
                  strings.accountSwitchWarning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.warningText,
                    height: 1.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacingLg,
                  tokens.spacingSm,
                  tokens.spacingLg,
                  tokens.spacingSm,
                ),
                child: Wrap(
                  spacing: tokens.spacingSm,
                  runSpacing: tokens.spacingSm,
                  children: [
                    GardenButton(
                      label: strings.uploadLocalToAccount,
                      kind: GardenButtonKind.secondary,
                      onPressed: controller.resolveAccountSwitchUploadLocal,
                    ),
                    GardenButton(
                      label: strings.restoreAccountBackup,
                      kind: GardenButtonKind.secondary,
                      onPressed: () async {
                        final ok = await controller
                            .resolveAccountSwitchRestoreRemote();
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(strings.restoreAccountFailed),
                            ),
                          );
                        }
                      },
                    ),
                    GardenButton(
                      label: strings.signOutBackPrevious,
                      kind: GardenButtonKind.ghost,
                      onPressed: controller.signOut,
                    ),
                  ],
                ),
              ),
            ],
            if (state.syncConflict) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacingLg,
                  tokens.spacingSm,
                  tokens.spacingLg,
                  0,
                ),
                child: Text(
                  strings.syncConflictWarning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.warningText,
                    height: 1.8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacingLg,
                  tokens.spacingSm,
                  tokens.spacingLg,
                  tokens.spacingSm,
                ),
                child: Wrap(
                  spacing: tokens.spacingSm,
                  runSpacing: tokens.spacingSm,
                  children: [
                    GardenButton(
                      label: strings.keepLocalData,
                      kind: GardenButtonKind.secondary,
                      onPressed: controller.resolveConflictKeepLocal,
                    ),
                    GardenButton(
                      label: strings.restoreOtherDevice,
                      kind: GardenButtonKind.secondary,
                      onPressed: () async {
                        final ok = await controller
                            .resolveConflictRestoreRemote();
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(strings.restoreDriveFailed)),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.lockOutlined,
                color: tokens.primary,
              ),
              title: Text(strings.recoveryKeyTitle),
              subtitle: Text(strings.recoveryKeyHint, maxLines: 2),
              onTap: () => _showRecoveryKey(context, ref, controller),
            ),
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.downloadOutlined,
                color: tokens.primary,
              ),
              title: Text(strings.importRecoveryKeyTitle),
              subtitle: Text(
                state.needsRecoveryKey
                    ? strings.driveWaitingKey
                    : strings.enterPreviousKeyHere,
                maxLines: 2,
              ),
              onTap: () => _importRecoveryKey(context, ref, controller),
            ),
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.lockOutlined,
                color: tokens.primary,
              ),
              title: Text(
                state.needsRecoveryPassphrase
                    ? strings.recoverWithPassphrase
                    : strings.backupPassphraseTitle,
              ),
              subtitle: Text(
                state.needsRecoveryPassphrase
                    ? strings.enterPassphraseRestore
                    : strings.choosePassphraseHint,
                maxLines: 3,
              ),
              onTap: () => _recoveryPassphrase(
                context,
                ref,
                controller,
                unlock: state.needsRecoveryPassphrase,
              ),
            ),
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.logoutOutlined,
                color: tokens.errorText,
              ),
              title: Text(
                strings.signOut,
                style: TextStyle(color: tokens.errorText),
              ),
              enabled: !state.busy,
              onTap: state.busy ? null : controller.signOut,
            ),
          ] else
            ListTile(
              minTileHeight: 56,
              contentPadding: EdgeInsets.symmetric(
                horizontal: tokens.spacingLg,
              ),
              leading: const _GoogleMark(size: 36),
              title: Text(strings.googleSignIn),
              subtitle: Text(
                state.configured
                    ? strings.googleBackupHiddenHint
                    : strings.notConfiguredSoon,
                maxLines: 2,
              ),
              enabled: state.configured && !state.busy,
              onTap: (state.configured && !state.busy)
                  ? controller.signIn
                  : null,
            ),
          if (state.message != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.spacingLg,
                0,
                tokens.spacingLg,
                tokens.spacingLg,
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  strings.text(state.message!),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: tokens.warningText,
                    height: 1.8,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _showRecoveryKey(
  BuildContext context,
  WidgetRef ref,
  GoogleAccountController controller,
) async {
  final strings = ref.read(appStringsProvider);
  final key = await controller.exportRecoveryKey();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.recoveryKeyTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.recoveryKeyExplain),
          const SizedBox(height: 12),
          SelectableText(
            key,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: key));
            if (dialogContext.mounted) {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.recoveryKeyCopied)),
              );
            }
          },
          child: Text(strings.copy),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.close),
        ),
      ],
    ),
  );
}

Future<void> _importRecoveryKey(
  BuildContext context,
  WidgetRef ref,
  GoogleAccountController controller,
) async {
  final strings = ref.read(appStringsProvider);
  final textController = TextEditingController();
  final entered = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.importRecoveryKeyTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(strings.importKeyExplain),
          const SizedBox(height: 12),
          TextField(
            controller: textController,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: strings.recoveryKey,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(textController.text),
          child: Text(strings.enter),
        ),
      ],
    ),
  );
  textController.dispose();
  if (entered == null || entered.trim().isEmpty || !context.mounted) {
    return;
  }
  final ok = await controller.importRecoveryKey(entered);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(ok ? strings.keyRegisteredRestoring : strings.keyWrong),
    ),
  );
}

Future<void> _recoveryPassphrase(
  BuildContext context,
  WidgetRef ref,
  GoogleAccountController controller, {
  required bool unlock,
}) async {
  final strings = ref.read(appStringsProvider);
  final textController = TextEditingController();
  final entered = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        unlock ? strings.recoverWithPassphrase : strings.backupPassphraseTitle,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            unlock
                ? strings.unlockPassphraseExplain
                : strings.setPassphraseExplain,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: textController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: strings.recoveryPassphrase,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(textController.text),
          child: Text(unlock ? strings.recover : strings.save),
        ),
      ],
    ),
  );
  textController.dispose();
  if (entered == null || entered.isEmpty || !context.mounted) return;
  final ok = unlock
      ? await controller.unlockWithRecoveryPassphrase(entered)
      : await controller.setRecoveryPassphrase(entered);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        ok
            ? (unlock
                  ? strings.passphraseCorrectRestoring
                  : strings.passphraseRegistered)
            : (unlock
                  ? strings.passphraseWrongNoBackup
                  : strings.passphraseSetFailed),
      ),
    ),
  );
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark({this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Text(
        'G',
        textDirection: TextDirection.ltr,
        style: TextStyle(
          color: const Color(0xFF4285F4),
          fontSize: size * 0.55,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
