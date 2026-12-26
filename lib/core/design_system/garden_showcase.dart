import 'package:flutter/material.dart';

import '../theme/garden_tokens.dart';
import 'garden_controls.dart';
import 'garden_glass.dart';
import 'garden_motion.dart';
import 'garden_skeleton.dart';
import 'garden_icons.dart';

/// v2 showcase (DESIGN_SYSTEM.md 13): every v2 control/motion/
/// skeleton in one column. Used by the component gallery (light/
/// dark/RTL/large-text toggles there) and by the v2 golden tests,
/// so what is reviewed is exactly what is golden-locked.
class GardenV2Showcase extends StatefulWidget {
  const GardenV2Showcase({super.key});

  @override
  State<GardenV2Showcase> createState() => _GardenV2ShowcaseState();
}

class _GardenV2ShowcaseState extends State<GardenV2Showcase> {
  final Set<String> _chips = {'همه'};
  bool _celebrate = false;
  int _streak = 12;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return GardenStagger(
      spacing: tokens.cardGap,
      children: [
        GardenGlassCard(
          elevation: GardenGlassElevation.raised,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('صبح بخیر، باغبان', style: tokens.displayStyle()),
              SizedBox(height: tokens.spacingSm),
              Text(
                'امروز باغت فقط یک لیوان آب می‌خواهد.',
                style: tokens.bodyStyle(color: tokens.mutedText),
              ),
              SizedBox(height: tokens.spacingLg),
              Row(
                children: [
                  GardenAnimatedNumber(value: _streak, suffix: 'روز'),
                  SizedBox(width: tokens.spacingXl),
                  Text(
                    'پیوستگی آبیاری',
                    style: tokens.bodySmallStyle(),
                  ),
                ],
              ),
            ],
          ),
        ),
        GardenSectionHeader(
          title: 'اقدام‌های امروز',
          subtitle: 'سه قدم کوچک، همین کافی است',
          actionLabel: 'مشاهده همه',
          onAction: () {},
        ),
        Wrap(
          spacing: tokens.spacingSm,
          runSpacing: tokens.spacingSm,
          children: [
            for (final label in ['همه', 'عادت‌ها', 'وظیفه‌ها', 'تمرکز'])
              GardenChip(
                label: label,
                selected: _chips.contains(label),
                onSelected: (selected) => setState(() {
                  selected ? _chips.add(label) : _chips.remove(label);
                }),
              ),
          ],
        ),
        GardenGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GardenButton(
                label: 'آبیاری امروز',
                icon: GardenIcons.waterDropRounded,
                expand: true,
                onPressed: () => setState(() {
                  _celebrate = true;
                  _streak++;
                }),
              ),
              SizedBox(height: tokens.spacingMd),
              Row(
                children: [
                  Expanded(
                    child: GardenButton(
                      label: 'بعداً یادم بنداز',
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: () {},
                    ),
                  ),
                  SizedBox(width: tokens.spacingMd),
                  Expanded(
                    child: GardenButton(
                      label: 'حذف عادت',
                      kind: GardenButtonKind.danger,
                      expand: true,
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacingMd),
              Row(
                children: [
                  GardenButton(
                    label: 'در حال ذخیره',
                    loading: true,
                    onPressed: () {},
                  ),
                  SizedBox(width: tokens.spacingMd),
                  const GardenButton(label: 'غیرفعال', onPressed: null),
                  const Spacer(),
                  GardenIconButton(
                    icon: GardenIcons.settingsRounded,
                    semanticLabel: 'تنظیمات',
                    filled: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        GardenGlassCard(
          child: Row(
            children: [
              GardenCelebration(
                active: _celebrate,
                semanticLabel: 'آفرین! آبیاری امروز کامل شد',
              ),
              SizedBox(width: tokens.spacingLg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('جشن موفقیت', style: tokens.subtitleStyle()),
                    Text(
                      'با دکمه آبیاری، گل‌برگ‌ها باز می‌شوند.',
                      style: tokens.bodySmallStyle(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        GardenGlassCard(
          child: Wrap(
            spacing: tokens.spacingSm,
            runSpacing: tokens.spacingSm,
            children: [
              GardenButton(
                label: 'باز کردن شیت',
                kind: GardenButtonKind.secondary,
                onPressed: () => showGardenSheet<void>(
                  context,
                  title: 'یادآوری آبیاری',
                  child: Text(
                    'هر روز ساعت هشت صبح، یک یادآوری مهربان می‌گیری.',
                    style: tokens.bodyStyle(),
                  ),
                ),
              ),
              GardenButton(
                label: 'دیالوگ',
                kind: GardenButtonKind.secondary,
                onPressed: () => showGardenDialog<void>(
                  context,
                  title: 'باغ را ترک می‌کنی؟',
                  message: 'گیاه‌هایت همین‌جا منتظرت می‌مانند.',
                  actions: [
                    GardenButton(
                      label: 'می‌مانم',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              GardenButton(
                label: 'اسنک‌بار',
                kind: GardenButtonKind.secondary,
                onPressed: () => showGardenSnackBar(
                  context,
                  message: 'آبیاری امروز ثبت شد',
                ),
              ),
            ],
          ),
        ),
        const GardenSkeletonRegion(
          child: Column(
            children: [
              GardenSkeletonBentoPair(),
              SizedBox(height: 12),
              GardenSkeletonTile(),
            ],
          ),
        ),
      ],
    );
  }
}
