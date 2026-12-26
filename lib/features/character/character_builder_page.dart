import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show
        BlackPillButton,
        GardenIcon,
        GardenIcons,
        GardenV6Context,
        GardenV6Tokens;
import '../../core/theme/garden_tokens.dart';
import '../coach/v6_lane_widgets.dart' show V6QuietPillButton;
import 'character_model.dart';
import 'character_stage.dart';

/// Snapchat-style character builder («شخصیتت رو بساز»):
/// category by category — character, skin, hair, outfit,
/// accessories, name — with the preview living and reacting
/// on stage the whole time (wave on change, celebrate on
/// shuffle/save). Every option is a premium 3D clay render:
/// six characters with twelve poses each, colour shading
/// layers, and isolated 3D accessory pieces. Options preview
/// on the character itself, exactly the Bitmoji pattern.
class CharacterBuilderPage extends ConsumerStatefulWidget {
  const CharacterBuilderPage({
    super.key,
    required this.onDone,
    this.doneLabel = 'همینه، بریم آموزش',
    this.initial,
  });

  final ValueChanged<CharacterConfig> onDone;
  final String doneLabel;
  final CharacterConfig? initial;

  @override
  ConsumerState<CharacterBuilderPage> createState() =>
      _CharacterBuilderPageState();
}

enum _Category { character, skin, hair, outfit, accessory, name }

extension on _Category {
  String get labelFa => switch (this) {
    _Category.character => 'شخصیت',
    _Category.skin => 'پوست',
    _Category.hair => 'مو',
    _Category.outfit => 'لباس',
    _Category.accessory => 'اکسسوری',
    _Category.name => 'اسم',
  };
}

class _CharacterBuilderPageState extends ConsumerState<CharacterBuilderPage> {
  late CharacterConfig _config;
  late final TextEditingController _name;
  _Category _category = _Category.character;
  CharacterAnimState _state = CharacterAnimState.wave;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    _config = widget.initial ?? ref.read(characterProvider);
    _name = TextEditingController(text: _config.name);
    _settleSoon();
  }

  @override
  void dispose() {
    _settle?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _settleSoon() {
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _state = CharacterAnimState.idle);
    });
  }

  void _change(CharacterConfig next, {bool celebrate = false}) {
    setState(() {
      _config = next;
      _state = celebrate
          ? CharacterAnimState.celebrate
          : CharacterAnimState.wave;
    });
    _settleSoon();
  }

  void _shuffle() {
    final r = math.Random();
    final kind = HairStyle.values[r.nextInt(HairStyle.values.length)];
    _change(
      _config.copyWith(
        skinTone: r.nextInt(CharacterPalettes.skinTones.length),
        hairStyle: kind,
        hairColor: r.nextInt(
          kind == HairStyle.scarf
              ? CharacterPalettes.scarfColors.length
              : CharacterPalettes.hairColors.length,
        ),
        outfit: _config.copyWith(hairStyle: kind).canonicalOutfit,
        outfitColor: r.nextInt(CharacterPalettes.outfitColors.length),
        accessory: CharacterAccessory
            .values[r.nextInt(CharacterAccessory.values.length)],
      ),
      celebrate: true,
    );
  }

  void _pickKind(HairStyle kind) {
    final next = _config.copyWith(hairStyle: kind);
    _change(next.copyWith(outfit: next.canonicalOutfit));
  }

  Future<void> _done() async {
    final config = _config.copyWith(
      name: _name.text.trim().isEmpty ? 'جوانه' : _name.text.trim(),
      built: true,
    );
    setState(() => _state = CharacterAnimState.celebrate);
    await ref.read(characterProvider.notifier).save(config);
    if (mounted) widget.onDone(config);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GardenSpace.page,
                GardenSpace.s20,
                GardenSpace.page,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'شخصیتت رو بساز',
                    style: tokens
                        .titleStyle(color: v6.onCard)
                        .copyWith(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: GardenSpace.s8),
                  Text(
                    'این رفیقته توی باغ؛ هر جوری دوست داری درستش کن.',
                    style: tokens.bodyStyle(color: v6.quietText),
                  ),
                ],
              ),
            ),
            // Live stage: the character reacts to every change.
            Expanded(
              child: Center(
                child: CharacterStage(
                  config: _config,
                  state: _state,
                  size: 248,
                  onTap: () => _change(
                    _config,
                    celebrate: _state != CharacterAnimState.celebrate,
                  ),
                  semanticLabel: 'پیش‌نمایش ${_config.displayName}',
                ),
              ),
            ),
            // Category bar (Bitmoji pattern: categories below,
            // options under the selected category).
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s12,
                ),
                children: [
                  for (final c in _Category.values) ...[
                    _CategoryPill(
                      label: c.labelFa,
                      selected: c == _category,
                      onTap: () => setState(() => _category = c),
                    ),
                    const SizedBox(width: GardenSpace.s4 + 2),
                  ],
                ],
              ),
            ),
            SizedBox(
              height: 148,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  GardenSpace.page,
                  GardenSpace.s12,
                  GardenSpace.page,
                  0,
                ),
                child: _options(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                GardenSpace.page,
                GardenSpace.s12,
                GardenSpace.page,
                GardenSpace.s20,
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: BlackPillButton(
                      label: widget.doneLabel,
                      onPressed: _done,
                    ),
                  ),
                  const SizedBox(width: GardenSpace.cardGap),
                  Expanded(
                    flex: 2,
                    child: V6QuietPillButton(
                      label: 'شانسی',
                      onPressed: _shuffle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _options(BuildContext context) {
    switch (_category) {
      case _Category.character:
        // Six fully rendered 3D characters; tile = its own
        // idle render, exactly as it will live in the app.
        return _OptionChips<HairStyle>(
          values: HairStyle.values,
          selected: _config.hairStyle,
          label: (v) => v.labelFa,
          preview: (v) => Image.asset(
            'assets/images/character/${v.name}/pose_idle.webp',
            fit: BoxFit.contain,
            cacheWidth: 256,
            filterQuality: FilterQuality.medium,
          ),
          onPick: _pickKind,
        );
      case _Category.skin:
        return _Swatches(
          colors: CharacterPalettes.skinTones,
          selected: _config.skinToneIndex,
          onPick: (i) => _change(_config.copyWith(skinTone: i)),
        );
      case _Category.hair:
        return _Swatches(
          colors: _config.hairStyle == HairStyle.scarf
              ? CharacterPalettes.scarfColors
              : CharacterPalettes.hairColors,
          // Effective (clamped) index: the swatch shown as
          // selected is the colour the stage actually tints
          // with, even when the stored hair index points past
          // the shorter scarf palette.
          selected: _config.hairColorIndex,
          onPick: (i) => _change(_config.copyWith(hairColor: i)),
        );
      case _Category.outfit:
        return _Swatches(
          colors: CharacterPalettes.outfitColors,
          selected: _config.outfitColorIndex,
          onPick: (i) => _change(_config.copyWith(outfitColor: i)),
        );
      case _Category.accessory:
        return _OptionChips<CharacterAccessory>(
          values: CharacterAccessory.values,
          selected: _config.accessory,
          label: (v) => v.labelFa,
          preview: (v) => v.asset == null
              ? const GardenIcon(GardenIcons.closeRounded, size: 26)
              : Image.asset(
                  v.asset!,
                  fit: BoxFit.contain,
                  cacheWidth: 192,
                  filterQuality: FilterQuality.medium,
                ),
          onPick: (v) => _change(_config.copyWith(accessory: v)),
        );
      case _Category.name:
        final v6 = context.gardenV6;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              maxLength: 20,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'اسمش رو بنویس',
                counterText: '',
                filled: true,
                fillColor: v6.tileGround,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(GardenRadius.input),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              onChanged: (v) =>
                  setState(() => _config = _config.copyWith(name: v)),
            ),
            const SizedBox(height: GardenSpace.s12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final s in characterNameSuggestions) ...[
                    _CategoryPill(
                      label: s,
                      selected: _name.text.trim() == s,
                      onTap: () {
                        _name.text = s;
                        _change(_config.copyWith(name: s));
                      },
                    ),
                    const SizedBox(width: GardenSpace.s8),
                  ],
                ],
              ),
            ),
          ],
        );
    }
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? v6.cta : v6.tileGround,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? v6.onCta : v6.onCard,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.onPick,
  });

  final List<Color> colors;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    const d = 56.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < colors.length; i++) ...[
            Semantics(
              button: true,
              selected: i == selected,
              label: 'رنگ ${i + 1}',
              child: GestureDetector(
                onTap: () => onPick(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: d,
                  height: d,
                  decoration: BoxDecoration(
                    color: colors[i],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: i == selected ? v6.cta : Colors.transparent,
                      width: 3.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors[i].withValues(alpha: 0.45),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: i == selected
                      ? GardenIcon(
                          GardenIcons.checkRounded,
                          color: colors[i].computeLuminance() > 0.55
                              ? const Color(0xFF22261C)
                              : Colors.white,
                          size: d * 0.45,
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
          ],
        ],
      ),
    );
  }
}

/// Option tiles previewing the actual 3D render of each
/// option (Bitmoji previews options on the avatar itself —
/// so do we, with the real character/accessory renders).
class _OptionChips<T> extends StatelessWidget {
  const _OptionChips({
    required this.values,
    required this.selected,
    required this.label,
    required this.preview,
    required this.onPick,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Widget Function(T) preview;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: values.length,
      separatorBuilder: (_, _) => const SizedBox(width: GardenSpace.s12),
      itemBuilder: (context, i) {
        final v = values[i];
        final isSel = v == selected;
        return Semantics(
          button: true,
          selected: isSel,
          label: label(v),
          child: GestureDetector(
            onTap: () => onPick(v),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 84,
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
              decoration: BoxDecoration(
                color: isSel ? v6.tileGround : v6.card,
                borderRadius: BorderRadius.circular(GardenRadius.card),
                border: Border.all(
                  color: isSel ? v6.cta : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(width: 56, height: 56, child: preview(v)),
                  const SizedBox(height: 2),
                  Text(
                    label(v),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: v6.onCard,
                      fontSize: 12.5,
                      fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
