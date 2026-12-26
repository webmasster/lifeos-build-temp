import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../design_system/garden_icons.dart';
import '../l10n/app_locale.dart';
import '../l10n/strings_shell_misc.dart';

/// Onboarding personalization (Track A2): which garden modules
/// matter to this user, in which order.
///
/// ## Module mapping (hub visibility)
/// | Module | Hub | Card |
/// |---|---|---|
/// | tasks | برنامه | کارها |
/// | goals | برنامه | هدف‌ها |
/// | focus | برنامه | تمرکز |
/// | quit | باغ | ترک عادت (footer card) |
/// | fitness | سلامت | ورزش |
/// | nutrition | سلامت | تغذیه |
/// | learning | من | یادگیری |
/// | coach | من | مربی |
///
/// سلامت in the onboarding copy is fitness + nutrition together.
/// Never hideable, by design: امروز, تقویم (برنامه), the garden
/// itself (عادت‌ها), پروفایل and تنظیمات — so a hub is never a
/// dead end and «شخصی‌سازی باغ» in settings is always reachable
/// to re-enable anything. Hiding a module only removes its hub
/// card; its data, coach input and deep routes are untouched,
/// and nothing becomes permanently unreachable.
///
/// ## Order
/// [PersonalizationState.enabledModules] is ordered: the order
/// the user enabled modules (onboarding tap order, then settings)
/// is the order their cards appear inside each hub. Always-visible
/// cards keep their original slot (see `orderHubCards`).
///
/// ## Persistence
/// Module order + prompt flags live in SharedPreferences (not
/// secret, same pattern as other settings). Name and wake/sleep
/// times live in the existing profile row — which the coach
/// already reads for daily capacity, so personalization feeds
/// capacity with no new wiring (see `applyPersonalization` in
/// `features/onboarding/personalization_page.dart`).
enum GardenModule {
  tasks('tasks', GardenIcons.checkCircleOutlined),
  goals('goals', GardenIcons.terrainOutlined),
  focus('focus', GardenIcons.timerOutlined),
  quit('quit', GardenIcons.shieldOutlined),
  fitness('fitness', GardenIcons.fitnessCenterOutlined),
  nutrition('nutrition', GardenIcons.restaurantOutlined),
  learning('learning', GardenIcons.schoolOutlined),
  coach('coach', GardenIcons.psychologyOutlined),
  money('money', GardenIcons.savingsOutlined),
  notes('notes', GardenIcons.editNoteOutlined);

  const GardenModule(this.id, this.icon);

  /// Stable storage id. Never renamed once shipped.
  final String id;
  final GardenIconData icon;

  String get labelFa => labelFor(const AppStrings(AppLanguage.fa));

  String labelFor(AppStrings s) => switch (this) {
    GardenModule.tasks => s.tasksSegment,
    GardenModule.goals => s.smGoals2,
    GardenModule.focus => s.focusWord,
    GardenModule.quit => s.navQuit,
    GardenModule.fitness => s.smFitness,
    GardenModule.nutrition => s.nutritionEyebrow,
    GardenModule.learning => s.learningShort,
    GardenModule.coach => s.smCoach,
    GardenModule.money => s.appMoney,
    GardenModule.notes => s.notesJournal,
  };

  static GardenModule? byId(String id) {
    for (final module in values) {
      if (module.id == id) return module;
    }
    return null;
  }

  /// Every module, in the default hub order. The default for new
  /// and existing users alike until they personalise.
  static const List<GardenModule> defaultOrder = values;
}

/// Ready-made garden names offered as one-tap suggestions
/// (DESIGN-RESEARCH pattern 1: naming is the cheapest attachment;
/// Finch offers shuffle + "change it later", so do we).
List<String> get gardenNameSuggestions =>
    gardenNameSuggestionsFor(const AppStrings(AppLanguage.fa));

List<String> gardenNameSuggestionsFor(AppStrings s) => <String>[
  s.smMoonlightGarden,
  s.smMyLittleGreenhouse,
  s.smShade,
  s.smSpringGarden,
];

@immutable
class PersonalizationState {
  const PersonalizationState({
    this.enabledModules = GardenModule.defaultOrder,
    this.loaded = false,
    this.done = false,
    this.promptSeen = false,
    this.gardenName = '',
  });

  /// The name the user gave their garden ('' = unnamed). Shown in
  /// the امروز greeting/header, the profile, and as the title of
  /// garden notifications. Skippable in onboarding, editable any
  /// time in «شخصی‌سازی باغ» (settings).
  final String gardenName;

  bool get hasGardenName => gardenName.trim().isNotEmpty;

  /// Enabled modules in display order (see file doc).
  final List<GardenModule> enabledModules;

  /// False until SharedPreferences has been read; hubs render
  /// the default (all modules) meanwhile rather than flickering
  /// empty, which is also the correct default for existing users.
  final bool loaded;

  /// Personalization was completed (onboarding or settings).
  final bool done;

  /// The one-time gentle prompt for existing users was shown.
  final bool promptSeen;

  bool isEnabled(GardenModule module) => enabledModules.contains(module);

  PersonalizationState copyWith({
    List<GardenModule>? enabledModules,
    bool? loaded,
    bool? done,
    bool? promptSeen,
    String? gardenName,
  }) {
    return PersonalizationState(
      enabledModules: enabledModules ?? this.enabledModules,
      loaded: loaded ?? this.loaded,
      done: done ?? this.done,
      promptSeen: promptSeen ?? this.promptSeen,
      gardenName: gardenName ?? this.gardenName,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PersonalizationState &&
      other.loaded == loaded &&
      other.done == done &&
      other.promptSeen == promptSeen &&
      other.gardenName == gardenName &&
      _listEquals(other.enabledModules, enabledModules);

  @override
  int get hashCode => Object.hash(
    loaded,
    done,
    promptSeen,
    gardenName,
    Object.hashAll(enabledModules),
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// SharedPreferences keys (plain settings storage, not secret).
class PersonalizationKeys {
  static const String modules = 'personalization_modules';
  static const String done = 'personalization_done';
  static const String promptSeen = 'personalization_prompt_seen';
  static const String gardenName = 'personalization_garden_name';
}

/// Parses a stored module id list: unknown ids dropped,
/// duplicates removed, order preserved. Null (never stored)
/// means the default: everything enabled.
List<GardenModule> parseEnabledModules(List<String>? stored) {
  if (stored == null) return GardenModule.defaultOrder;
  final seen = <GardenModule>{};
  final result = <GardenModule>[];
  for (final id in stored) {
    final module = GardenModule.byId(id);
    if (module != null && seen.add(module)) result.add(module);
  }
  return result;
}

/// Orders one hub's cards: hideable cards follow the user's
/// enabled-module order, always-visible cards ([module] null,
/// e.g. تقویم / پروفایل / تنظیمات) keep their original slot.
/// Disabled modules must already be filtered out by the caller.
List<T> orderHubCards<T>(
  List<({GardenModule? module, T card})> items,
  List<GardenModule> enabledOrder,
) {
  final hideable = items.where((i) => i.module != null).toList()
    ..sort((a, b) {
      final ai = enabledOrder.indexOf(a.module!);
      final bi = enabledOrder.indexOf(b.module!);
      // Unknown/disabled (should not happen after filtering)
      // sorts last, stably by original position via index tiebreak
      // on the module's default order.
      final aKey = ai < 0 ? 1000 + a.module!.index : ai;
      final bKey = bi < 0 ? 1000 + b.module!.index : bi;
      return aKey.compareTo(bKey);
    });
  final result = <T>[];
  var nextHideable = 0;
  for (final item in items) {
    if (item.module == null) {
      result.add(item.card);
    } else if (nextHideable < hideable.length) {
      result.add(hideable[nextHideable++].card);
    }
  }
  return result;
}

class PersonalizationController extends StateNotifier<PersonalizationState> {
  PersonalizationController({PersonalizationState? initial})
    : super(initial ?? const PersonalizationState()) {
    if (initial == null) {
      _loadFuture = _load();
      unawaited(_loadFuture!);
    }
  }

  Future<void>? _loadFuture;

  /// Completes when the initial SharedPreferences read landed
  /// (immediately for seeded/test controllers).
  Future<void> ensureLoaded() => _loadFuture ?? Future<void>.value();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      state = PersonalizationState(
        enabledModules: parseEnabledModules(
          prefs.getStringList(PersonalizationKeys.modules),
        ),
        loaded: true,
        done: prefs.getBool(PersonalizationKeys.done) ?? false,
        promptSeen: prefs.getBool(PersonalizationKeys.promptSeen) ?? false,
        gardenName: prefs.getString(PersonalizationKeys.gardenName) ?? '',
      );
    } catch (_) {
      // Preferences unreadable: keep the all-modules default and
      // mark loaded so the prompt logic does not spin forever.
      if (mounted) state = state.copyWith(loaded: true);
    }
  }

  /// Persists the enabled-module order (write first, then state,
  /// matching the settings controller's atomicity rule).
  Future<void> setEnabledModules(List<GardenModule> modules) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      PersonalizationKeys.modules,
      modules.map((m) => m.id).toList(),
    );
    if (mounted) {
      state = state.copyWith(enabledModules: List.of(modules), loaded: true);
    }
  }

  /// Persists the garden's name (trimmed; empty = unnamed, which
  /// is a valid, respected choice — greetings fall back cleanly).
  Future<void> setGardenName(String name) async {
    final trimmed = name.trim();
    // Bounded: a stuck preferences channel must not hang a save
    // flow; state still updates below and the next write retries.
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      await prefs
          .setString(PersonalizationKeys.gardenName, trimmed)
          .timeout(const Duration(seconds: 2));
    } catch (_) {
      // Best-effort persistence; in-memory name still applies.
    }
    if (mounted) {
      state = state.copyWith(gardenName: trimmed, loaded: true);
    }
  }

  Future<void> markDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PersonalizationKeys.done, true);
    await prefs.setBool(PersonalizationKeys.promptSeen, true);
    if (mounted) {
      state = state.copyWith(done: true, promptSeen: true, loaded: true);
    }
  }

  Future<void> markPromptSeen() async {
    if (state.promptSeen) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PersonalizationKeys.promptSeen, true);
    if (mounted) state = state.copyWith(promptSeen: true, loaded: true);
  }
}

final personalizationProvider =
    StateNotifierProvider<PersonalizationController, PersonalizationState>(
      (ref) => PersonalizationController(),
    );
