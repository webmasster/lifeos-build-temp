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
import '../../core/time/jalali.dart';
import '../coach/garden_presentation.dart';
import '../../data/backup/auto_backup.dart';
import '../../data/database/app_database.dart';
import '../../data/database/backup_service.dart';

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

/// Full manual-export flow: choose password → save or share.
/// Returns true only when a file was actually saved/shared.
/// Used by [BackupSection] and by the delete-data dialog (which
/// keeps its Delete button disabled until this returns true).
Future<bool> runEncryptedBackupExport(
  BuildContext context,
  WidgetRef ref,
) async {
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
            title: const Text('ذخیره در فایل'),
            subtitle: const Text('خودت انتخاب می‌کنی کجا ذخیره بشه.'),
            onTap: () => Navigator.of(context).pop(_ExportAction.save),
          ),
          ListTile(
            minTileHeight: 56,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s20,
              vertical: GardenSpace.s8,
            ),
            leading: const GardenRowLeading(icon: GardenIcons.shareOutlined),
            title: const Text('اشتراک‌گذاری'),
            subtitle: const Text(
              'بفرستش برای خودت؛ مثلاً به پیام‌رسان یا ایمیلت.',
            ),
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
      'در حال ساخت پشتیبان رمزدار…',
      () => service.createEncryptedBackup(password),
    );
  } on BackupException catch (e) {
    if (context.mounted) _snack(context, e.message);
    return false;
  } catch (_) {
    if (context.mounted) {
      _snack(context, 'پشتیبان‌گیری نشد. یه بار دیگه تلاش کن.');
    }
    return false;
  }
  if (!context.mounted) return false;

  final fileName = BackupService.suggestedFileName();
  var done = false;
  try {
    if (action == _ExportAction.save) {
      final savedPath = await FilePicker.saveFile(
        dialogTitle: 'ذخیرهٔ پشتیبان',
        fileName: fileName,
        bytes: bytes,
      );
      done = savedPath != null;
      if (done && context.mounted) {
        _snack(
          context,
          'پشتیبان رمزدار ذخیره شد. رمزت رو یه جای امن نگه دار؛ '
          'بدون رمز هیچ‌کس نمی‌تونه بازش کنه.',
        );
      }
    } else {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);
      final result = await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/octet-stream')],
          subject: 'پشتیبان سیستم زندگی شخصی',
          text: 'فایل پشتیبان رمزدار سیستم زندگی شخصی',
        ),
      );
      done = result.status == ShareResultStatus.success;
      if (done && context.mounted) {
        _snack(
          context,
          'پشتیبان رمزدار فرستاده شد. رمزت رو یه جای امن نگه دار؛ '
          'بدون رمز هیچ‌کس نمی‌تونه بازش کنه.',
        );
      }
    }
  } catch (_) {
    if (context.mounted) {
      _snack(context, 'پشتیبان‌گیری نشد. یه بار دیگه تلاش کن.');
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
      return 'هر روز یه نسخهٔ خودکار روی همین گوشی نگه داشته '
          'می‌شه (۷ نسخهٔ آخر). هنوز نسخه‌ای ساخته نشده.';
    }
    final latest = _autoBackups.first.createdAt;
    return 'آخرین نسخهٔ خودکار: ${_formatDateTime(latest)} — '
        '${toPersianDigits(_autoBackups.length.toString())} نسخه '
        'روی همین گوشی نگه داشته شده.';
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when premium state changes (trial/purchase) so the
    // auto-backup tile unlocks without leaving settings.
    ref.watch(entitlementControllerProvider);
    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              GardenSpace.s16,
              GardenSpace.s16,
              GardenSpace.s16,
              GardenSpace.s4,
            ),
            child: GardenSectionHeader(
              title: 'پشتیبان‌گیری و بازیابی',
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
            title: const Text('ساخت پشتیبان رمزدار'),
            subtitle: const Text(
              'با رمزی که خودت انتخاب می‌کنی قفل می‌شه؛ ذخیره‌اش '
              'کن یا برای خودت بفرستش.',
            ),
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
            title: const Text('بازیابی از فایل پشتیبان'),
            subtitle: const Text(
              'فایل پشتیبان رو انتخاب کن؛ قبل از بازیابی نشونت '
              'می‌دم چی توشه.',
            ),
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
                title: const Text('پشتیبان‌های خودکار این گوشی'),
                subtitle: Text(
                  autoBackupUnlocked
                      ? _autoSubtitle
                      : 'ساخت روزانهٔ خودکار پریمیومه؛ پشتیبان '
                            'دستی رمزدار همیشه رایگانه'
                            '${_autoBackups.isEmpty ? '.' : ' و نسخه‌های قبلی‌ت همین‌جا قابل بازیابین.'}',
                ),
                trailing: _autoBackups.isEmpty
                    ? (autoBackupUnlocked
                          ? null
                          : const GardenIcon(
                              GardenIcons.lockOutline,
                              semanticLabel: 'قفل پریمیوم',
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
      dialogTitle: 'انتخاب فایل پشتیبان',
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
        _snack(context, 'این فایل خونده نشد. یه بار دیگه تلاش کن.');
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
        'در حال بررسی پشتیبان…',
        () => _service.prepareRestore(bytes!, password: password),
      );
    } on BackupException catch (e) {
      if (mounted) _snack(context, e.message);
      return;
    } catch (_) {
      if (mounted) {
        _snack(context, 'این پشتیبان باز نشد. یه بار دیگه تلاش کن.');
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
                  'یه نسخه رو برای بازیابی انتخاب کن:',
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
                  title: Text(_formatDateTime(e.createdAt)),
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
      prepared = await _withBusy(context, 'در حال بررسی پشتیبان…', () async {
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
      if (mounted) _snack(context, e.message);
      return;
    } catch (_) {
      if (mounted) {
        _snack(
          context,
          'این پشتیبان خودکار باز نشد. یه نسخهٔ دیگه رو امتحان کن.',
        );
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
        'تاریخ پشتیبان: ${_formatDateTime(preview.createdAt!)}',
      if (preview.isLegacy) 'این پشتیبان از نسخهٔ قدیمی برنامه‌ست و رمز نداره.',
      if (preview.counts.isEmpty)
        'این پشتیبان خالیه؛ چیزی برای بازیابی نداره.'
      else
        for (final e in preview.counts.entries)
          '• ${toPersianDigits(e.value.toString())} ${e.key}',
    ];
    final confirmed = await showGardenChromeDialog<bool>(
      context,
      title: 'بازیابی قطعی بشه؟',
      child: Text(
        '${lines.join('\n')}\n\n'
        'با بازیابی، اطلاعات فعلیت با اطلاعات این پشتیبان '
        'جایگزین می‌شه. قبلش خودم یه نسخه از وضعیت فعلی نگه '
        'می‌دارم تا اگه پشیمون شدی، بتونی برگردی.',
      ),
      actions: [
        GardenButton(
          label: 'نه، منصرف شدم',
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GardenButton(
          label: 'آره، بازیابی کن',
          kind: GardenButtonKind.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed != true || !mounted) return;
    try {
      final result = await _withBusy(
        context,
        'در حال بازیابی…',
        () => _service.restorePrepared(prepared),
      );
      await widget.onRestored();
      await _refresh();
      if (!mounted) return;
      _snack(
        context,
        result.snapshotFile != null
            ? 'بازیابی کامل شد. از وضعیت قبلی هم یه نسخه نگه داشتم.'
            : 'بازیابی کامل شد.',
      );
    } on BackupException catch (e) {
      if (mounted) _snack(context, e.message);
    } catch (_) {
      if (mounted) {
        _snack(
          context,
          'بازیابی نشد و اطلاعات فعلیت دست‌نخورده موند. '
          'یه بار دیگه تلاش کن.',
        );
      }
    }
  }
}

String _formatDateTime(DateTime date) {
  final local = date.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '${formatJalali(local)}، ساعت ${toPersianDigits('$hh:$mm')}';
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
  final navigator = Navigator.of(context, rootNavigator: true);
  showGardenChromeDialog<void>(
    context,
    title: message,
    barrierDismissible: false,
    // May sit over a sheet: opaque chrome, no extra live blur.
    liveBlur: false,
    child: const Row(
      children: [
        SizedBox(
          width: GardenSpace.s24,
          height: GardenSpace.s24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        SizedBox(width: GardenSpace.s16),
        Expanded(child: Text('یه لحظه صبر کن؛ دارم با دقت انجامش می‌دم.')),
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
  final formKey = GlobalKey<_PasswordFormState>();
  return showGardenChromeDialog<String>(
    context,
    title: isSetting ? 'رمز پشتیبان رو انتخاب کن' : 'رمز پشتیبان',
    child: _PasswordForm(key: formKey, isSetting: isSetting),
    actions: [
      GardenButton(
        label: 'بی‌خیال',
        kind: GardenButtonKind.ghost,
        // Same row as the 56 primary: identical height.
        height: GardenV6Tokens.ctaHeight,
        onPressed: () => Navigator.of(context).pop(),
      ),
      GardenButton(
        label: isSetting ? 'ادامه' : 'بازش کن',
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

class _PasswordForm extends StatefulWidget {
  const _PasswordForm({super.key, required this.isSetting});

  final bool isSetting;

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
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
        setState(() => _error = 'رمزت حداقل ۸ حرف باشه تا امن بمونه.');
        return;
      }
      if (password != _confirm.text) {
        setState(() => _error = 'دو تا رمز یکی نیستن. دوباره واردشون کن.');
        return;
      }
    } else if (password.isEmpty) {
      setState(() => _error = 'رمز این پشتیبان رو وارد کن.');
      return;
    }
    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.isSetting
              ? 'این رمز قفل پشتیبانه. جایی بنویسش و نگهش دار؛ '
                    'اگه یادت بره، هیچ راهی برای بازکردن این '
                    'پشتیبان نیست — حتی برای خود برنامه.'
              : 'رمز این پشتیبان رو وارد کن تا بازش کنم.',
        ),
        const SizedBox(height: GardenSpace.s16),
        TextField(
          controller: _password,
          obscureText: !_visible,
          autofocus: true,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: 'رمز',
            suffixIcon: IconButton(
              icon: GardenIcon(
                _visible
                    ? GardenIcons.visibilityOffOutlined
                    : GardenIcons.visibilityOutlined,
              ),
              tooltip: _visible ? 'پنهان‌کردن رمز' : 'دیدن رمز',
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
            decoration: const InputDecoration(labelText: 'تکرار رمز'),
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
