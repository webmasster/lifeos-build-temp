import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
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
    final money = double.tryParse(_money.text.trim().replaceAll('٬', ''));
    final minutes = int.tryParse(_minutes.text.trim().replaceAll('٬', ''));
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
                      Fa.quitSlipTitle,
                      style: tokens.headlineStyle(color: v6.onCard),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingSm),
              Text(Fa.quitSlipNote, style: v6.quietLabelStyle(tokens)),
              SizedBox(height: tokens.spacingLg),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  Fa.quitSlipWhen,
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
                      tooltip: Fa.dueDate,
                    ),
                    IconButton(
                      onPressed: _pickTime,
                      icon: const GardenIcon(GardenIcons.scheduleOutlined),
                      tooltip: Fa.dueTime,
                    ),
                  ],
                ),
              ),
              DropdownButtonFormField<String?>(
                initialValue: _trigger,
                decoration: const InputDecoration(
                  labelText: Fa.quitTriggerLabel,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('ثبت نشده'),
                  ),
                  for (final t in quitTriggers)
                    DropdownMenuItem<String?>(value: t, child: Text(t)),
                ],
                onChanged: (v) => setState(() => _trigger = v),
              ),
              SizedBox(height: tokens.spacingMd),
              TextField(
                controller: _triggerNote,
                decoration: const InputDecoration(
                  labelText: Fa.quitTriggerNoteLabel,
                ),
              ),
              SizedBox(height: tokens.spacingLg),
              Text(
                Fa.quitMoodLabel,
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
              TextField(
                controller: _lesson,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: Fa.quitLessonLabel,
                  hintText: Fa.quitLessonHint,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              TextField(
                controller: _money,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: Fa.quitMoneySpentLabel,
                ),
              ),
              SizedBox(height: tokens.spacingMd),
              TextField(
                controller: _minutes,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: Fa.quitMinutesSpentLabel,
                ),
              ),
              const SizedBox(height: GardenSpace.s24),
              BlackPillButton(label: Fa.save, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
