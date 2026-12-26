import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'profile_identity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Jalali birthdate picker — three wheels (روز / ماه / سال),
/// the iOS/Google birthday pattern in the calendar the user
/// actually lives in. Persian digits throughout; the day
/// wheel re-clamps when the month/year changes (Esfand
/// 29/30), and a future date can never be confirmed.
///
/// Returns the picked date, or null when dismissed. Clearing
/// an existing birthdate is offered inside the sheet and
/// returns [JalaliBirthdatePickerResult.cleared].
enum JalaliBirthdatePickerResult { cleared }

List<String> _monthNames(AppStrings s) => [
  s.smFarvardin,
  s.smOrdibehesht,
  s.smKhordad,
  s.smTir,
  s.smMordad,
  s.smShahrivar,
  s.smMehr,
  s.smAban,
  s.smAzar,
  s.smDey,
  s.smBahman,
  s.smEsfand,
];

Future<Object?> showJalaliBirthdatePicker(
  BuildContext context, {
  JalaliBirthdate? initial,
}) {
  return showGardenChromeSheet<Object?>(
    context,
    useSafeArea: true,
    builder: (context) => _BirthdateSheet(initial: initial),
  );
}

class _BirthdateSheet extends ConsumerStatefulWidget {
  const _BirthdateSheet({this.initial});

  final JalaliBirthdate? initial;

  @override
  ConsumerState<_BirthdateSheet> createState() => _BirthdateSheetState();
}

class _BirthdateSheetState extends ConsumerState<_BirthdateSheet> {
  AppStrings get s => ref.read(appStringsProvider);

  late int _year;
  late int _month;
  late int _day;

  late final FixedExtentScrollController _dayController;
  late final FixedExtentScrollController _monthController;
  late final FixedExtentScrollController _yearController;

  int get _maxYear => Jalali.now().year;
  int get _daysInMonth => JalaliBirthdate.daysInMonth(_year, _month);

  @override
  void initState() {
    super.initState();
    // No birthdate yet: start at a neutral adult default
    // (30 years ago, 1 Farvardin) so the wheels open near
    // where most people will land.
    final start = widget.initial ?? JalaliBirthdate(_maxYear - 30, 1, 1);
    _year = start.year.clamp(JalaliBirthdate.minYear, _maxYear);
    _month = start.month;
    _day = start.day.clamp(1, _daysInMonth);
    _dayController = FixedExtentScrollController(initialItem: _day - 1);
    _monthController = FixedExtentScrollController(initialItem: _month - 1);
    _yearController = FixedExtentScrollController(
      initialItem: _year - JalaliBirthdate.minYear,
    );
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _clampDay() {
    if (_day > _daysInMonth) {
      _day = _daysInMonth;
      _dayController.jumpToItem(_day - 1);
    }
  }

  JalaliBirthdate get _picked => JalaliBirthdate(_year, _month, _day);
  bool get _isFuture => !_picked.isValidBirthdate();

  Widget _wheel({
    required String label,
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int index) text,
    required ValueChanged<int> onChanged,
  }) {
    final tokens = context.garden;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: tokens.mutedText,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: tokens.spacingSm),
          SizedBox(
            height: 180,
            child: ListWheelScrollView.useDelegate(
              controller: controller,
              itemExtent: 44,
              physics: const FixedExtentScrollPhysics(),
              diameterRatio: 1.6,
              onSelectedItemChanged: onChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: count,
                builder: (context, index) => Center(
                  child: Text(
                    text(index),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: tokens.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.pageMargin,
        tokens.spacingLg,
        tokens.pageMargin,
        tokens.spacingLg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.smYourBirthDate,
            style: tokens.titleStyle().copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              height: 1.5,
            ),
          ),
          SizedBox(height: tokens.spacingXs),
          Text(
            s.smOnlyYouSeeItForBirthdayWishes,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.8,
            ),
          ),
          SizedBox(height: tokens.spacingLg),
          // RTL row: day first (right), then month, then year —
          // the order a Persian date is read aloud.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _wheel(
                label: s.daysUnit,
                controller: _dayController,
                count: _daysInMonth,
                text: (i) => s.digits('${i + 1}'),
                onChanged: (i) => setState(() => _day = i + 1),
              ),
              _wheel(
                label: s.monthUnit,
                controller: _monthController,
                count: 12,
                text: (i) => _monthNames(s)[i],
                onChanged: (i) => setState(() {
                  _month = i + 1;
                  _clampDay();
                }),
              ),
              _wheel(
                label: s.yearUnit,
                controller: _yearController,
                count: _maxYear - JalaliBirthdate.minYear + 1,
                text: (i) => s.digits('${JalaliBirthdate.minYear + i}'),
                onChanged: (i) => setState(() {
                  _year = JalaliBirthdate.minYear + i;
                  _clampDay();
                }),
              ),
            ],
          ),
          SizedBox(height: tokens.spacingLg),
          Text(
            _isFuture
                ? s.smThisDateHasNotComeYetChoose
                : s.smYearsOld.smArgs([
                    _picked.labelFor(s),
                    s.digits('${_picked.ageOn()}'),
                  ]),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _isFuture ? tokens.warningText : tokens.mutedText,
              fontWeight: FontWeight.w600,
              height: 1.8,
            ),
          ),
          SizedBox(height: tokens.spacingLg),
          GardenPrimaryAction(
            icon: GardenIcons.checkRounded,
            label: s.smSaveBirthDate,
            onPressed: _isFuture
                ? null
                : () => Navigator.of(context).pop(_picked),
          ),
          if (widget.initial != null) ...[
            SizedBox(height: tokens.spacingSm),
            GardenQuietAction(
              label: s.smDeleteBirthDate,
              onPressed: () => Navigator.of(
                context,
              ).pop(JalaliBirthdatePickerResult.cleared),
            ),
          ],
        ],
      ),
    );
  }
}
