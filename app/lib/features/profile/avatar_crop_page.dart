import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'profile_identity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Circular avatar crop — the Google/Instagram pattern
/// (upload → drag/pinch inside a circle → save). Returns
/// the finished 512×512 JPEG bytes, or null when cancelled.
///
/// Deliberately dependency-light: pan/pinch is one
/// [GestureDetector], rendering is one `drawImageRect`
/// through a [ui.PictureRecorder], and [encodeAvatarJpeg]
/// does the final JPEG encode. The source-rect math is a
/// pure function so it is unit-tested without a canvas.

/// The square of the source image currently inside the
/// circular viewport.
///
/// [imageSize] is the natural pixel size, [viewportSide] the
/// logical side of the square crop viewport, [scale] the
/// total display scale (logical px per image px) and
/// [offset] the image's top-left corner relative to the
/// viewport's top-left (zero or negative on both axes when
/// the image covers the viewport).
Rect avatarCropSourceRect({
  required Size imageSize,
  required double viewportSide,
  required double scale,
  required Offset offset,
}) {
  final side = viewportSide / scale;
  final maxX = (imageSize.width - side).clamp(0.0, double.infinity);
  final maxY = (imageSize.height - side).clamp(0.0, double.infinity);
  return Rect.fromLTWH(
    (-offset.dx / scale).clamp(0.0, maxX),
    (-offset.dy / scale).clamp(0.0, maxY),
    side,
    side,
  );
}

/// Clamps [offset] so the scaled image always covers the
/// square viewport (no empty edge inside the circle).
Offset clampAvatarCropOffset({
  required Size imageSize,
  required double viewportSide,
  required double scale,
  required Offset offset,
}) {
  final minDx = viewportSide - imageSize.width * scale;
  final minDy = viewportSide - imageSize.height * scale;
  return Offset(
    offset.dx.clamp(minDx < 0 ? minDx : 0.0, 0.0),
    offset.dy.clamp(minDy < 0 ? minDy : 0.0, 0.0),
  );
}

class AvatarCropPage extends ConsumerStatefulWidget {
  const AvatarCropPage({super.key, required this.sourceBytes});

  /// Raw picked photo bytes (camera or gallery).
  final Uint8List sourceBytes;

  @override
  ConsumerState<AvatarCropPage> createState() => _AvatarCropPageState();
}

class _AvatarCropPageState extends ConsumerState<AvatarCropPage> {
  AppStrings get s => ref.read(appStringsProvider);

  ui.Image? _image;
  Object? _error;
  bool _saving = false;

  /// User zoom multiplier over the cover-fit base scale.
  double _zoom = 1;
  double _zoomAtGestureStart = 1;
  Offset _offset = Offset.zero;
  bool _offsetSeeded = false;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  Future<void> _decode() async {
    try {
      // instantiateImageCodec applies EXIF orientation, so a
      // portrait phone photo arrives upright.
      final codec = await ui.instantiateImageCodec(widget.sourceBytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() => _image = frame.image);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  double _baseScale(Size imageSize, double viewportSide) =>
      viewportSide /
      (imageSize.width < imageSize.height ? imageSize.width : imageSize.height);

  Future<void> _confirm(double viewportSide) async {
    final image = _image;
    if (image == null || _saving) return;
    setState(() => _saving = true);
    try {
      final imageSize = Size(image.width.toDouble(), image.height.toDouble());
      final scale = _baseScale(imageSize, viewportSide) * _zoom;
      final src = avatarCropSourceRect(
        imageSize: imageSize,
        viewportSide: viewportSide,
        scale: scale,
        offset: _offset,
      );
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        src,
        const Rect.fromLTWH(0, 0, 512, 512),
        Paint()..filterQuality = FilterQuality.high,
      );
      final rendered = await recorder.endRecording().toImage(512, 512);
      final png = await rendered.toByteData(format: ui.ImageByteFormat.png);
      if (!mounted) return;
      final jpeg = png == null
          ? null
          : encodeAvatarJpeg(png.buffer.asUint8List());
      Navigator.of(context).pop(jpeg);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.smThisPhotoCouldNotBeReadChoose)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final image = _image;
    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        title: Text(s.smAdjustProfilePhoto),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
      ),
      body: GardenPageBackground(
        child: SafeArea(
          child: Padding(
            padding: tokens.pagePadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.smMoveThePhotoWithOneFingerAnd,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
                SizedBox(height: tokens.spacingXl),
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final side = constraints.maxWidth
                            .clamp(0.0, constraints.maxHeight)
                            .toDouble();
                        if (_error != null) {
                          return GardenEmptyState(
                            title: s.smThisPhotoCouldNotBeRead,
                            message: s.smChooseAnotherPhotoFromTheGallery,
                            actionLabel: s.smGoBack,
                            onAction: () => Navigator.of(context).pop(),
                          );
                        }
                        if (image == null) {
                          return const GardenSkeleton(rows: 1);
                        }
                        final imageSize = Size(
                          image.width.toDouble(),
                          image.height.toDouble(),
                        );
                        final scale = _baseScale(imageSize, side) * _zoom;
                        if (!_offsetSeeded) {
                          _offsetSeeded = true;
                          _offset = Offset(
                            (side - imageSize.width * scale) / 2,
                            (side - imageSize.height * scale) / 2,
                          );
                        }
                        _offset = clampAvatarCropOffset(
                          imageSize: imageSize,
                          viewportSide: side,
                          scale: scale,
                          offset: _offset,
                        );
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              label: s.smPhotoCropFrameDragToMoveTwo,
                              child: GestureDetector(
                                onScaleStart: (_) =>
                                    _zoomAtGestureStart = _zoom,
                                onScaleUpdate: (details) {
                                  setState(() {
                                    _zoom =
                                        (_zoomAtGestureStart * details.scale)
                                            .clamp(1.0, 4.0);
                                    final newScale =
                                        _baseScale(imageSize, side) * _zoom;
                                    _offset = clampAvatarCropOffset(
                                      imageSize: imageSize,
                                      viewportSide: side,
                                      scale: newScale,
                                      offset: _offset + details.focalPointDelta,
                                    );
                                  });
                                },
                                child: SizedBox(
                                  width: side,
                                  height: side,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        left: _offset.dx,
                                        top: _offset.dy,
                                        width: imageSize.width * scale,
                                        height: imageSize.height * scale,
                                        child: RawImage(
                                          image: image,
                                          fit: BoxFit.fill,
                                        ),
                                      ),
                                      // Dim everything outside the
                                      // circle; the circle itself is
                                      // exactly what gets saved.
                                      Positioned.fill(
                                        child: CustomPaint(
                                          painter: _CircleMaskPainter(
                                            dimColor: tokens.forest950
                                                .withValues(alpha: 0.55),
                                            ringColor: tokens.cream,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: tokens.spacingXl),
                            GardenPrimaryAction(
                              icon: GardenIcons.checkRounded,
                              label: _saving ? s.smSaving : s.smThisIsGood,
                              onPressed: _saving ? null : () => _confirm(side),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleMaskPainter extends CustomPainter {
  const _CircleMaskPainter({required this.dimColor, required this.ringColor});

  final Color dimColor;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Path()
      ..addOval(Rect.fromLTWH(0, 0, size.width, size.height));
    final outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
      circle,
    );
    canvas.drawPath(outside, Paint()..color = dimColor);
    canvas.drawPath(
      circle,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CircleMaskPainter old) =>
      old.dimColor != dimColor || old.ringColor != ringColor;
}
