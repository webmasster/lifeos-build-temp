import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/quit/quit_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../garden_growth/clay_art.dart';
import 'quit_controller.dart';
import 'quit_repository.dart';

/// Slip journal sheet. A slip resets the current streak only —
/// history, lessons and the personal best are kept. The header
/// says so in plain words (no shaming copy anywhere).
class SlipSheet extends ConsumerStatefulWidget {
  const SlipSheet({required this.quit, super.key});

  final QuitHabit quit;

  @override
  ConsumerState<SlipSheet> createState() => _SlipSheetState();
}

class _SlipSheetState extends ConsumerState<SlipSheet> {
  AppStrings get strings => ref.read(appStringsProvider);
  late DateTime _when;
  String? _trigger;
  late final TextEditingController _triggerNote;
  late final TextEditingController _lesson;
  late final TextEditingController _money;
  late final TextEditingController _minutes;
  int _mood = 3;

  @override
  void initState() {
    super.initState();
    _when = DateTime.now();
    _triggerNote = TextEditingController();
    _lesson = TextEditingController();
    _money = TextEditingController();
    _minutes = TextEditingController();
  }

  @override
  void dispose() {
    _triggerNote.dispose();
    _lesson.dispose();
    _money.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _when = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _when.hour,
        _when.minute,
      );
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (picked == null) return;
    setState(() {
      _when = DateTime(
        _when.year,
        _when.month,
        _when.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    final money = double.tryParse(_money.text.trim().replaceAll('\u066c', ''));
    final minutes = int.tryParse(_minutes.text.trim().replaceAll('\u066c', ''));
    await ref
        .read(quitControllerProvider.notifier)
        .recordSlip(
          quitId: widget.quit.id,
          happenedAt: _when,
          trigger: _trigger,
          triggerNote: _triggerNote.text,
          moodBefore: _mood,
          lesson: _lesson.text,
          moneySpent: money,
          minutesSpent: minutes,
        );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final textTheme = Theme.of(context).textTheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          left: tokens.pageMargin,
          right: tokens.pageMargin,
          top: tokens.spacingLg,
          bottom: MediaQuery.of(context).viewInsets.bottom + tokens.spacingLg,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const ClayArt(
                    asset: GardenClay.rainCloud,
                    fallbackIcon: GardenIcons.wavesOutlined,
                    size: 52,
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Text(
                      strings.quitSlipTitle,
                      style: tokens.headlineStyle(color: v6.onCard),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingSm),
              Text(strings.quitSlipNote, style: v6.quietLabelStyle(tokens)),
              SizedBox(height: tokens.spacingLg),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  strings.quitSlipWhen,
                  style: textTheme.titleSmall?.copyWith(
                    color: tokens.onSurface,
                    height: 1.6,
                  ),
                ),
                subtitle: Text(
                  '${formatJalali(_when)} — ${toPersianDigits('${_when.hour.toString().padLeft(2, '0')}:${_when.minute.toString().padLeft(2, '0')}')}',
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.6,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _pickDate,
                      icon: const GardenIcon(GardenIcons.calendarMonthOutlined),
                      tooltip: strings.dueDate,
                    ),
                    IconButton(
                      onPressed: _pickTime,
                      icon: const GardenIcon(GardenIcons.scheduleOutlined),
                      tooltip: strings.dueTime,
                    ),
                  ],
                ),
              ),
              DropdownButtonFormField<String?>(
                initialValue: _trigger,
                decoration: InputDecoration(
                  labelText: strings.quitTriggerLabel,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(strings.notRecorded),
                  ),
                  for (final t in quitTriggers)
                    DropdownMenuItem<String?>(value: t, child: Text(strings.triggerLabel(t))),
                ],
                onChanged: (v) => setState(() => _trigger = v),
              ),
              SizedBox(height: tokens.spacingMd),
              VoiceOrTypeField(
                controller: _triggerNote,
                decoration: InputDecoration(
                  labelText: strings.quitTriggerNoteLabel,
                ),
              ),
              SizedBox(height: tokens.spacingLg),
              Text(
                strings.quitMoodLabel,
                style: textTheme.titleSmall?.copyWith(
                  color: tokens.onSurface,
                  height: 1.6,
                ),
              ),
              SizedBox(height: tokens.spacingSm),
              SegmentedPillToggle<int>(
                values: const [1, 2, 3, 4, 5],
                labels: [
                  for (var i = 1; i <= 5; i++) toPersianDigits(i.toString()),
                ],
                selected: _mood,
                onChanged: (value) => setState(() => _mood = value),
              ),
              SizedBox(height: tokens.spacingMd),
              VoiceOrTypeField(
                controller: _lesson,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: strings.quitLessonLabel,
                  hintText: strings.quitLessonHint,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              TextField(
                controller: _money,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.quitMoneySpentLabel,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              TextField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: strings.quitMinutesSpentLabel,
                ),
              ),
              const SizedBox(height: GardenSpace.s24),
              BlackPillButton(label: strings.save, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
