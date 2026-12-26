import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';

/// Catalog of good replacement habits + the choice a user makes
/// when linking one to a quit habit.
///
/// Pure Dart (no Flutter import) so it can be exercised with plain
/// `dart`. A catalog item is a *picker*, not a claim: picking one
/// creates a REAL positive habit in the habits system (daily
/// check-in + streak) that the user can rename, retarget or delete
/// afterwards. Nothing here is stored in the database — the catalog
/// is static code; the created habit is a normal row in `habits`,
/// linked from the quit via the existing `replacement_habit_id`.
class ReplacementPreset {
  const ReplacementPreset({
    required this.key,
    required this.title,
    required this.iconKey,
    required this.targetPerWeek,
    required this.blurb,
  });

  /// Stable key (never shown to the user).
  final String key;

  /// Persian reference title; picker display uses
  /// [localizedTitle].
  final String title;

  /// Material icon key (mapped to an GardenIconData in the picker UI).
  final String iconKey;

  /// Suggested days per week (1..7). 7 = every day.
  final int targetPerWeek;

  /// Persian reference blurb; picker display uses
  /// [localizedBlurb].
  final String blurb;

  String localizedTitle(AppStrings strings) => strings.rmReplacementTitle(key);

  String localizedBlurb(AppStrings strings) => strings.rmReplacementBlurb(key);
}

/// The 12 preset good habits. Each has a name, an icon key and a
/// sensible suggested weekly target — all editable after picking.
const List<ReplacementPreset> replacementCatalog = [
  ReplacementPreset(
    key: 'reading',
    title: 'کتاب خواندن',
    iconKey: 'menu_book',
    targetPerWeek: 7,
    blurb: 'هر روز چند صفحه بخوان',
  ),
  ReplacementPreset(
    key: 'meditation',
    title: 'مدیتیشن',
    iconKey: 'self_improvement',
    targetPerWeek: 7,
    blurb: 'چند دقیقه آرامش و تنفس',
  ),
  ReplacementPreset(
    key: 'exercise',
    title: 'ورزش',
    iconKey: 'fitness_center',
    targetPerWeek: 4,
    blurb: 'بدن را به حرکت درآور',
  ),
  ReplacementPreset(
    key: 'walking',
    title: 'پیاده‌روی',
    iconKey: 'directions_walk',
    targetPerWeek: 7,
    blurb: 'بیرون برو و قدم بزن',
  ),
  ReplacementPreset(
    key: 'journaling',
    title: 'نوشتن ژورنال',
    iconKey: 'edit_note',
    targetPerWeek: 5,
    blurb: 'افکارت را روی کاغذ بیاور',
  ),
  ReplacementPreset(
    key: 'japanese',
    title: 'یادگیری ژاپنی با دولینگو',
    iconKey: 'language',
    targetPerWeek: 7,
    blurb: 'یک درس دولینگو در روز',
  ),
  ReplacementPreset(
    key: 'cold-shower',
    title: 'دوش آب سرد',
    iconKey: 'shower',
    targetPerWeek: 5,
    blurb: 'یک شوک کوتاه به بدن',
  ),
  ReplacementPreset(
    key: 'sleep',
    title: 'خواب منظم',
    iconKey: 'bedtime',
    targetPerWeek: 7,
    blurb: 'هر شب سر ساعت بخواب',
  ),
  ReplacementPreset(
    key: 'water',
    title: 'نوشیدن آب',
    iconKey: 'water_drop',
    targetPerWeek: 7,
    blurb: 'در طول روز آب بنوش',
  ),
  ReplacementPreset(
    key: 'stretching',
    title: 'حرکات کششی',
    iconKey: 'accessibility_new',
    targetPerWeek: 5,
    blurb: 'چند دقیقه کشش بدن',
  ),
  ReplacementPreset(
    key: 'cooking',
    title: 'آشپزی سالم',
    iconKey: 'restaurant',
    targetPerWeek: 3,
    blurb: 'یک وعده سالم بپز',
  ),
  ReplacementPreset(
    key: 'call-friend',
    title: 'تماس با دوست',
    iconKey: 'call',
    targetPerWeek: 2,
    blurb: 'با یک دوست حرف بزن',
  ),
];

/// Finds a preset by key, or null when the key is unknown.
ReplacementPreset? findReplacementPreset(String key) {
  for (final preset in replacementCatalog) {
    if (preset.key == key) return preset;
  }
  return null;
}

/// How the user chose a replacement good habit for a quit.
enum ReplacementChoiceKind { existing, catalog, custom }

class ReplacementChoice {
  const ReplacementChoice.existing({required this.habitId})
    : kind = ReplacementChoiceKind.existing,
      presetKey = null,
      customTitle = null,
      targetPerWeek = 7,
      iconKey = 'check_circle';

  const ReplacementChoice.catalog({required this.presetKey})
    : kind = ReplacementChoiceKind.catalog,
      habitId = null,
      customTitle = null,
      targetPerWeek = 7,
      iconKey = 'star';

  const ReplacementChoice.custom({
    required this.customTitle,
    this.targetPerWeek = 7,
    this.iconKey = 'star',
  }) : kind = ReplacementChoiceKind.custom,
       habitId = null,
       presetKey = null;

  final ReplacementChoiceKind kind;

  /// Existing positive habit id (kind == existing).
  final String? habitId;

  /// Catalog preset key (kind == catalog).
  final String? presetKey;

  /// User-typed title (kind == custom).
  final String? customTitle;

  /// Weekly target for a newly created habit (catalog/custom).
  final int targetPerWeek;

  /// Icon key for a newly created habit (custom only).
  final String iconKey;

  /// Persian reference display title; picker UI uses
  /// [localizedDisplayTitle].
  String get displayTitle =>
      localizedDisplayTitle(const AppStrings(AppLanguage.fa));

  /// Localized display title of the choice before it is resolved
  /// (picker UI).
  String localizedDisplayTitle(AppStrings strings) {
    switch (kind) {
      case ReplacementChoiceKind.existing:
        return '';
      case ReplacementChoiceKind.catalog:
        return findReplacementPreset(
              presetKey ?? '',
            )?.localizedTitle(strings) ??
            '';
      case ReplacementChoiceKind.custom:
        return customTitle ?? '';
    }
  }
}

/// Stable `rm…` message key for an invalid custom replacement
/// title (resolve with `strings.rmText(key)`), or null when the
/// title is fine.
String? validateCustomReplacementTitle(String title) {
  if (title.trim().isEmpty) {
    return 'rmReplacementTitleEmpty';
  }
  return null;
}
