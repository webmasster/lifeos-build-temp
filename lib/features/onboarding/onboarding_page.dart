import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart'
    show
        AnimatedGardenIcon,
        BlackPillButton,
        GardenIconMoment,
        GardenLiquidSurface,
        GardenMaterialLevel,
        GardenPillTag,
        GardenPressable,
        GardenV6Tokens,
        GradientProgressBar;
import '../../core/time/jalali.dart' show toPersianDigits;
import '../coach/garden_presentation.dart' show GardenEntrance;
import '../coach/v6_lane_widgets.dart';
import '../../core/notifications/notification_policy.dart'
    show QuietHours, shouldOfferPriming;
import '../../core/notifications/notification_priming.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../data/database/app_database.dart' show appDatabaseProvider;
import '../coach/coach_controller.dart' show coachControllerProvider;
import '../coach/specialists_controller.dart'
    show specialistsControllerProvider;
import '../habits/habits_controller.dart' show habitsControllerProvider;
import '../tasks/tasks_controller.dart'
    show notificationServiceProvider, tasksControllerProvider;
import 'personalization_page.dart' show applyPersonalization;
import 'personalization_widgets.dart';
import '../../core/design_system/garden_icons.dart';

/// First-run onboarding, «باغ زنده» v3 Liquid Glass: six screens
/// — the garden, habits as plants, focus, name/wake/sleep,
/// module selection, and finally planting the user's first
/// seed. The two personalization screens are skippable with
/// sane defaults (no name, ۰۷:۰۰/۲۳:۰۰, every module on). With
/// defaults accepted by tapping «بعدی», first seed is five taps
/// away: well under a minute.
///
/// The last screen creates a real first task or habit in-flow
/// through the existing controllers (presentation-layer call
/// only), so the garden is born with something alive in it.
/// Skipping is always available and honest: it finishes without
/// creating anything. The `onboarding_seen` gate semantics live
/// in `onboarding_gate.dart` and are unchanged.
///
/// Artwork: the v3 3D clay plant/pot set
/// (`assets/images/garden/plant_stage_*.webp`, `empty_pot.webp`;
/// see V3-ASSETS.md) shown large over a soft ground shadow —
/// the pot baseline is normalised across the set, so growth
/// reads as the plant growing. Leila hero titles, strict
/// GardenSpace grid (page 20, section 28), one glassProminent
/// action per screen, fake content glass only: zero live blur.
/// Every image carries an errorBuilder fallback — a code-drawn
/// garden scene — so the flow never shows a broken-image box.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onFinished,
    this.onPlantSeed,
    this.onSavePersonalization,
  });

  /// Called when the user finishes or skips; the gate marks the
  /// flag and shows the app.
  final VoidCallback onFinished;

  /// Test/preview seam for the first-seed creation. When null
  /// (production), the seed is created through
  /// [tasksControllerProvider] / [habitsControllerProvider].
  final Future<void> Function({required String title, required bool isHabit})?
  onPlantSeed;

  /// Test/preview seam for personalization persistence. When
  /// null (production), values go through [applyPersonalization]
  /// (profile row for name/times — feeding coach capacity — and
  /// [personalizationProvider] for module order).
  final Future<void> Function({
    required String name,
    required TimeOfDay wake,
    required TimeOfDay sleep,
    required List<GardenModule> modules,
  })?
  onSavePersonalization;

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _PageSpec {
  const _PageSpec({
    required this.asset,
    required this.clayAsset,
    required this.moment,
    required this.tag,
    required this.title,
    required this.body,
    required this.artLabel,
  });

  final String asset;

  /// v6 clay companion beside the 3D plant on the mesh panel.
  final String clayAsset;

  /// v6 animated-icon moment played when the screen arrives.
  final GardenIconMoment moment;
  final String tag;
  final String title;
  final String body;
  final String artLabel;
}

const _pages = <_PageSpec>[
  _PageSpec(
    asset: 'assets/images/garden/plant_stage_5.webp',
    clayAsset: ClayAssets.flower,
    moment: GardenIconMoment.badge,
    tag: 'باغ زنده',
    // One line at 390dp — no orphan «می‌شود» on its own row.
    title: 'باغت از همین‌جا شروع می‌شه',
    body: 'کارها و عادت‌هات کنار هم رشد می‌کنن؛ همه روی گوشی خودت.',
    artLabel: 'گیاه سه‌بعدی گل‌داده در گلدان سفالی',
  ),
  _PageSpec(
    asset: 'assets/images/garden/plant_stage_2.webp',
    clayAsset: ClayAssets.waterDrop,
    moment: GardenIconMoment.watering,
    tag: 'عادت‌ها',
    title: 'هر عادت، یک گیاه',
    body: 'انجامش بدی، آبیاری می‌شه. یه روز نشد؟ فقط تشنه می‌مونه، نمی‌میره.',
    artLabel: 'جوانهٔ سه‌بعدی با دو برگ در گلدان سفالی',
  ),
  _PageSpec(
    asset: 'assets/images/garden/plant_stage_4.webp',
    clayAsset: ClayAssets.lotus,
    moment: GardenIconMoment.focus,
    tag: 'تمرکز',
    title: 'تمرکز، مثل گوشه‌ای آرام از جنگل',
    body: 'یه لمس، باغ ساکت می‌شه تا کارت تموم بشه.',
    artLabel: 'گیاه سه‌بعدی پربرگ و آرام در گلدان سفالی',
  ),
  _PageSpec(
    asset: 'assets/images/garden/plant_stage_3.webp',
    clayAsset: ClayAssets.sun,
    moment: GardenIconMoment.theme,
    tag: 'شخصی‌سازی',
    title: 'باغ رو به اسم خودت کن',
    body: 'اختیاریه؛ بعداً از تنظیمات هم می‌تونی عوضش کنی.',
    artLabel: 'نهال سه‌بعدی در گلدان سفالی',
  ),
  _PageSpec(
    asset: 'assets/images/garden/plant_stage_5.webp',
    clayAsset: ClayAssets.leaf,
    moment: GardenIconMoment.morph,
    tag: 'شخصی‌سازی',
    title: 'کدوم بخش‌ها برات مهم‌ترن؟',
    body: 'خاموش‌ها پنهان می‌شن، حذف نه؛ هر وقت خواستی برمی‌گردن.',
    artLabel: 'گیاه سه‌بعدی گل‌داده در گلدان سفالی',
  ),
  _PageSpec(
    asset: 'assets/images/garden/empty_pot.webp',
    clayAsset: ClayAssets.sproutPot,
    moment: GardenIconMoment.check,
    tag: 'اولین دانه',
    title: 'اولین دانه‌ت رو بکار',
    body: 'یه کار کوچیک یا یه عادت ساده؛ اسمش رو بنویس.',
    artLabel: 'گلدان سفالی خالی با خاک و تابلوی چوبی، آمادهٔ کاشتن دانه',
  ),
];

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  final _seedController = TextEditingController();
  final _nameController = TextEditingController();
  final _gardenNameController = TextEditingController();
  int _step = 0;
  bool _seedIsHabit = true;
  bool _planting = false;
  bool _planted = false;
  String? _seedError;
  bool _requestingPermission = false;
  bool? _permissionGranted;

  // Priming (workstream 5): offered once here; «فعلاً نه» or a
  // previous offer means never again automatically.
  bool _primingSeen = false;
  bool _primingDeclined = false;

  // Personalization (steps 3–4), defaults = today's behaviour.
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _sleep = const TimeOfDay(hour: 23, minute: 0);
  List<GardenModule> _modules = GardenModule.defaultOrder;
  bool _personalizationSaved = false;
  String? _personalizationError;

  bool get _isLast => _step == _pages.length - 1;

  @override
  void initState() {
    super.initState();
    // Editing after a save (back from the seed step) must save
    // again on the way forward.
    _nameController.addListener(() => _personalizationSaved = false);
    _gardenNameController.addListener(() => _personalizationSaved = false);
    // Direct read without the store's 2s timeout race: a pending
    // timeout timer outlives short onboarding sessions (and widget
    // tests). Unreadable prefs still mean "seen" — never nag on a
    // guess; a hung read simply leaves the one-time card armed.
    SharedPreferences.getInstance()
        .then((prefs) {
          final seen = prefs.getBool(NotificationPrimingStore.seenKey) ?? false;
          if (mounted && seen) setState(() => _primingSeen = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _primingSeen = true);
        });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _seedController.dispose();
    _nameController.dispose();
    _gardenNameController.dispose();
    super.dispose();
  }

  /// Persists personalization best-effort: a save failure must
  /// never block the first seed or entering the garden — the
  /// settings entry («شخصی‌سازی باغ») can redo it, and the
  /// one-time prompt stays armed because markDone only runs on
  /// success inside [applyPersonalization].
  Future<void> _savePersonalization() async {
    if (_personalizationSaved) return;
    try {
      final save = widget.onSavePersonalization;
      if (save != null) {
        await save(
          name: _nameController.text,
          wake: _wake,
          sleep: _sleep,
          modules: _modules,
        );
      } else {
        final error = await applyPersonalization(
          db: ref.read(appDatabaseProvider),
          controller: ref.read(personalizationProvider.notifier),
          name: _nameController.text,
          wake: _wake,
          sleep: _sleep,
          modules: _modules,
        );
        if (error != null) return;
        ref.invalidate(coachControllerProvider);
        ref.invalidate(specialistsControllerProvider);
      }
      _personalizationSaved = true;
    } catch (_) {
      // Best-effort only; see doc above.
    }
    // Garden name persists through the personalization controller
    // (SharedPreferences), independently of the profile seam.
    // Fire-and-forget: a slow preferences write must never block
    // onboarding navigation (best-effort; editable in settings).
    // Skipped when there is nothing to write (unnamed garden and
    // no previously stored name to clear) so the controller's
    // bounded-write timeout never outlives the flow.
    final gardenName = _gardenNameController.text.trim();
    if (gardenName.isNotEmpty ||
        ref.read(personalizationProvider).hasGardenName) {
      unawaited(
        ref
            .read(personalizationProvider.notifier)
            .setGardenName(gardenName)
            .catchError((_) {}),
      );
    }
  }

  /// Finish/skip: if the user reached the personalization steps,
  /// keep what they entered; skipping from the intro screens
  /// saves nothing and leaves defaults + the settings prompt.
  Future<void> _finish() async {
    if (_step >= 3) await _savePersonalization();
    if (mounted) widget.onFinished();
  }

  /// «بعدی»: validates the times step, and saves personalization
  /// when leaving the modules step so it survives even if the
  /// app is killed on the seed screen.
  Future<void> _next() async {
    if (_step == 3 &&
        _wake.hour == _sleep.hour &&
        _wake.minute == _sleep.minute) {
      setState(
        () =>
            _personalizationError = 'ساعت بیداری و خواب نمی‌توانند یکی باشند.',
      );
      return;
    }
    setState(() => _personalizationError = null);
    if (_step == 4) await _savePersonalization();
    if (mounted) _goTo(_step + 1);
  }

  /// Skips one personalization step, resetting it to defaults.
  Future<void> _skipPersonalizationStep() async {
    setState(() {
      _personalizationError = null;
      if (_step == 3) {
        _nameController.clear();
        _gardenNameController.clear();
        _wake = const TimeOfDay(hour: 7, minute: 0);
        _sleep = const TimeOfDay(hour: 23, minute: 0);
      } else if (_step == 4) {
        _modules = GardenModule.defaultOrder;
      }
    });
    await _next();
  }

  void _goTo(int step) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _pageController.jumpToPage(step);
    } else {
      _pageController.animateToPage(
        step,
        duration: context.garden.motionBase,
        curve: context.garden.motionCurve,
      );
    }
  }

  /// «فعال کن» on the priming card: the ONLY onboarding path to
  /// the system permission dialog.
  Future<void> _requestPermission() async {
    setState(() => _requestingPermission = true);
    await const NotificationPrimingStore().markSeen();
    if (mounted) setState(() => _primingSeen = true);
    final service = ref.read(notificationServiceProvider);
    var granted = false;
    if (service is LocalNotificationService) {
      granted = await service.ensureReminderPermissions();
    }
    if (!mounted) return;
    setState(() {
      _requestingPermission = false;
      _permissionGranted = granted;
    });
  }

  /// «فعلاً نه»: respectful, final for automatic prompts.
  Future<void> _declinePriming() async {
    await const NotificationPrimingStore().markSeen();
    if (!mounted) return;
    setState(() {
      _primingSeen = true;
      _primingDeclined = true;
    });
  }

  Future<void> _plantSeed() async {
    final title = _seedController.text.trim();
    if (title.isEmpty) {
      setState(
        () => _seedError = _seedIsHabit
            ? 'اول اسم عادتت را بنویس تا بکاریمش.'
            : 'اول اسم کارت را بنویس تا بکاریمش.',
      );
      return;
    }
    setState(() {
      _planting = true;
      _seedError = null;
    });
    try {
      final plant = widget.onPlantSeed;
      if (plant != null) {
        await plant(title: title, isHabit: _seedIsHabit);
      } else if (_seedIsHabit) {
        await ref
            .read(habitsControllerProvider.notifier)
            .createHabit(title: title);
      } else {
        await ref
            .read(tasksControllerProvider.notifier)
            .createTask(title: title);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _planting = false;
        _seedError =
            'کاشتن دانه نشد؛ یک بار دیگر تلاش کن، یا بدون دانه شروع کن '
            'و بعداً از داخل باغ بکارش.';
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _planting = false;
      _planted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Scaffold(
      backgroundColor: tokens.background,
      body: DecoratedBox(
        // Living backdrop: a soft forest-to-mist wash. No live
        // blur anywhere on this screen; the hero card carries
        // the depth.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: tokens.pageGradientColors,
          ),
        ),
        child: SafeArea(
          child: _planted ? _successView(tokens) : _flowView(tokens),
        ),
      ),
    );
  }

  /// Quiet text on the gradient backdrop. Light mode needs
  /// forest 800: pine/muted on the sage end of the gradient
  /// fall below 4.5:1.
  Color _quiet(GardenTokens tokens) =>
      tokens.isDark ? tokens.sage200 : tokens.forest800;

  Widget _flowView(GardenTokens tokens) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s8,
            GardenSpace.page,
            0,
          ),
          child: Row(
            // Step label, progress line and «رد کردن» share one
            // aligned header row on the page grid: the line's
            // ends and the skip target line up with the content
            // column below.
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرحلهٔ ${toPersianDigits('${_step + 1}')} از '
                      '${toPersianDigits('${_pages.length}')}',
                      style: tokens
                          .labelStyle(color: _quiet(tokens))
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: GardenSpace.s8),
                    GradientProgressBar(
                      value: (_step + 1) / _pages.length,
                      semanticLabel:
                          'صفحهٔ ${toPersianDigits('${_step + 1}')} از '
                          '${toPersianDigits('${_pages.length}')}',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: GardenSpace.s16),
              TextButton(
                onPressed: _planting ? null : _finish,
                style: TextButton.styleFrom(
                  foregroundColor: _quiet(tokens),
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s12,
                  ),
                  textStyle: tokens
                      .bodyStyle(color: _quiet(tokens))
                      .copyWith(fontWeight: FontWeight.w700),
                ),
                child: const Text('رد کردن'),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (i) => setState(() => _step = i),
            itemBuilder: (context, i) => _pageView(tokens, i),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s12,
            GardenSpace.page,
            GardenSpace.s16,
          ),
          child: Column(
            children: [
              // Back and next share one height (56) and one
              // baseline; the primary is the screen's single
              // glassProminent, back stays neutral content glass.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_step > 0) ...[
                      Expanded(
                        child: _GlassQuietAction(
                          label: 'قبلی',
                          onPressed: _planting ? null : () => _goTo(_step - 1),
                        ),
                      ),
                      const SizedBox(width: GardenSpace.s16),
                    ],
                    Expanded(
                      flex: 2,
                      child: !_isLast
                          ? _GlassPrimaryAction(
                              label: 'بعدی',
                              icon: GardenIcons.arrowBackRounded,
                              onPressed: _next,
                            )
                          : _GlassPrimaryAction(
                              label: _planting ? 'در حال کاشتن…' : 'کاشتن دانه',
                              icon: GardenIcons.ecoOutlined,
                              onPressed: _planting ? null : _plantSeed,
                            ),
                    ),
                  ],
                ),
              ),
              if (_step == 3 || _step == 4) ...[
                const SizedBox(height: GardenSpace.s4),
                TextButton(
                  onPressed: _planting ? null : _skipPersonalizationStep,
                  style: TextButton.styleFrom(
                    foregroundColor: _quiet(tokens),
                    minimumSize: const Size(48, 48),
                    textStyle: tokens.bodySmallStyle(color: _quiet(tokens)),
                  ),
                  child: const Text('رد کردن این مرحله'),
                ),
              ],
              if (_isLast) ...[
                const SizedBox(height: GardenSpace.s4),
                TextButton(
                  onPressed: _planting ? null : _finish,
                  style: TextButton.styleFrom(
                    foregroundColor: _quiet(tokens),
                    minimumSize: const Size(48, 48),
                    textStyle: tokens.bodySmallStyle(color: _quiet(tokens)),
                  ),
                  child: const Text('فعلاً بدون دانه شروع می‌کنم'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _pageView(GardenTokens tokens, int i) {
    final spec = _pages[i];
    // Scrollable per page: at 200% text the hero + form scroll
    // instead of overflowing; nav stays pinned below.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        GardenSpace.page,
        GardenSpace.s16,
        GardenSpace.page,
        GardenSpace.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OnboardingHero(
            spec: spec,
            // Form screens get a shorter hero so the fields are
            // reachable without scrolling on a typical phone; the
            // seed screen keeps the empty pot large.
            artHeight: switch (i) {
              3 || 4 => 168,
              5 => 232,
              // Taller mesh panel on the story screens so the
              // copy sits near the CTA instead of a dead gap.
              _ => 372,
            },
            fallbackVariant: i,
          ),
          if (i == 2) ...[
            const SizedBox(height: GardenSpace.sectionGap),
            _permissionSection(tokens),
          ],
          if (i == 3) ...[
            const SizedBox(height: GardenSpace.sectionGap),
            NameTimesFields(
              nameController: _nameController,
              wake: _wake,
              sleep: _sleep,
              onWakeChanged: (t) => setState(() {
                _wake = t;
                _personalizationError = null;
                _personalizationSaved = false;
              }),
              onSleepChanged: (t) => setState(() {
                _sleep = t;
                _personalizationError = null;
                _personalizationSaved = false;
              }),
            ),
            if (_personalizationError != null) ...[
              const SizedBox(height: GardenSpace.s8),
              Semantics(
                liveRegion: true,
                child: Text(
                  _personalizationError!,
                  style: tokens
                      .bodySmallStyle(color: tokens.errorText)
                      .copyWith(height: 1.8),
                ),
              ),
            ],
            const SizedBox(height: GardenSpace.sectionGap),
            GardenNameField(
              controller: _gardenNameController,
              onChanged: (_) => _personalizationSaved = false,
            ),
          ],
          if (i == 4) ...[
            const SizedBox(height: GardenSpace.sectionGap),
            ModulePicker(
              selected: _modules,
              onChanged: (modules) => setState(() {
                _modules = modules;
                _personalizationSaved = false;
              }),
            ),
          ],
          if (i == _pages.length - 1) ...[
            const SizedBox(height: GardenSpace.sectionGap),
            _seedForm(tokens),
          ],
        ],
      ),
    );
  }

  /// Focus page: notification priming (workstream 5) — preview
  /// cards with the exact garden copy, the 2/day cap and quiet
  /// hours, «فعال کن» (system prompt) / «فعلاً نه» (never re-asked
  /// automatically). On platforms without the real service an
  /// honest note replaces the card instead of a dead control.
  Widget _permissionSection(GardenTokens tokens) {
    final service = ref.watch(notificationServiceProvider);
    TextStyle noteStyle() => TextStyle(
      fontFamily: tokens.bodyFontFamily,
      fontFamilyFallback: tokens.bodyFontFamilyFallback,
      fontSize: 14,
      height: 1.8,
      color: _quiet(tokens),
    );
    if (service is! LocalNotificationService) {
      return Text(
        'در این دستگاه اعلان سیستمی در دسترس نیست.',
        textAlign: TextAlign.center,
        style: noteStyle(),
      );
    }
    if (_permissionGranted != null) {
      return Text(
        _permissionGranted!
            ? 'یادآوری‌ها فعال شد؛ باغت سرِ وقت صدات می‌کنه.'
            : 'اشکالی نداره؛ هر وقت خواستی از تنظیمات ← قابلیت '
                  'اطمینان یادآورها فعالش کن.',
        textAlign: TextAlign.center,
        style: noteStyle(),
      );
    }
    if (_primingDeclined ||
        !shouldOfferPriming(
          primingSeen: _primingSeen,
          permissionGranted: false,
        )) {
      return Text(
        'یادآوری‌ها فعلاً خاموشن؛ هر وقت خواستی از تنظیمات ← '
        'قابلیت اطمینان یادآورها فعالشون کن.',
        textAlign: TextAlign.center,
        style: noteStyle(),
      );
    }
    return NotificationPrimingCard(
      onEnable: _requestPermission,
      onDecline: _declinePriming,
      busy: _requestingPermission,
      onDark: true,
      // Quiet hours preview follows the wake/sleep picked on the
      // next step once known; until then the 23:00–07:00 default
      // the scheduler itself falls back to.
      quietHours: QuietHours.fromWakeSleep(
        wakeTime:
            '${_wake.hour.toString().padLeft(2, '0')}:'
            '${_wake.minute.toString().padLeft(2, '0')}',
        sleepTime:
            '${_sleep.hour.toString().padLeft(2, '0')}:'
            '${_sleep.minute.toString().padLeft(2, '0')}',
      ),
      gardenName: ref.watch(personalizationProvider).gardenName,
    );
  }

  Widget _seedForm(GardenTokens tokens) {
    final suggestions = _seedIsHabit
        ? const [
            '۱۰ دقیقه پیاده‌روی',
            'خواندن ۵ صفحه کتاب',
            'یک لیوان آب صبحگاهی',
          ]
        : const ['مرتب‌کردن میز کار', 'نوشتن برنامهٔ فردا', 'تماس با یک دوست'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Equal-height kind cards on the 12dp card gap, even
        // when one label wraps at 200% text.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _SeedKindButton(
                  tokens: tokens,
                  label: 'یک عادت روزانه',
                  icon: GardenIcons.ecoOutlined,
                  selected: _seedIsHabit,
                  onTap: _planting
                      ? null
                      : () => setState(() {
                          _seedIsHabit = true;
                          _seedError = null;
                        }),
                ),
              ),
              const SizedBox(width: GardenSpace.cardGap),
              Expanded(
                child: _SeedKindButton(
                  tokens: tokens,
                  label: 'یک کار',
                  icon: GardenIcons.taskAltOutlined,
                  selected: !_seedIsHabit,
                  onTap: _planting
                      ? null
                      : () => setState(() {
                          _seedIsHabit = false;
                          _seedError = null;
                        }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        TextField(
          controller: _seedController,
          enabled: !_planting,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _plantSeed(),
          onChanged: (_) {
            if (_seedError != null) setState(() => _seedError = null);
          },
          style: TextStyle(
            fontFamily: tokens.bodyFontFamily,
            fontFamilyFallback: tokens.bodyFontFamilyFallback,
            fontSize: 16,
            color: tokens.onSurface,
          ),
          decoration: InputDecoration(
            labelText: _seedIsHabit ? 'اسم عادتت چیست؟' : 'اسم کارت چیست؟',
            hintText: _seedIsHabit
                ? 'مثلاً: ۱۰ دقیقه پیاده‌روی'
                : 'مثلاً: مرتب‌کردن میز کار',
            errorText: _seedError,
            errorStyle: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontFamilyFallback: tokens.bodyFontFamilyFallback,
              fontSize: 13,
              height: 1.7,
              color: tokens.errorText,
            ),
            labelStyle: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontFamilyFallback: tokens.bodyFontFamilyFallback,
              color: tokens.mutedText,
            ),
            hintStyle: TextStyle(
              fontFamily: tokens.bodyFontFamily,
              fontFamilyFallback: tokens.bodyFontFamilyFallback,
              color: tokens.mutedText,
            ),
            // Sunken well (material level 3): opaque, recessed,
            // never glass — text entry stays calm and legible.
            filled: true,
            fillColor: tokens.surfaceSunken,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s16,
            ),
            // Borderless sunken fill at rest (owner rule);
            // focus/error rings below are the only outlines.
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GardenRadius.input),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GardenRadius.input),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GardenRadius.input),
              borderSide: BorderSide(color: tokens.focusRing, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GardenRadius.input),
              borderSide: BorderSide(color: tokens.errorText),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(GardenRadius.input),
              borderSide: BorderSide(color: tokens.errorText, width: 2),
            ),
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        Wrap(
          spacing: GardenSpace.s8,
          runSpacing: GardenSpace.s8,
          children: [
            for (final s in suggestions)
              Semantics(
                button: true,
                label: 'پیشنهاد: $s',
                onTap: _planting
                    ? null
                    : () => setState(() {
                        _seedController.text = s;
                        _seedError = null;
                      }),
                child: ExcludeSemantics(
                  child: GardenPressable(
                    enabled: !_planting,
                    child: GardenLiquidSurface(
                      level: GardenMaterialLevel.content,
                      radius: BorderRadius.circular(GardenRadius.capsule),
                      shadowLevel: 0,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: _planting
                              ? null
                              : () => setState(() {
                                  _seedController.text = s;
                                  _seedError = null;
                                }),
                          borderRadius: BorderRadius.circular(
                            GardenRadius.capsule,
                          ),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            padding: const EdgeInsets.symmetric(
                              horizontal: GardenSpace.s16,
                              vertical: GardenSpace.s12,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              s,
                              style: tokens.labelStyle(color: tokens.onSurface),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _successView(GardenTokens tokens) {
    final title = _seedController.text.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        GardenSpace.page,
        GardenSpace.s32,
        GardenSpace.page,
        GardenSpace.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Signature first-seed moment: the 3D celebration
          // bloom large over its ground shadow, sprout in front
          // at the shared pot baseline. Reduce-motion collapses
          // the entrance to a static badge (GardenEntrance).
          GardenEntrance(
            child: Center(
              child: Semantics(
                image: true,
                label: 'جوانهٔ تازه کاشته‌شده در باغ تو، میان گل‌های جشن',
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 264,
                    height: 264,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          bottom: GardenSpace.s8,
                          child: _GroundShadow(width: 168, tokens: tokens),
                        ),
                        Image.asset(
                          'assets/images/garden/celebration_bloom.webp',
                          width: 264,
                          height: 264,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) =>
                              const SizedBox.shrink(),
                        ),
                        Positioned(
                          bottom: 0,
                          child: Image.asset(
                            'assets/images/garden/plant_stage_2.webp',
                            width: 152,
                            height: 152,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) => GardenIcon(
                              GardenIcons.eco,
                              size: 72,
                              color: tokens.isDark
                                  ? tokens.moss400
                                  : tokens.pine600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: GardenSpace.s16),
          const Center(
            child: GardenPillTag(
              label: 'روز ۱ باغ تو',
              icon: GardenIcons.wbSunnyOutlined,
            ),
          ),
          const SizedBox(height: GardenSpace.s16),
          Semantics(
            header: true,
            child: Text(
              _nameController.text.trim().isEmpty
                  ? 'دانه‌ات کاشته شد'
                  : 'دانه‌ات کاشته شد، ${_nameController.text.trim()}',
              textAlign: TextAlign.center,
              style: tokens.heroStyle(color: tokens.onBackground),
            ),
          ),
          const SizedBox(height: GardenSpace.s12),
          Text(
            _seedIsHabit
                ? '«$title» حالا اولین گیاه باغت است؛ هر روز آبیاری‌اش کن '
                      'تا رشدش را ببینی.'
                : '«$title» حالا در باغت است؛ وقتی انجامش دادی، '
                      'اولین برگش باز می‌شود.',
            textAlign: TextAlign.center,
            style: tokens
                .bodyStyle(color: _quiet(tokens))
                .copyWith(height: 1.9),
          ),
          const SizedBox(height: GardenSpace.s32),
          GardenEntrance(
            index: 2,
            child: _GlassPrimaryAction(
              label: 'ورود به باغم',
              icon: GardenIcons.ecoOutlined,
              onPressed: _finish,
            ),
          ),
        ],
      ),
    );
  }
}

class _SeedKindButton extends StatelessWidget {
  const _SeedKindButton({
    required this.tokens,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final GardenTokens tokens;
  final String label;
  final GardenIconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Selected = content glass with a primary wash + check disc;
    // unselected = sunken. The screen's one glassProminent stays
    // on «کاشتن دانه» (tint discipline), and state never relies
    // on colour alone.
    final radius = BorderRadius.circular(GardenRadius.input);
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GardenPressable(
          enabled: onTap != null,
          child: GardenLiquidSurface(
            level: selected
                ? GardenMaterialLevel.content
                : GardenMaterialLevel.sunken,
            radius: radius,
            tint: selected ? tokens.primary : null,
            shadowLevel: selected ? 1 : 0,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s12,
                    vertical: GardenSpace.s12,
                  ),
                  // No border hairline: selected reads via the
                  // liquid surface level/tint/shadow + check icon.
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GardenIcon(
                        selected ? GardenIcons.checkCircleRounded : icon,
                        size: GardenIcon.medium,
                        color: selected ? tokens.primary : tokens.mutedText,
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      Flexible(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: tokens
                              .bodyStyle(color: tokens.onSurface)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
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

/// Soft elliptical ground shadow under a 3D pot. The v3 assets
/// bake no shadow and share one pot baseline (y=600 of 640), so
/// the shadow sits at that baseline and the plant reads as
/// standing on the page, not floating in a card.
class _GroundShadow extends StatelessWidget {
  const _GroundShadow({required this.width, required this.tokens});

  final double width;
  final GardenTokens tokens;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: GardenSpace.s16,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(GardenRadius.capsule),
          gradient: RadialGradient(
            colors: [
              tokens.forest950.withValues(alpha: tokens.isDark ? 0.55 : 0.28),
              tokens.forest950.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

/// One onboarding screen's hero (v6): the 3D plant/pot large on
/// a mesh panel with its clay companion and an animated-icon
/// moment, then tag, hero title and body — start-aligned on the
/// page grid. Zero live blur; the mesh is painted.
class _OnboardingHero extends StatelessWidget {
  const _OnboardingHero({
    required this.spec,
    required this.artHeight,
    required this.fallbackVariant,
  });

  final _PageSpec spec;
  final double artHeight;
  final int fallbackVariant;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          image: true,
          label: spec.artLabel,
          child: ExcludeSemantics(
            child: V6MeshPanel(
              height: artHeight,
              padding: const EdgeInsets.all(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: 0,
                    child: _GroundShadow(
                      width: artHeight * 0.52,
                      tokens: tokens,
                    ),
                  ),
                  Center(
                    child: Image.asset(
                      spec.asset,
                      width: artHeight * 0.82,
                      height: artHeight * 0.82,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) => CustomPaint(
                        painter: _GardenFallbackPainter(
                          tokens,
                          variant: fallbackVariant,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 4,
                    end: 4,
                    child: ClayImage(spec.clayAsset, size: 76),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: GardenSpace.s20),
        Row(
          children: [
            AnimatedGardenIcon(
              icon: GardenIcons.ecoOutlined,
              filledIcon: GardenIcons.eco,
              active: true,
              moment: spec.moment,
              trigger: spec.tag,
              size: 26,
              color: tokens.successText,
            ),
            const SizedBox(width: GardenSpace.s8),
            Text(
              spec.tag,
              style: tokens
                  .captionStyle(color: tokens.mutedText)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: GardenSpace.s4),
        Semantics(
          header: true,
          child: Text(
            spec.title,
            style: tokens
                .titleStyle(color: tokens.onBackground)
                .copyWith(
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                  height: 1.55,
                ),
          ),
        ),
        const SizedBox(height: GardenSpace.s8),
        Text(
          spec.body,
          style: tokens
              .bodyStyle(
                color: tokens.isDark ? tokens.sage200 : tokens.forest800,
              )
              .copyWith(height: 1.85),
        ),
      ],
    );
  }
}

/// The screen's one black pill action (v6, 60dp). Disabled keeps
/// the same geometry at reduced opacity — honest, never fake.
class _GlassPrimaryAction extends StatelessWidget {
  const _GlassPrimaryAction({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenIconData? icon;

  @override
  Widget build(BuildContext context) {
    return BlackPillButton(label: label, icon: icon, onPressed: onPressed);
  }
}

/// Neutral companion action: quiet pill, same 56dp height as
/// [_GlassPrimaryAction] so paired rows align exactly. It
/// sits in the narrow half of the pair, so radius 20.
class _GlassQuietAction extends StatelessWidget {
  const _GlassQuietAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return V6QuietPillButton(
      label: label,
      radius: GardenV6Tokens.radiusButton,
      onPressed: onPressed,
    );
  }
}

/// Code-drawn fallback artwork, shown only if the generated
/// onboarding asset is missing. A small garden scene per page:
/// island of plants, watering drops, pond clearing, young tree.
/// Geometry is intrinsic illustration space (fractions of the
/// paint box); colours come only from [GardenTokens].
class _GardenFallbackPainter extends CustomPainter {
  const _GardenFallbackPainter(this.tokens, {required this.variant});

  final GardenTokens tokens;
  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Soft sun glow, top corner.
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.2),
      w * 0.16,
      Paint()..color = tokens.amber.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.2),
      w * 0.09,
      Paint()..color = tokens.amber,
    );

    // Island mound.
    final island = Path()
      ..moveTo(w * 0.08, h * 0.86)
      ..quadraticBezierTo(cx, h * 0.62, w * 0.92, h * 0.86)
      ..quadraticBezierTo(cx, h * 1.0, w * 0.08, h * 0.86)
      ..close();
    canvas.drawPath(island, Paint()..color = tokens.forest800);
    final grass = Path()
      ..moveTo(w * 0.14, h * 0.84)
      ..quadraticBezierTo(cx, h * 0.66, w * 0.86, h * 0.84)
      ..quadraticBezierTo(cx, h * 0.92, w * 0.14, h * 0.84)
      ..close();
    canvas.drawPath(grass, Paint()..color = tokens.pine600);

    switch (variant) {
      case 0:
        // Five plants at rising growth stages.
        for (var i = 0; i < 5; i++) {
          final x = w * (0.24 + i * 0.13);
          final base = h * (0.82 - (i - 2).abs() * -0.012);
          _plant(canvas, Offset(x, base), h * (0.16 + i * 0.07), w);
        }
      case 1:
        _plant(canvas, Offset(cx, h * 0.84), h * 0.42, w);
        // Watering drops arcing in from the top start side.
        final drop = Paint()..color = tokens.river;
        for (var i = 0; i < 6; i++) {
          final t = i / 5;
          canvas.drawCircle(
            Offset(w * (0.2 + t * 0.26), h * (0.18 + t * t * 0.3)),
            w * 0.012,
            drop,
          );
        }
        // Stone calendar tiles under the plant.
        for (var i = 0; i < 4; i++) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                w * (0.34 + i * 0.09),
                h * 0.88,
                w * 0.07,
                h * 0.035,
              ),
              Radius.circular(w * 0.012),
            ),
            Paint()..color = tokens.sage200.withValues(alpha: 0.8),
          );
        }
      case 2:
        // Pond + sitting stone, one beam of light.
        final beam = Path()
          ..moveTo(w * 0.3, 0)
          ..lineTo(w * 0.46, 0)
          ..lineTo(w * 0.62, h * 0.8)
          ..lineTo(w * 0.4, h * 0.8)
          ..close();
        canvas.drawPath(
          beam,
          Paint()..color = tokens.cream.withValues(alpha: 0.18),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, h * 0.85),
            width: w * 0.46,
            height: h * 0.1,
          ),
          Paint()..color = tokens.river,
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.36, h * 0.8),
            width: w * 0.16,
            height: h * 0.07,
          ),
          Paint()..color = tokens.sage200,
        );
        _plant(canvas, Offset(w * 0.72, h * 0.82), h * 0.34, w);
        _plant(canvas, Offset(w * 0.24, h * 0.83), h * 0.26, w);
      default:
        // Young tree through moss/stone rings.
        for (var i = 0; i < 3; i++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, h * 0.86),
              width: w * (0.34 + i * 0.16),
              height: h * (0.07 + i * 0.035),
            ),
            Paint()
              ..color = i.isEven ? tokens.moss400 : tokens.sage200
              ..style = PaintingStyle.stroke
              ..strokeWidth = w * 0.014,
          );
        }
        _plant(canvas, Offset(cx, h * 0.85), h * 0.58, w);
    }
  }

  void _plant(Canvas canvas, Offset base, double height, double w) {
    final stem = Paint()
      ..color = tokens.moss400
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014
      ..strokeCap = StrokeCap.round;
    final top = Offset(base.dx, base.dy - height);
    canvas.drawLine(base, top, stem);
    final leaf = Paint()..color = tokens.sage200;
    final leafDark = Paint()..color = tokens.moss400;
    // Two leaves + amber bud.
    final left = Path()
      ..moveTo(base.dx, base.dy - height * 0.62)
      ..quadraticBezierTo(
        base.dx - height * 0.34,
        base.dy - height * 0.66,
        base.dx - height * 0.36,
        base.dy - height * 0.92,
      )
      ..quadraticBezierTo(
        base.dx - height * 0.1,
        base.dy - height * 0.9,
        base.dx,
        base.dy - height * 0.62,
      )
      ..close();
    canvas.drawPath(left, leafDark);
    final right = Path()
      ..moveTo(base.dx, base.dy - height * 0.78)
      ..quadraticBezierTo(
        base.dx + height * 0.34,
        base.dy - height * 0.82,
        base.dx + height * 0.36,
        base.dy - height * 1.06,
      )
      ..quadraticBezierTo(
        base.dx + height * 0.1,
        base.dy - height * 1.04,
        base.dx,
        base.dy - height * 0.78,
      )
      ..close();
    canvas.drawPath(right, leaf);
    canvas.drawCircle(top, height * 0.07, Paint()..color = tokens.amber);
    // Terracotta pot.
    final pot = Path()
      ..moveTo(base.dx - height * 0.16, base.dy)
      ..lineTo(base.dx + height * 0.16, base.dy)
      ..lineTo(base.dx + height * 0.12, base.dy + height * 0.16)
      ..lineTo(base.dx - height * 0.12, base.dy + height * 0.16)
      ..close();
    canvas.drawPath(pot, Paint()..color = tokens.terracotta);
  }

  @override
  bool shouldRepaint(_GardenFallbackPainter oldDelegate) =>
      oldDelegate.tokens != tokens || oldDelegate.variant != variant;
}
