import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show BlackPillButton, MeshHero;
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../data/database/app_database.dart';
import '../coach/coach_controller.dart';
import '../coach/garden_presentation.dart';
import '../coach/specialists_controller.dart';
import '../coach/v6_lane_widgets.dart' show ClayAssets, ClayImage;
import '../profile/profile_repository.dart';
import 'personalization_widgets.dart';
import '../../core/design_system/garden_icons.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Applies personalization values (Track A2).
///
/// Name + wake/sleep go into the existing profile row — the same
/// row the coach controllers and `UserContextBuilder` already
/// read for daily capacity, replacing the 07:00/23:00 defaults
/// the moment a real profile exists. Module order goes to
/// [PersonalizationController]. Returns a Persian error message,
/// or null on success.
///
/// An empty [name] keeps the existing profile name (clearing the
/// field never erases it); with no profile yet it simply stays
/// unnamed, exactly like today. When nothing actually changed,
/// no profile row is written at all, so skipping personalization
/// leaves existing users byte-identical.
Future<String?> applyPersonalization({
  required AppDatabase db,
  required PersonalizationController controller,
  required String name,
  required TimeOfDay wake,
  required TimeOfDay sleep,
  required List<GardenModule> modules,

  /// Name-your-garden (workstream 5). Null = leave the stored
  /// name untouched (older callers); a string (even empty) is the
  /// user's explicit choice and is persisted as-is.
  String? gardenName,
  AppStrings s = const AppStrings(AppLanguage.fa),
}) async {
  if (wake.hour == sleep.hour && wake.minute == sleep.minute) {
    return s.smWakeAndSleepTimesCannotBeThe;
  }
  final repo = ProfileRepository(db);
  final existing = await repo.load();
  final trimmed = name.trim();
  final effectiveName = trimmed.isEmpty ? existing.displayName : trimmed;
  final changed =
      effectiveName != existing.displayName ||
      wake != existing.wakeTime ||
      sleep != existing.sleepTime;
  if (changed) {
    await repo.save(
      LocalProfile(
        id: existing.id,
        displayName: effectiveName,
        wakeTime: wake,
        sleepTime: sleep,
      ),
    );
  }
  await controller.setEnabledModules(modules);
  if (gardenName != null) await controller.setGardenName(gardenName);
  await controller.markDone();
  return null;
}

/// «شخصی‌سازی باغ» — edit name, wake/sleep and module selection
/// any time. Reached from settings (permanent entry + the
/// one-time prompt for existing users) and from hub empty states.
/// Existing users are never forced here; onboarding uses the
/// same fields inline instead of this page.
class PersonalizationPage extends ConsumerStatefulWidget {
  const PersonalizationPage({super.key});

  @override
  ConsumerState<PersonalizationPage> createState() =>
      _PersonalizationPageState();
}

class _PersonalizationPageState extends ConsumerState<PersonalizationPage> {
  AppStrings get s => ref.read(appStringsProvider);

  final _nameController = TextEditingController();
  final _gardenNameController = TextEditingController();
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _sleep = const TimeOfDay(hour: 23, minute: 0);
  List<GardenModule> _modules = GardenModule.defaultOrder;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gardenNameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // Stored module order must be in before the form seeds from
    // it, or a fast save could overwrite it with defaults.
    await ref.read(personalizationProvider.notifier).ensureLoaded();
    if (!mounted) return;
    final profile = await ProfileRepository(
      ref.read(appDatabaseProvider),
    ).load();
    if (!mounted) return;
    setState(() {
      _nameController.text = profile.displayName;
      _gardenNameController.text = ref.read(personalizationProvider).gardenName;
      _wake = profile.wakeTime;
      _sleep = profile.sleepTime;
      _modules = List.of(ref.read(personalizationProvider).enabledModules);
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await applyPersonalization(
      db: ref.read(appDatabaseProvider),
      controller: ref.read(personalizationProvider.notifier),
      name: _nameController.text,
      wake: _wake,
      sleep: _sleep,
      modules: _modules,
      gardenName: _gardenNameController.text,
      s: s,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    // Capacity inputs changed: let the coaches recompute from
    // the new wake/sleep instead of serving a stale snapshot.
    ref.invalidate(coachControllerProvider);
    ref.invalidate(specialistsControllerProvider);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(s.smYourGardenIsPersonalized)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(s.smPersonalizeGarden),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
      ),
      body: GardenPageBackground(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: tokens.primary))
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  GardenSpace.page,
                  GardenSpace.s16,
                  GardenSpace.page,
                  GardenSpace.s24,
                ),
                children: [
                  MeshHero(
                    eyebrow: s.smPersonalizeGarden,
                    trailing: ClayImage(
                      ClayAssets.sun,
                      size: 56,
                      semanticLabel: s.smDPersonalizationSun,
                    ),
                    value: s.smArrangeTheGardenYourWay,
                    label: s.smYourNameAndTimesHelpTheCoach,
                  ),
                  const SizedBox(height: GardenSpace.sectionGap),
                  GardenGlassSection(
                    child: NameTimesFields(
                      nameController: _nameController,
                      wake: _wake,
                      sleep: _sleep,
                      onWakeChanged: (t) => setState(() => _wake = t),
                      onSleepChanged: (t) => setState(() => _sleep = t),
                      enabled: !_saving,
                    ),
                  ),
                  SizedBox(height: tokens.cardGap),
                  GardenGlassSection(
                    child: GardenNameField(
                      controller: _gardenNameController,
                      enabled: !_saving,
                    ),
                  ),
                  SizedBox(height: tokens.cardGap),
                  GardenGlassSection(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.smWhichSectionsMatterMoreToYou,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.6,
                          ),
                        ),
                        SizedBox(height: tokens.spacingMd),
                        ModulePicker(
                          selected: _modules,
                          enabled: !_saving,
                          onChanged: (modules) =>
                              setState(() => _modules = modules),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null) ...[
                    SizedBox(height: tokens.spacingSm),
                    Text(
                      _error!,
                      style: textTheme.bodyMedium?.copyWith(
                        color: tokens.errorText,
                        height: 1.7,
                      ),
                    ),
                  ],
                  const SizedBox(height: GardenSpace.sectionGap),
                  BlackPillButton(
                    label: _saving ? s.smSaving : s.smSaveMyPlan,
                    icon: GardenIcons.checkRounded,
                    loading: _saving,
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
      ),
    );
  }
}
