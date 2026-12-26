import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'cast.dart';
import 'data/lines.dart';
import 'mascot.dart';
import 'screens/duel.dart' show PlayerAvatar;
import 'state.dart';
import 'theme.dart';

/// Beautiful generated share card (image) for secret discovery,
/// achievements, postcards, daily results and funny moments.
/// Game name is on the card, never a watermark over gameplay.
/// Sharing is always player-initiated; no coins for sharing.
class ShareCardData {
  final String headline;
  final String speaker;
  final String line;
  final String footer;
  const ShareCardData({
    required this.headline,
    required this.speaker,
    required this.line,
    this.footer = 'سفر واژه‌ها، کاروان گمشدهٔ واژه‌ها',
  });

  String get caption => shareCaption(headline: headline, line: line);
}

class ShareCard extends StatelessWidget {
  final ShareCardData data;

  /// When provided, the player's composed avatar appears on the card.
  final GameState? state;
  const ShareCard({super.key, required this.data, this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [SvColors.tealDark, SvColors.teal],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: SvColors.gold, width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3D6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: SvColors.tealDark,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'سفر واژه‌ها',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (data.speaker == 'ننه‌قصه')
            const CastMember(
              character: CastCharacter.naneQesse,
              expression: CastExpression.laughing,
              size: 104,
            )
          else if (data.speaker == 'اوستا')
            const CastMember(
              character: CastCharacter.osta,
              expression: CastExpression.laughing,
              size: 104,
            )
          else if (state != null)
            PlayerAvatar(state: state!, size: 104)
          else
            const Mascot(mood: MascotMood.happy, size: 104),
          const SizedBox(height: 12),
          Text(
            data.headline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFFFD98A),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '«${data.line}»',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16.5,
              height: 1.65,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.speaker,
            style: const TextStyle(color: Color(0xFFD8ECEA), fontSize: 13),
          ),
          const SizedBox(height: 14),
          Text(
            data.footer,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFD8ECEA), fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

/// Show the card with one-tap share (native sheet via share_plus) and a
/// caption-copy fallback. Capture is RepaintBoundary -> PNG bytes.
Future<void> showShareCard(
  BuildContext context,
  ShareCardData data, {
  GameState? state,
}) async {
  final boundaryKey = GlobalKey();
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              key: boundaryKey,
              child: ShareCard(data: data, state: state),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () async {
                final bytes = await _capture(boundaryKey);
                if (bytes != null) {
                  await SharePlus.instance.share(
                    ShareParams(
                      files: [
                        XFile.fromData(
                          bytes,
                          name: 'safar-vazheha.png',
                          mimeType: 'image/png',
                        ),
                      ],
                      text: data.caption,
                    ),
                  );
                } else {
                  await SharePlus.instance.share(
                    ShareParams(text: data.caption),
                  );
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: SvColors.terra,
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.share_rounded),
              label: const Text('اشتراک‌گذاری'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: data.caption));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('متن آماده کپی شد.')),
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              icon: const Icon(Icons.copy_rounded),
              label: const Text('کپی متن آماده'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('بستن'),
        ),
      ],
    ),
  );
}

Future<Uint8List?> _capture(GlobalKey key) async {
  try {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 2.5);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}
