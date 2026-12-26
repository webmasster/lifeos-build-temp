import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../../data/database/app_database.dart';
import '../achievements/achievements_page.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart';
import '../garden_growth/garden_growth_widgets.dart';
import '../onboarding/personalization_page.dart';
import 'avatar_crop_page.dart';
import 'google_account_section.dart';
import 'jalali_birthdate_picker.dart';
import 'profile_identity.dart';
import 'profile_repository.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// «ویرایش پروفایل» — the big-app edit profile (owner order
/// 2026-12-15).
///
/// Pattern (sources read 2026-12-15): Instagram = photo on
/// top (tap → take/choose/remove), name, bio with counter,
/// gender + birthday private below (help.instagram.com);
/// Spotify = display name + photo, Save at the end
/// (support.spotify.com); Google/YouTube = picture upload
/// with circular crop, name, birthday, gender as personal
/// info (support.google.com). Photo changes apply
/// immediately (Instagram behaviour); the text fields save
/// together with «ذخیره».
///
/// Below the identity fields, this app's own rows stay:
/// wake/sleep rhythm, garden name, the Google account group
/// (connected account + quiet sign-out — moved here from
/// the profile header, where it duplicated the identity),
/// and the garden level section. Everything persists
/// locally and rides the encrypted backup / silent sync
/// (see profile_identity.dart).
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, this.pickAvatarBytes});

  /// Test seam: replaces the platform image picker.
  /// Returns raw photo bytes, or null when cancelled.
  final Future<Uint8List?> Function(ImageSource source)? pickAvatarBytes;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  AppStrings get s => ref.read(appStringsProvider);

  late final ProfileRepository _repo;
  late final ProfileIdentityRepository _identityRepo;

  /// Cached load future: creating it in build re-queried the
  /// profile row on every rebuild.
  late Future<(LocalProfile, ProfileIdentity)> _loadFuture;

  @override
  void initState() {
    super.initState();
    final db = ref.read(appDatabaseProvider);
    _repo = ProfileRepository(db);
    _identityRepo = ProfileIdentityRepository(db);
    _loadFuture = _load();
  }

  Future<(LocalProfile, ProfileIdentity)> _load() async =>
      (await _repo.load(), await _identityRepo.load());

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        title: Text(s.smEditProfile),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
      ),
      body: GardenPageBackground(
        child: FutureBuilder<(LocalProfile, ProfileIdentity)>(
          future: _loadFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return GardenEmptyState(
                title: s.smProfileCouldNotBeRead,
                message: s.loadError,
                actionLabel: s.todayRetry,
                onAction: () => setState(() => _loadFuture = _load()),
              );
            }
            if (!snapshot.hasData) {
              return ListView(
                padding: tokens.pagePadding,
                children: const [GardenSkeleton(rows: 2)],
              );
            }
            final (profile, identity) = snapshot.data!;
            return _ProfileForm(
              initial: profile,
              initialIdentity: identity,
              onSave: _repo.save,
              pickAvatarBytes: widget.pickAvatarBytes,
            );
          },
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({
    required this.initial,
    required this.initialIdentity,
    required this.onSave,
    this.pickAvatarBytes,
  });

  final LocalProfile initial;
  final ProfileIdentity initialIdentity;
  final Future<void> Function(LocalProfile profile) onSave;
  final Future<Uint8List?> Function(ImageSource source)? pickAvatarBytes;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  AppStrings get s => ref.read(appStringsProvider);

  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late TimeOfDay _wake;
  late TimeOfDay _sleep;
  late JalaliBirthdate? _birthdate;
  late ProfileGender _gender;
  String? _error;
  bool _saving = false;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial.displayName);
    _bioController = TextEditingController(text: widget.initialIdentity.bio);
    _wake = widget.initial.wakeTime;
    _sleep = widget.initial.sleepTime;
    _birthdate = widget.initialIdentity.birthdate;
    _gender = widget.initialIdentity.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  /// VoiceOrTypeField has no maxLength; enforce the same caps
  /// the plain fields had, for typing and dictation alike
  /// (onChanged fires for both). Runes, matching the save
  /// check and the bio counter.
  void _enforceMaxLength(TextEditingController controller, int max) {
    final text = controller.text;
    if (text.runes.length <= max) return;
    final truncated = String.fromCharCodes(text.runes.take(max));
    controller.value = TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: truncated.length),
    );
  }

  Future<void> _pickTime({required bool isWake}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isWake ? _wake : _sleep,
    );
    if (picked != null) {
      setState(() {
        if (isWake) {
          _wake = picked;
        } else {
          _sleep = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final error = validateProfile(name, _wake, _sleep, s);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    if (name.runes.length > ProfileIdentity.maxNameLength) {
      setState(
        () => _error = s.smYourNameCanBeAtMostCharacters.smArgs([
          s.digits('${ProfileIdentity.maxNameLength}'),
        ]),
      );
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    await widget.onSave(
      LocalProfile(
        id: widget.initial.id,
        displayName: name,
        wakeTime: _wake,
        sleepTime: _sleep,
      ),
    );
    // Preserve the avatar exactly as it stands now (photo
    // changes apply immediately, outside this form save).
    final current = ref.read(profileIdentityProvider);
    await ref
        .read(profileIdentityProvider.notifier)
        .save(
          current.copyWith(
            bio: _bioController.text.trim(),
            birthdate: _birthdate,
            clearBirthdate: _birthdate == null,
            gender: _gender,
          ),
        );
    ref.invalidate(localProfileProvider);
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.smSavedMessage)));
  }

  Future<Uint8List?> _pickBytes(ImageSource source) async {
    if (widget.pickAvatarBytes != null) {
      return widget.pickAvatarBytes!(source);
    }
    final picked = await ImagePicker().pickImage(
      source: source,
      // The crop page re-encodes at 512; a 1600px source is
      // plenty and keeps big camera files light.
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 92,
    );
    return picked?.readAsBytes();
  }

  Future<void> _changePhoto(ImageSource source) async {
    if (_pickingPhoto) return;
    setState(() => _pickingPhoto = true);
    try {
      final bytes = await _pickBytes(source);
      if (!mounted || bytes == null) return;
      final jpeg = await Navigator.of(context).push<Uint8List?>(
        MaterialPageRoute(
          builder: (context) => AvatarCropPage(sourceBytes: bytes),
        ),
      );
      if (!mounted || jpeg == null) return;
      final current = ref.read(profileIdentityProvider);
      await ref
          .read(profileIdentityProvider.notifier)
          .save(current.copyWith(avatarJpegBytes: jpeg));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.smYourProfilePhotoChanged)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.smPhotoWasNotSelectedTryAgain)));
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    final current = ref.read(profileIdentityProvider);
    await ref
        .read(profileIdentityProvider.notifier)
        .save(current.copyWith(clearAvatar: true));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.smYourProfilePhotoWasDeleted)));
  }

  Future<void> _showPhotoSheet(bool hasCustomAvatar) async {
    final tokens = context.garden;
    final action = await showGardenChromeSheet<String>(
      context,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingLg,
          tokens.pageMargin,
          tokens.spacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.smProfilePhoto,
              style: tokens.titleStyle().copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
            SizedBox(height: tokens.spacingMd),
            _SheetRow(
              icon: GardenIcons.faceOutlined,
              title: s.smTakeAPhoto,
              onTap: () => Navigator.of(context).pop('camera'),
            ),
            _SheetRow(
              icon: GardenIcons.addCircleOutlined,
              title: s.smChooseFromGallery,
              onTap: () => Navigator.of(context).pop('gallery'),
            ),
            if (hasCustomAvatar)
              _SheetRow(
                icon: GardenIcons.deleteOutlined,
                title: s.smDeleteCurrentPhoto,
                destructive: true,
                onTap: () => Navigator.of(context).pop('remove'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'camera':
        await _changePhoto(ImageSource.camera);
      case 'gallery':
        await _changePhoto(ImageSource.gallery);
      case 'remove':
        await _removePhoto();
    }
  }

  Future<void> _pickBirthdate() async {
    final result = await showJalaliBirthdatePicker(
      context,
      initial: _birthdate,
    );
    if (!mounted || result == null) return;
    setState(() {
      _birthdate = result is JalaliBirthdate ? result : null;
    });
  }

  Future<void> _pickGender() async {
    final tokens = context.garden;
    final picked = await showGardenChromeSheet<ProfileGender>(
      context,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingLg,
          tokens.pageMargin,
          tokens.spacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.smGender,
              style: tokens.titleStyle().copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                height: 1.5,
              ),
            ),
            SizedBox(height: tokens.spacingXs),
            Text(
              s.smOptionalAndOnlyYouSeeIt,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingMd),
            for (final gender in [
              ProfileGender.female,
              ProfileGender.male,
              ProfileGender.preferNotToSay,
              ProfileGender.unspecified,
            ])
              _SheetRow(
                icon: GardenIcons.personOutlined,
                title: gender == ProfileGender.unspecified
                    ? s.smDonTSave
                    : gender.labelFor(s),
                selected: gender == _gender,
                onTap: () => Navigator.of(context).pop(gender),
              ),
          ],
        ),
      ),
    );
    if (!mounted || picked == null) return;
    setState(() => _gender = picked);
  }

  Widget _groupLabel(String label) {
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.only(
        top: tokens.sectionGap,
        bottom: tokens.sectionHeaderGap,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: tokens.mutedText,
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _valueRow({
    required GardenIconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    final tokens = context.garden;
    return ListTile(
      minTileHeight: 56,
      contentPadding: EdgeInsets.symmetric(horizontal: tokens.spacingLg),
      leading: GardenRowLeading(icon: icon),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: tokens.subtitleStyle()),
          SizedBox(width: tokens.spacingXs),
          const GardenDirectionalIcon(icon: GardenIcons.chevronRight),
        ],
      ),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final tokens = context.garden;
    final identity = ref.watch(profileIdentityProvider);
    final bioLength = _bioController.text.runes.length;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.pageMargin,
        tokens.spacingLg,
        tokens.pageMargin,
        tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        // Photo first, centred, tap to change — the
        // Instagram/Google edit-profile opening.
        GardenEntrance(
          child: Column(
            children: [
              Semantics(
                button: true,
                label: s.smChangeProfilePhoto,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _pickingPhoto
                      ? null
                      : () => _showPhotoSheet(identity.hasCustomAvatar),
                  child: Stack(
                    children: [
                      const ProfileAvatar(size: 104),
                      PositionedDirectional(
                        end: 0,
                        bottom: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tokens.primary,
                            border: Border.all(
                              color: tokens.surface,
                              width: 2.5,
                            ),
                          ),
                          child: GardenIcon(
                            GardenIcons.editOutlined,
                            size: 17,
                            color: tokens.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              TextButton(
                onPressed: _pickingPhoto
                    ? null
                    : () => _showPhotoSheet(identity.hasCustomAvatar),
                child: Text(
                  identity.hasCustomAvatar
                      ? s.smChangeProfilePhoto
                      : s.smSetYourProfilePhoto,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spacingLg),
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VoiceOrTypeField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: s.smDisplayName,
                  hintText: s.smDisplayNameHint,
                  prefixIcon: GardenIcon(GardenIcons.personOutline),
                  counterText: '',
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => _enforceMaxLength(
                  _nameController,
                  ProfileIdentity.maxNameLength,
                ),
              ),
              SizedBox(height: tokens.spacingLg),
              VoiceOrTypeField(
                controller: _bioController,
                maxLines: 3,
                minLines: 2,
                decoration: InputDecoration(
                  labelText: s.smBio,
                  hintText: s.smASentenceAboutYourself,
                  alignLabelWithHint: true,
                  counterText: s.smOf.smArgs([
                    s.digits('$bioLength'),
                    s.digits('${ProfileIdentity.maxBioLength}'),
                  ]),
                ),
                onChanged: (_) {
                  _enforceMaxLength(
                    _bioController,
                    ProfileIdentity.maxBioLength,
                  );
                  setState(() {});
                },
              ),
            ],
          ),
        ),
        _groupLabel(s.smPersonalInformation),
        GardenGlassSection(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _valueRow(
                icon: GardenIcons.calendarMonthOutlined,
                title: s.smBirthDate,
                value: _birthdate?.labelFor(s) ?? s.notRecorded,
                onTap: _pickBirthdate,
              ),
              _valueRow(
                icon: GardenIcons.personOutlined,
                title: s.smGender,
                value: _gender.labelFor(s),
                onTap: _pickGender,
              ),
            ],
          ),
        ),
        _groupLabel(s.smYourDayRhythm),
        GardenGlassSection(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                minTileHeight: 56,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: tokens.spacingLg,
                ),
                leading: const ClayImage(ClayAssets.sun, size: 44),
                title: Text(s.smWakeTime),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatTimeOfDay(_wake.hour, _wake.minute),
                      style: tokens.subtitleStyle(),
                    ),
                    SizedBox(width: tokens.spacingXs),
                    const GardenDirectionalIcon(icon: GardenIcons.chevronRight),
                  ],
                ),
                onTap: () => _pickTime(isWake: true),
              ),
              ListTile(
                minTileHeight: 56,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: tokens.spacingLg,
                ),
                leading: const ClayImage(ClayAssets.sleepMoon, size: 44),
                title: Text(s.smSleepTime),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formatTimeOfDay(_sleep.hour, _sleep.minute),
                      style: tokens.subtitleStyle(),
                    ),
                    SizedBox(width: tokens.spacingXs),
                    const GardenDirectionalIcon(icon: GardenIcons.chevronRight),
                  ],
                ),
                onTap: () => _pickTime(isWake: false),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          SizedBox(height: tokens.spacingSm),
          Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.errorText,
                height: 1.7,
              ),
            ),
          ),
        ],
        SizedBox(height: tokens.spacingXl),
        GardenPrimaryAction(
          icon: GardenIcons.checkRounded,
          label: _saving ? s.smSaving : s.smSave,
          onPressed: _saving ? null : _save,
        ),
        _groupLabel(s.yourGardenPrefix),
        const _GardenNameTile(),
        SizedBox(height: tokens.cardGap),
        // Garden level + badges (free for everyone; derived
        // from real actions — see garden_growth/garden_xp.dart).
        const GardenLevelProfileSection(),
        SizedBox(height: tokens.cardGap),
        const AchievementsEntryCard(),
        _groupLabel(s.smAccount),
        const GoogleAccountRows(),
      ],
    );
  }
}

/// One quiet row inside a bottom sheet (photo / gender).
class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.destructive = false,
    this.selected = false,
  });

  final GardenIconData icon;
  final String title;
  final VoidCallback onTap;
  final bool destructive;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final color = destructive ? tokens.errorText : tokens.onSurface;
    return ListTile(
      minTileHeight: 56,
      contentPadding: EdgeInsets.zero,
      leading: GardenRowLeading(
        icon: icon,
        color: destructive ? tokens.errorText : null,
      ),
      title: Text(title, style: TextStyle(color: color)),
      trailing: selected
          ? GardenIcon(GardenIcons.checkRounded, color: tokens.primary)
          : null,
      onTap: onTap,
    );
  }
}

/// Name-your-garden in the profile (workstream 5): shows the
/// garden's name and opens «شخصی‌سازی باغ» to set/change it.
class _GardenNameTile extends ConsumerWidget {
  const _GardenNameTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final gardenName = ref.watch(personalizationProvider).gardenName.trim();
    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: ListTile(
        minTileHeight: 56,
        contentPadding: const EdgeInsets.symmetric(horizontal: GardenSpace.s16),
        leading: const ClayImage(ClayAssets.sproutPot, size: 44),
        title: Text(s.smYourGardenName),
        subtitle: Text(gardenName.isEmpty ? s.smNoNameYet : gardenName),
        trailing: const GardenDirectionalIcon(icon: GardenIcons.chevronRight),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const PersonalizationPage(),
          ),
        ),
      ),
    );
  }
}
