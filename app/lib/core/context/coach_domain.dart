import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';

/// The explicit domain of a habit, learning path or goal (Super
/// Core, Phase A).
///
/// A domain is chosen by the user when the item is created (Phase B
/// UI). It REPLACES the old keyword matching on titles (Phase 4
/// specialists guessed a habit's domain from words like «ورزش» in
/// its name — brittle: «دویدن صبحگاهی» was invisible to the fitness
/// coach). In Phase A the field only exists and is read; the
/// keyword-to-domain backfill of existing rows happens in Phase D,
/// and until then a null domain means "not classified yet", never a
/// guess.
///
/// One habit may belong to two domains in the data model (a list),
/// but the stored column holds a single primary domain; the Head
/// Coach arbitrates the overlap in Phase D.
enum CoachDomain {
  time,
  habit,
  nutrition,
  water,
  fitness,
  sleep,
  stress,
  calm,
  learning,
  growth,
  quit,
  business,
  technical,
  language,
  music,
}

extension CoachDomainData on CoachDomain {
  /// Storage form (the `domain` columns). Null in the column means
  /// "not classified yet".
  String get storage => name;

  static CoachDomain? fromStorage(String? value) {
    if (value == null) return null;
    for (final d in CoachDomain.values) {
      if (d.name == value) return d;
    }
    return null;
  }

  /// Persian reference label; display sites use [label].
  String get faLabel => label(const AppStrings(AppLanguage.fa));

  /// Localized domain label.
  String label(AppStrings strings) => strings.rmCoachDomainLabel(name);
}
