import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/billing/entitlement.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../focus/focus_controller.dart';
import '../focus/focus_repository.dart';
import '../habits/habits_controller.dart';
import '../premium/premium_gate.dart';
import '../today/mood_store.dart';
import 'garden_presentation.dart';

/// Mood insights (Daylio pattern): honest comparisons between the
/// user's real mood check-ins and what else happened that day —
/// habits watered, focus minutes. Sleep/wake is deliberately NOT
/// compared: the profile stores one current wake/sleep pair (a
/// personalization setting), not a per-day sleep log, so any
/// day-by-day sleep comparison would be invented.
///
/// Honesty contract:
/// * Mood is an ordinal scale (sun 5 … storm 1). Averages are
///   shown as numbers out of 5 with the sample counts beside them,
///   never as a precise-looking percentage.
/// * A comparison is only shown with at least
///   [moodInsightMinCheckIns] check-ins in the window AND at least
///   [moodInsightMinPerGroup] days in each group. Below that the UI
///   says «داده کافی نیست» with the real counts.
/// * Copy is associational only («همراه بوده»), never causal.
/// * Per-habit comparisons only count mood days on/after the
///   habit was created — days before it existed are not "days you
///   didn't water it".
///
/// Free/premium split (documented choice): the basic mood history
/// (last 7 days + check-in count + average) is free in the coach
/// session section. The comparison depth is premium — gated by
/// [PremiumFeature.advancedCoach] there, and included in the
/// weekly report, which already sits behind
/// [PremiumFeature.weeklyReport]. Nothing that was free before
/// moves behind the gate: the 28-day mood distribution stays
/// exactly where it was.

/// Window inspected for comparisons, in days (today included).
const moodInsightWindowDays = 90;

/// Minimum check-ins in the window before any comparison shows.
const moodInsightMinCheckIns = 7;

/// Minimum days in each compared group.
const moodInsightMinPerGroup = 3;

/// A day counts as a focus day at this many real focus minutes.
const moodInsightFocusDayMinutes = 15;

/// Ordinal mood score: sun 5, leaf 4, cloud 3, rain 2, storm 1.
int moodScore(GardenMood mood) => switch (mood) {
  GardenMood.sun => 5,
  GardenMood.leaf => 4,
  GardenMood.cloud => 3,
  GardenMood.rain => 2,
  GardenMood.storm => 1,
};

/// The mood whose score is nearest [average] (for plain-language
/// copy like «نزدیک به آرام»).
GardenMood nearestMood(double average) {
  var best = GardenMood.cloud;
  var bestDistance = double.infinity;
  for (final mood in GardenMood.values) {
    final distance = (moodScore(mood) - average).abs();
    if (distance < bestDistance) {
      bestDistance = distance;
      best = mood;
    }
  }
  return best;
}

/// One two-group comparison of average mood.
class MoodComparison {
  const MoodComparison({
    required this.id,
    required this.title,
    required this.groupALabel,
    required this.groupBLabel,
    required this.averageA,
    required this.averageB,
    required this.countA,
    required this.countB,
    required this.totalCheckIns,
  });

  final String id;
  final String title;
  final String groupALabel;
  final String groupBLabel;

  /// Null when the group has no days at all.
  final double? averageA;
  final double? averageB;
  final int countA;
  final int countB;
  final int totalCheckIns;

  double? get difference =>
      (averageA == null || averageB == null) ? null : averageA! - averageB!;

  /// Both thresholds met — safe to show as an insight.
  bool get isSufficient =>
      totalCheckIns >= moodInsightMinCheckIns &&
      countA >= moodInsightMinPerGroup &&
      countB >= moodInsightMinPerGroup;
}

/// Aggregated mood insight data for one window.
class MoodInsights {
  const MoodInsights({
    required this.totalCheckIns,
    required this.averageScore,
    required this.comparisons,
  });

  final int totalCheckIns;

  /// Mean mood score, null with no check-ins.
  final double? averageScore;

  /// All comparisons, sufficient ones first (largest difference
  /// first within each tier). The UI shows sufficient ones and
  /// explains the rest as insufficient data.
  final List<MoodComparison> comparisons;

  List<MoodComparison> get sufficient =>
      comparisons.where((c) => c.isSufficient).toList();

  bool get hasEnoughCheckIns => totalCheckIns >= moodInsightMinCheckIns;
}

/// Habit input for [computeMoodInsights]: title, checked day
/// epochs, and the creation day epoch (null = unknown, all mood
/// days count).
typedef MoodHabitInput = ({
  String title,
  Set<int> checkedDays,
  int? createdDayEpoch,
});

MoodComparison _compare({
  required String id,
  required String title,
  required String groupALabel,
  required String groupBLabel,
  required Map<int, GardenMood> moodByDay,
  required bool Function(int dayEpoch) inGroupA,
  required int totalCheckIns,
  int? fromDayEpoch,
}) {
  var sumA = 0, countA = 0, sumB = 0, countB = 0;
  for (final entry in moodByDay.entries) {
    if (fromDayEpoch != null && entry.key < fromDayEpoch) continue;
    if (inGroupA(entry.key)) {
      sumA += moodScore(entry.value);
      countA++;
    } else {
      sumB += moodScore(entry.value);
      countB++;
    }
  }
  return MoodComparison(
    id: id,
    title: title,
    groupALabel: groupALabel,
    groupBLabel: groupBLabel,
    averageA: countA == 0 ? null : sumA / countA,
    averageB: countB == 0 ? null : sumB / countB,
    countA: countA,
    countB: countB,
    totalCheckIns: totalCheckIns,
  );
}

/// Pure aggregation: mood by day vs habits watered and focus
/// minutes. No I/O, fully unit-testable.
MoodInsights computeMoodInsights({
  required Map<int, GardenMood> moodByDay,
  required List<MoodHabitInput> habits,
  required Map<int, int> focusMinutesByDay,
  AppStrings strings = const AppStrings(AppLanguage.fa),
}) {
  final total = moodByDay.length;
  final average = total == 0
      ? null
      : moodByDay.values.fold(0, (sum, mood) => sum + moodScore(mood)) / total;

  final comparisons = <MoodComparison>[];

  if (habits.isNotEmpty) {
    final earliestCreation = habits
        .map((h) => h.createdDayEpoch)
        .whereType<int>()
        .fold<int?>(null, (best, e) => best == null || e < best ? e : best);
    comparisons.add(
      _compare(
        id: 'any-habit',
        title: strings.lcMoodGardenTitle,
        groupALabel: strings.lcMoodGardenA,
        groupBLabel: strings.lcMoodGardenB,
        moodByDay: moodByDay,
        inGroupA: (day) => habits.any((h) => h.checkedDays.contains(day)),
        totalCheckIns: total,
        fromDayEpoch: earliestCreation,
      ),
    );
    for (final habit in habits) {
      comparisons.add(
        _compare(
          id: 'habit:${habit.title}',
          title: strings.lcMoodHabitTitle(habit.title),
          groupALabel: strings.lcMoodHabitA(habit.title),
          groupBLabel: strings.lcMoodHabitB,
          moodByDay: moodByDay,
          inGroupA: (day) => habit.checkedDays.contains(day),
          totalCheckIns: total,
          fromDayEpoch: habit.createdDayEpoch,
        ),
      );
    }
  }

  comparisons.add(
    _compare(
      id: 'focus',
      title: strings.lcMoodFocusTitle,
      groupALabel: strings.lcMoodFocusA(
        strings.digits(moodInsightFocusDayMinutes.toString()),
      ),
      groupBLabel: strings.lcMoodFocusB,
      moodByDay: moodByDay,
      inGroupA: (day) =>
          (focusMinutesByDay[day] ?? 0) >= moodInsightFocusDayMinutes,
      totalCheckIns: total,
    ),
  );

  comparisons.sort((a, b) {
    if (a.isSufficient != b.isSufficient) return a.isSufficient ? -1 : 1;
    final diffA = a.difference?.abs() ?? 0;
    final diffB = b.difference?.abs() ?? 0;
    return diffB.compareTo(diffA);
  });

  return MoodInsights(
    totalCheckIns: total,
    averageScore: average,
    comparisons: comparisons,
  );
}

/// Real focus minutes per day epoch, from finished focus/flow
/// sessions only (the same rule as [FocusSession.countsAsFocus]).
Map<int, int> focusMinutesByDayFromSessions(List<FocusSession> sessions) {
  final byDay = <int, int>{};
  for (final session in sessions) {
    if (!session.countsAsFocus) continue;
    final minutes = session.realMinutes ?? 0;
    if (minutes <= 0) continue;
    final day = dayEpoch(session.startedAt);
    byDay[day] = (byDay[day] ?? 0) + minutes;
  }
  return byDay;
}

/// Reads per-day mood check-ins for the last [days] days (today
/// included) from the Step 3 SharedPreferences store
/// (`garden_mood_YYYY-MM-DD`). Only days actually checked in are
/// returned; any storage failure yields an empty map, which the UI
/// renders as its honest insufficient-data state.
Future<Map<int, GardenMood>> loadMoodByDay({
  int days = moodInsightWindowDays,
  DateTime? now,
  SharedPreferences? prefs,
}) async {
  try {
    final store = prefs ?? await SharedPreferences.getInstance();
    final today = now ?? DateTime.now();
    final byDay = <int, GardenMood>{};
    for (var back = 0; back < days; back++) {
      final date = DateTime(today.year, today.month, today.day - back);
      final saved = store.getString(_moodKey(date));
      if (saved == null) continue;
      for (final mood in GardenMood.values) {
        if (mood.name == saved) byDay[dayEpoch(date)] = mood;
      }
    }
    return byDay;
  } catch (_) {
    return const {};
  }
}

String _moodKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return 'garden_mood_${date.year}-$month-$day';
}

/// Coach mood section: free basic history + premium comparison
/// depth. In the weekly report ([onDarkLandscape] true,
/// [depthGated] false) the report's own premium gate already
/// covers the depth, so comparisons render directly on the dark
/// landscape card and join the shareable report image.
class MoodInsightsSection extends ConsumerStatefulWidget {
  const MoodInsightsSection({
    super.key,
    this.onDarkLandscape = false,
    this.depthGated = true,
    this.showBasicHistory = true,
  });

  final bool onDarkLandscape;
  final bool depthGated;
  final bool showBasicHistory;

  @override
  ConsumerState<MoodInsightsSection> createState() =>
      _MoodInsightsSectionState();
}

class _MoodInsightsSectionState extends ConsumerState<MoodInsightsSection> {
  late Future<Map<int, GardenMood>> _moodByDay;

  @override
  void initState() {
    super.initState();
    _moodByDay = loadMoodByDay();
  }

  @override
  Widget build(BuildContext context) {
    // A fresh check-in on the today page refreshes the insights.
    ref.listen<GardenMood?>(moodStoreProvider, (previous, next) {
      if (previous != next && mounted) {
        setState(() {
          _moodByDay = loadMoodByDay();
        });
      }
    });
    final tokens = widget.onDarkLandscape
        ? GardenTokens.dark()
        : context.garden;
    final s = ref.watch(appStringsProvider);
    final habitsAsync = ref.watch(habitsControllerProvider);
    final focus = ref.watch(focusControllerProvider);

    return FutureBuilder<Map<int, GardenMood>>(
      future: _moodByDay,
      builder: (context, snapshot) {
        final moodByDay = snapshot.data;
        if (moodByDay == null) {
          return _shell(
            context,
            tokens,
            Text(s.lcReadingMood, style: _bodyStyle(context, tokens)),
          );
        }
        final habits = habitsAsync.valueOrNull ?? const [];
        final insights = computeMoodInsights(
          moodByDay: moodByDay,
          habits: [
            for (final progress in habits)
              (
                title: progress.habit.title,
                checkedDays: progress.checkedDays,
                createdDayEpoch: dayEpoch(progress.habit.createdAt),
              ),
          ],
          focusMinutesByDay: focusMinutesByDayFromSessions(focus.sessions),
          strings: s,
        );
        final comparisons = _Comparisons(
          insights: insights,
          tokens: tokens,
          onDarkLandscape: widget.onDarkLandscape,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showBasicHistory) ...[
              _shell(
                context,
                tokens,
                _BasicHistory(
                  moodByDay: moodByDay,
                  insights: insights,
                  tokens: tokens,
                  onDarkLandscape: widget.onDarkLandscape,
                ),
              ),
              SizedBox(height: tokens.cardGap),
            ],
            if (widget.depthGated)
              PremiumGate(
                feature: PremiumFeature.advancedCoach,
                trigger: PaywallTrigger.advancedCoach,
                icon: GardenIcons.insightsOutlined,
                child: _shell(context, tokens, comparisons),
              )
            else
              _shell(context, tokens, comparisons),
          ],
        );
      },
    );
  }

  Widget _shell(BuildContext context, GardenTokens tokens, Widget child) {
    if (widget.onDarkLandscape) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.forest950.withValues(alpha: 0.35),
          // Concentric with the report card it sits inside
          // (card radius − card padding).
          borderRadius: BorderRadius.circular(
            GardenRadius.concentric(tokens.radiusCard, tokens.spacingLg),
          ),
        ),
        child: Padding(padding: EdgeInsets.all(tokens.spacingLg), child: child),
      );
    }
    return GardenGlassCard(child: child);
  }

  TextStyle? _bodyStyle(BuildContext context, GardenTokens tokens) {
    return Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: widget.onDarkLandscape ? tokens.sage200 : tokens.mutedText,
      height: 1.8,
    );
  }
}

Color _titleColor(GardenTokens tokens, bool onDark) =>
    onDark ? tokens.cream : tokens.onSurface;

Color _mutedColor(GardenTokens tokens, bool onDark) =>
    onDark ? tokens.sage200 : tokens.mutedText;

/// Free basic history: the last 7 days at a glance, the check-in
/// count and the average mood in plain words.
class _BasicHistory extends ConsumerWidget {
  const _BasicHistory({
    required this.moodByDay,
    required this.insights,
    required this.tokens,
    required this.onDarkLandscape,
  });

  final Map<int, GardenMood> moodByDay;
  final MoodInsights insights;
  final GardenTokens tokens;
  final bool onDarkLandscape;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final now = DateTime.now();
    final total = insights.totalCheckIns;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GardenSectionHeader(
          title: s.lcYourMood,
          icon: GardenIcons.wbSunnyOutlined,
          iconColor: tokens.warningText,
        ),
        SizedBox(height: tokens.sectionHeaderGap),
        Row(
          children: [
            for (var back = 6; back >= 0; back--)
              Expanded(
                child: _DayMoodCell(
                  date: DateTime(now.year, now.month, now.day - back),
                  mood:
                      moodByDay[dayEpoch(
                        DateTime(now.year, now.month, now.day - back),
                      )],
                  isToday: back == 0,
                  tokens: tokens,
                  onDarkLandscape: onDarkLandscape,
                ),
              ),
          ],
        ),
        SizedBox(height: tokens.spacingSm),
        Text(
          total == 0
              ? s.lcMoodNoneBasic
              : s.lcMoodSummary(
                  gardenFaNum(moodInsightWindowDays, s),
                  gardenFaNum(total, s),
                  insights.averageScore != null && total >= 3
                      ? s.lcMoodAverageSuffix(
                          s.lcMoodLabel(
                            nearestMood(insights.averageScore!).name,
                          ),
                        )
                      : '',
                ),
          style: textTheme.bodyMedium?.copyWith(
            color: _mutedColor(tokens, onDarkLandscape),
            height: 1.8,
          ),
        ),
      ],
    );
  }
}

class _DayMoodCell extends ConsumerWidget {
  const _DayMoodCell({
    required this.date,
    required this.mood,
    required this.isToday,
    required this.tokens,
    required this.onDarkLandscape,
  });

  final DateTime date;
  final GardenMood? mood;
  final bool isToday;
  final GardenTokens tokens;
  final bool onDarkLandscape;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final label = s.lcDayMoodSemantic(
      s.weekday(date),
      s.language == AppLanguage.fa ? formatJalali(date) : s.date(date),
      isToday ? s.lcTodayComma : '',
      mood == null ? s.lcNoCheckIn : s.lcMoodValue(s.lcMoodLabel(mood!.name)),
    );
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: mood == null
                    ? GardenIcon(
                        GardenIcons.remove,
                        color: _mutedColor(tokens, onDarkLandscape),
                        size: tokens.spacingXl,
                      )
                    : GardenMoodIcon(
                        mood: mood!,
                        color: mood!.discColor(tokens),
                      ),
              ),
            ),
            Text(
              s.weekday(date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: isToday
                    ? _titleColor(tokens, onDarkLandscape)
                    : _mutedColor(tokens, onDarkLandscape),
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium depth: the honest comparisons, or the insufficient-data
/// state with real counts and thresholds.
class _Comparisons extends ConsumerWidget {
  const _Comparisons({
    required this.insights,
    required this.tokens,
    required this.onDarkLandscape,
  });

  final MoodInsights insights;
  final GardenTokens tokens;
  final bool onDarkLandscape;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final sufficient = insights.sufficient.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GardenSectionHeader(
          title: s.lcMoodBesideGarden,
          icon: GardenIcons.insightsOutlined,
          iconColor: tokens.infoText,
          caption: s.lcMoodCompareCaption(
            gardenFaNum(moodInsightWindowDays, s),
          ),
        ),
        SizedBox(height: tokens.sectionHeaderGap),
        if (!insights.hasEnoughCheckIns)
          Text(
            s.lcMoodNotEnough1(
              gardenFaNum(insights.totalCheckIns, s),
              gardenFaNum(moodInsightMinCheckIns, s),
            ),
            style: textTheme.bodyMedium?.copyWith(
              color: _mutedColor(tokens, onDarkLandscape),
              height: 1.8,
            ),
          )
        else if (sufficient.isEmpty)
          Text(
            s.lcMoodNotEnough2(
              gardenFaNum(moodInsightMinCheckIns, s),
              gardenFaNum(moodInsightMinPerGroup, s),
            ),
            style: textTheme.bodyMedium?.copyWith(
              color: _mutedColor(tokens, onDarkLandscape),
              height: 1.8,
            ),
          )
        else ...[
          for (var i = 0; i < sufficient.length; i++) ...[
            _ComparisonCard(
              comparison: sufficient[i],
              tokens: tokens,
              onDarkLandscape: onDarkLandscape,
            ),
            if (i + 1 < sufficient.length) SizedBox(height: tokens.spacingMd),
          ],
          SizedBox(height: tokens.spacingMd),
          Text(
            s.lcMoodAssociationNote,
            style: textTheme.bodySmall?.copyWith(
              color: _mutedColor(tokens, onDarkLandscape),
              height: 1.8,
            ),
          ),
        ],
      ],
    );
  }
}

class _ComparisonCard extends ConsumerWidget {
  const _ComparisonCard({
    required this.comparison,
    required this.tokens,
    required this.onDarkLandscape,
  });

  final MoodComparison comparison;
  final GardenTokens tokens;
  final bool onDarkLandscape;

  String _averageLabel(AppStrings s, double? average) => average == null
      ? '—'
      : gardenFaNum(double.parse(average.toStringAsFixed(1)), s);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final difference = comparison.difference ?? 0;
    final summary = difference.abs() < 0.2
        ? s.lcMoodNoDifference
        : difference > 0
        ? s.lcMoodHigherFirst(
            gardenFaNum(double.parse(difference.abs().toStringAsFixed(1)), s),
          )
        : s.lcMoodHigherSecond(
            gardenFaNum(double.parse(difference.abs().toStringAsFixed(1)), s),
          );
    return Semantics(
      container: true,
      label: s.lcComparisonSemantic(
        comparison.title,
        comparison.groupALabel,
        _averageLabel(s, comparison.averageA),
        gardenFaNum(comparison.countA, s),
        comparison.groupBLabel,
        _averageLabel(s, comparison.averageB),
        gardenFaNum(comparison.countB, s),
        summary,
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              comparison.title,
              style: textTheme.titleSmall?.copyWith(
                color: _titleColor(tokens, onDarkLandscape),
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            _GroupRow(
              label: comparison.groupALabel,
              average: comparison.averageA,
              count: comparison.countA,
              tokens: tokens,
              onDarkLandscape: onDarkLandscape,
            ),
            SizedBox(height: tokens.spacingSm),
            _GroupRow(
              label: comparison.groupBLabel,
              average: comparison.averageB,
              count: comparison.countB,
              tokens: tokens,
              onDarkLandscape: onDarkLandscape,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              summary,
              style: textTheme.bodyMedium?.copyWith(
                color: _mutedColor(tokens, onDarkLandscape),
                height: 1.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupRow extends ConsumerWidget {
  const _GroupRow({
    required this.label,
    required this.average,
    required this.count,
    required this.tokens,
    required this.onDarkLandscape,
  });

  final String label;
  final double? average;
  final int count;
  final GardenTokens tokens;
  final bool onDarkLandscape;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final fraction = average == null ? 0.0 : (average! / 5).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: _titleColor(tokens, onDarkLandscape),
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            // Fixed value column: comparison rows align.
            SizedBox(
              width: GardenSpace.s48 + GardenSpace.s12,
              child: Text(
                average == null
                    ? '—'
                    : s.lcAverageOf5(
                        gardenFaNum(
                          double.parse(average!.toStringAsFixed(1)),
                          s,
                        ),
                      ),
                textAlign: TextAlign.end,
                style: textTheme.bodyMedium?.copyWith(
                  color: _titleColor(tokens, onDarkLandscape),
                  fontWeight: FontWeight.w700,
                  height: 1.7,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: GardenSpace.s8),
        GardenProgressLine(
          fraction: fraction,
          color: onDarkLandscape ? tokens.amber : tokens.primary,
          semanticLabel: label,
        ),
        SizedBox(height: tokens.spacingXs),
        Text(
          s.lcDaysWithCheckIn(gardenFaNum(count, s)),
          style: textTheme.bodySmall?.copyWith(
            color: _mutedColor(tokens, onDarkLandscape),
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
