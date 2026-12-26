import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_tokens.dart';
import '../premium/premium_gate.dart';
import '../coach/garden_presentation.dart';
import '../../data/backup/auto_backup.dart';
import '../../data/database/app_database.dart';
import '../../data/database/backup_service.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Phase 1.3 — backup & restore UI for settings.
///
/// Manual backup is a password-protected `.lifeos` file saved
/// through the system file picker (SAF) or sent through the
/// share sheet. Restore picks a file (`.lifeos` or a legacy
/// v1.0.0 plain backup), asks for the password when needed,
/// shows a plain-Persian preview, and only then replaces the
/// data — after an automatic snapshot of the current state.
/// No paste-text flow any more, and no raw error text or file
/// paths are ever shown.

AppStrings _stringsOf(BuildContext context) =>
    ProviderScope.containerOf(context).read(appStringsProvider);

/// Full manual-export flow: choose password → save or share.
/// Returns true only when a file was actually saved/shared.
/// Used by [BackupSection] and by the delete-data dialog (which
/// keeps its Delete button disabled until this returns true).
Future<bool> runEncryptedBackupExport(
  BuildContext context,
  WidgetRef ref,
) async {
  final s = ref.read(appStringsProvider);
  final password = await _showSetPasswordDialog(context);
  if (password == null || !context.mounted) return false;
  final action = await showGardenChromeSheet<_ExportAction>(
    context,
    builder: (context) => Padding(
      padding: const EdgeInsets.only(bottom: GardenSpace.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s20,
              vertical: GardenSpace.s8,
            ),
            leading: const GardenRowLeading(icon: GardenIcons.saveOutlined),
            title: Text(s.smSaveToFile),
            subtitle: Text(s.smYouChooseWhereItIsSaved),
            onTap: () => Navigator.of(context).pop(_ExportAction.save),
          ),
          ListTile(
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s20,
              vertical: GardenSpace.s8,
            ),
            leading: const GardenRowLeading(icon: GardenIcons.shareOutlined),
            title: Text(s.smShare),
            subtitle: Text(s.smSendItToYourselfEGTo),
            onTap: () => Navigator.of(context).pop(_ExportAction.share),
          ),
        ],
      ),
    ),
  );
  if (action == null || !context.mounted) return false;

  final service = BackupService(ref.read(appDatabaseProvider));
  final Uint8List bytes;
  try {
    bytes = await _withBusy(
      context,
      s.smCreatingEncryptedBackup,
      () => service.createEncryptedBackup(password),
    );
  } on BackupException catch (e) {
    if (context.mounted) _snack(context, s.rmText(e.message));
    return false;
  } catch (_) {
    if (context.mounted) {
      _snack(context, s.smBackupFailedTryOnceMore);
    }
    return false;
  }
  if (!context.mounted) return false;

  final fileName = BackupService.suggestedFileName();
  var done = false;
  try {
    if (action == _ExportAction.save) {
      final savedPath = await FilePicker.saveFile(
        dialogTitle: s.smSaveBackup,
        fileName: fileName,
        bytes: bytes,
      );
      done = savedPath != null;
      if (done && context.mounted) {
        _snack(context, s.smEncryptedBackupSavedKeepYourPasswordSomewhere);
      }
    } else {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/octet-stream')],
          subject: s.smPersonalLifeOsBackup,
          text: s.smEncryptedPersonalLifeOsBackupFile,
        ),
      );
      done = result.status == ShareResultStatus.success;
      if (done && context.mounted) {
        _snack(context, s.smEncryptedBackupSentKeepYourPasswordSomewhere);
      }
    }
  } catch (_) {
    if (context.mounted) {
      _snack(context, s.smBackupFailedTryOnceMore);
    }
    return false;
  }
  return done;
}

enum _ExportAction { save, share }

/// Delete-all-data companion: removes auto-backups, pre-restore
/// snapshots and the device key so nothing restorable remains.
Future<void> clearAutoBackups(WidgetRef ref) =>
    BackupService(ref.read(appDatabaseProvider)).autoBackupManager.clearAll();

/// The «پشتیبان‌گیری و بازیابی» settings card.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key, required this.onRestored});

  /// Called after a successful restore so settings can refresh
  /// the controllers and re-sync reminders.
  final Future<void> Function() onRestored;

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  AppStrings get s => ref.read(appStringsProvider);

  List<AutoBackupEntry> _autoBackups = const [];

  BackupService get _service => BackupService(ref.read(appDatabaseProvider));

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final entries = await _service.autoBackupManager.listAutoBackups();
      if (!mounted) return;
      setState(() {
        _autoBackups = entries;
      });
    } catch (_) {
      // Status is informational; never break settings over it.
    }
  }

  String get _autoSubtitle {
    if (_autoBackups.isEmpty) {
      return s.smAnAutomaticCopyIsKeptOnThis;
    }
    final latest = _autoBackups.first.createdAt;
    return s.smLatestAutomaticCopyCopiesKeptOnThis.smArgs([
      _formatDateTime(s, latest),
      s.digits(_autoBackups.length.toString()),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    // Rebuild when premium state changes (trial/purchase) so the
    // auto-backup tile unlocks without leaving settings.
    ref.watch(entitlementControllerProvider);
    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              GardenSpace.s16,
              GardenSpace.s16,
              GardenSpace.s16,
              GardenSpace.s4,
            ),
            child: GardenSectionHeader(
              title: s.smBackupAndRestore,
              icon: GardenIcons.backupOutlined,
            ),
          ),
          // Owner order 2026-12-15: no manual-backup reminder
          // banner here or anywhere — backup is silent.
          ListTile(
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s8,
            ),
            leading: const GardenRowLeading(icon: GardenIcons.lockOutlined),
            title: Text(s.smCreateEncryptedBackup),
            subtitle: Text(s.smItLocksWithAPasswordYouChoose),
            onTap: () async {
              await runEncryptedBackupExport(context, ref);
              await _refresh();
            },
          ),
          ListTile(
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s8,
            ),
            leading: const GardenRowLeading(icon: GardenIcons.restoreOutlined),
            title: Text(s.smRestoreFromBackupFile),
            subtitle: Text(s.smChooseTheBackupFileBeforeRestoringI),
            onTap: _restoreFromFile,
          ),
          // Phase 2: creating daily auto-backups is premium;
          // restoring existing ones and manual encrypted backup
          // above stay free for everyone, always.
          Builder(
            builder: (context) {
              final autoBackupUnlocked = hasPremiumFeature(
                ref,
                PremiumFeature.autoBackup,
              );
              return ListTile(
                minTileHeight: 56,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s16,
                  vertical: GardenSpace.s8,
                ),
                leading: const GardenRowLeading(
                  icon: GardenIcons.historyOutlined,
                ),
                title: Text(s.smAutomaticBackupsOnThisPhone),
                subtitle: Text(
                  autoBackupUnlocked
                      ? _autoSubtitle
                      : s.smDailyAutomaticCreationIsPremiumManualEncrypted
                            .smArgs([
                              _autoBackups.isEmpty
                                  ? s.smPeriod
                                  : s.smPreviousCopiesHere,
                            ]),
                ),
                trailing: _autoBackups.isEmpty
                    ? (autoBackupUnlocked
                          ? null
                          : GardenIcon(
                              GardenIcons.lockOutline,
                              semanticLabel: s.smPremiumLock,
                            ))
                    : const GardenDirectionalIcon(
                        icon: GardenIcons.chevronRight,
                      ),
                onTap: _autoBackups.isNotEmpty
                    ? _showAutoBackups
                    : (autoBackupUnlocked
                          ? null
                          : () => showPaywall(
                              context,
                              PaywallTrigger.autoBackup,
                            )),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _restoreFromFile() async {
    final picked = await FilePicker.pickFiles(
      dialogTitle: s.smChooseBackupFile,
      withData: true,
    );
    if (picked == null || picked.files.isEmpty || !mounted) return;
    final file = picked.files.single;
    Uint8List? bytes = file.bytes;
    if (bytes == null && file.path != null) {
      try {
        bytes = await File(file.path!).readAsBytes();
      } catch (_) {
        bytes = null;
      }
    }
    if (bytes == null) {
      if (mounted) {
        _snack(context, s.smThisFileCouldNotBeReadTry);
      }
      return;
    }
    if (!mounted) return;

    String? password;
    if (BackupService.needsPassword(bytes)) {
      password = await _showEnterPasswordDialog(context);
      if (password == null || !mounted) return;
    }
    final PreparedRestore prepared;
    try {
      prepared = await _withBusy(
        context,
        s.smCheckingBackup,
        () => _service.prepareRestore(bytes!, password: password),
      );
    } on BackupException catch (e) {
      if (mounted) _snack(context, s.rmText(e.message));
      return;
    } catch (_) {
      if (mounted) {
        _snack(context, s.smThisBackupDidNotOpenTryOnce);
      }
      return;
    }
    if (!mounted) return;
    await _confirmAndRestore(prepared);
  }

  Future<void> _showAutoBackups() async {
    final entry = await showGardenChromeSheet<AutoBackupEntry>(
      context,
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: GardenSpace.s16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  GardenSpace.s20,
                  GardenSpace.s16,
                  GardenSpace.s20,
                  GardenSpace.s12,
                ),
                child: Text(
                  s.smChooseACopyToRestore,
                  style: context.garden.subtitleStyle(),
                ),
              ),
              for (final e in _autoBackups)
                ListTile(
                  minTileHeight: 56,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s20,
                    vertical: GardenSpace.s8,
                  ),
                  leading: const GardenRowLeading(
                    icon: GardenIcons.historyOutlined,
                  ),
                  title: Text(_formatDateTime(s, e.createdAt)),
                  onTap: () => Navigator.of(context).pop(e),
                ),
            ],
          ),
        ),
      ),
    );
    if (entry == null || !mounted) return;
    final PreparedRestore prepared;
    try {
      prepared = await _withBusy(context, s.smCheckingBackup, () async {
        final document = await _service.autoBackupManager.readAutoBackup(
          entry.file,
        );
        final validated = BackupService.validateBackupDocument(document);
        return PreparedRestore(
          preview: BackupService.previewForDocument(
            validated,
            isEncrypted: true,
            isLegacy: false,
            createdAt: entry.createdAt,
          ),
          document: validated,
        );
      });
    } on BackupException catch (e) {
      if (mounted) _snack(context, s.rmText(e.message));
      return;
    } catch (_) {
      if (mounted) {
        _snack(context, s.smThisAutomaticBackupDidNotOpenTry);
      }
      return;
    }
    if (!mounted) return;
    await _confirmAndRestore(prepared);
  }

  Future<void> _confirmAndRestore(PreparedRestore prepared) async {
    final preview = prepared.preview;
    final lines = <String>[
      if (preview.createdAt != null)
        s.smBackupDate.smArgs([_formatDateTime(s, preview.createdAt!)]),
      if (preview.isLegacy) s.smThisBackupIsFromAnOldApp,
      if (preview.counts.isEmpty)
        s.smThisBackupIsEmptyThereIsNothing
      else
        for (final e in preview.counts.entries)
          '• ${s.number(e.value)} ${s.rmText(e.key)}',
    ];
    final confirmed = await showGardenChromeDialog<bool>(
      context,
      title: s.smRestoreForSure,
      child: Text(
        s.smWithRestoreYourCurrentDataIsReplaced.smArgs([lines.join('\n')]),
      ),
      actions: [
        GardenButton(
          label: s.smNoIChangedMyMind,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GardenButton(
          label: s.smYesRestore,
          kind: GardenButtonKind.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    try {
      final result = await _withBusy(
        context,
        s.smRestoring,
        () => _service.restorePrepared(prepared),
      );
      await widget.onRestored();
      await _refresh();
      if (!mounted) return;
      _snack(
        context,
        result.snapshotFile != null
            ? s.smRestoreCompleteIAlsoKeptACopy
            : s.smRestoreComplete,
      );
    } on BackupException catch (e) {
      if (mounted) _snack(context, s.rmText(e.message));
    } catch (_) {
      if (mounted) {
        _snack(context, s.smRestoreFailedAndYourCurrentDataStayed);
      }
    }
  }
}

String _formatDateTime(AppStrings s, DateTime date) {
  final local = date.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return s.smAt2.smArgs([s.smDate(local), s.digits('$hh:$mm')]);
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), margin: gardenSnackBarMargin(context)),
  );
}

/// Runs [task] behind a non-dismissible progress dialog (the
/// password KDF takes a moment; the user must see that the app
/// is working, not frozen).
Future<T> _withBusy<T>(
  BuildContext context,
  String message,
  Future<T> Function() task,
) async {
  final s = _stringsOf(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  showGardenChromeDialog<void>(
    context,
    title: message,
    barrierDismissible: false,
    // May sit over a sheet: opaque chrome, no extra live blur.
    liveBlur: false,
    child: Row(
      children: [
        SizedBox(
          width: GardenSpace.s24,
          height: GardenSpace.s24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: GardenSpace.s16),
        Expanded(child: Text(s.smWaitAMomentIAmDoingIt)),
      ],
    ),
  );
  try {
    return await task();
  } finally {
    if (navigator.canPop()) navigator.pop();
  }
}

Future<String?> _showPasswordDialog(
  BuildContext context, {
  required bool isSetting,
}) {
  final s = _stringsOf(context);
  final formKey = GlobalKey<_PasswordFormState>();
  return showGardenChromeDialog<String>(
    context,
    title: isSetting ? s.smChooseTheBackupPassword : s.smBackupPassword,
    child: _PasswordForm(key: formKey, isSetting: isSetting),
    actions: [
      GardenButton(
        label: s.smNeverMind,
        kind: GardenButtonKind.ghost,
        // Same row as the 56 primary: identical height.
        height: GardenV6Tokens.ctaHeight,
        onPressed: () => Navigator.of(context).pop(),
      ),
      GardenButton(
        label: isSetting ? s.smContinue : s.smOpenIt,
        onPressed: () => formKey.currentState?.submit(),
      ),
    ],
  );
}

Future<String?> _showSetPasswordDialog(BuildContext context) =>
    _showPasswordDialog(context, isSetting: true);

Future<String?> _showEnterPasswordDialog(BuildContext context) =>
    _showPasswordDialog(context, isSetting: false);

/// Shared with the Google Drive backup card so the password
/// experience (and its no-recovery honesty) is identical.
Future<String?> showSetBackupPasswordDialog(BuildContext context) =>
    _showSetPasswordDialog(context);

Future<String?> showEnterBackupPasswordDialog(BuildContext context) =>
    _showEnterPasswordDialog(context);

class _PasswordForm extends ConsumerStatefulWidget {
  const _PasswordForm({super.key, required this.isSetting});

  final bool isSetting;

  @override
  ConsumerState<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<_PasswordForm> {
  AppStrings get s => ref.read(appStringsProvider);

  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _visible = false;
  var _error = '';

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void submit() {
    final password = _password.text;
    if (widget.isSetting) {
      if (password.length < 8) {
        setState(() => _error = s.smYourPasswordShouldBeAtLeastCharacters);
        return;
      }
      if (password != _confirm.text) {
        setState(() => _error = s.smTheTwoPasswordsDoNotMatchEnter);
        return;
      }
    } else if (password.isEmpty) {
      setState(() => _error = s.smEnterThisBackupSPassword);
      return;
    }
    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isSetting
              ? s.smThisPasswordIsTheBackupSLock
              : s.smEnterThisBackupSPasswordSoI,
        ),
        const SizedBox(height: GardenSpace.s16),
        TextField(
          controller: _password,
          obscureText: !_visible,
          autofocus: true,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: s.smPassword,
            suffixIcon: IconButton(
              icon: GardenIcon(
                _visible
                    ? GardenIcons.visibilityOffOutlined
                    : GardenIcons.visibilityOutlined,
              ),
              tooltip: _visible ? s.smHidePassword : s.smShowPassword,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => setState(() => _visible = !_visible),
            ),
          ),
          onSubmitted: (_) {
            if (!widget.isSetting) submit();
          },
        ),
        if (widget.isSetting) ...[
          const SizedBox(height: GardenSpace.s12),
          TextField(
            controller: _confirm,
            obscureText: !_visible,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: s.smRepeatPassword),
            onSubmitted: (_) => submit(),
          ),
        ],
        if (_error.isNotEmpty) ...[
          const SizedBox(height: GardenSpace.s8),
          Semantics(
            liveRegion: true,
            child: Text(
              _error,
              style: TextStyle(color: tokens.errorText, height: 1.8),
            ),
          ),
        ],
      ],
    );
  }
}
