/*
 * Cristal - fondo en tres capas: foto, reloj y sujeto recortado.
 * Licencia GPL-3.0.
 */
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flauncher/liquid/liquid_glass.dart';
import 'package:flutter/material.dart';

const _backgroundAsset = AssetImage('assets/cristal/fondo.jpg');
const _subjectAsset = AssetImage('assets/cristal/sujeto.png');

class DepthWallpaper extends StatefulWidget {
  /// Foto elegida por el usuario. Si es null se usa la incluida, con profundidad.
  final ImageProvider? custom;
  const DepthWallpaper({super.key, this.custom});

  @override
  State<DepthWallpaper> createState() => _DepthWallpaperState();
}

class _DepthWallpaperState extends State<DepthWallpaper> {
  Size? _screen;
  int _generation = 0;
  Timer? _timer;
  DateTime _now = DateTime.now();

  ImageProvider get _background => widget.custom ?? _backgroundAsset;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (now.minute != _now.minute) setState(() => _now = now);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    if (screen != _screen) {
      _screen = screen;
      _buildTextures();
    }
  }

  @override
  void didUpdateWidget(DepthWallpaper old) {
    super.didUpdateWidget(old);
    if (old.custom != widget.custom) _buildTextures();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<ui.Image> _resolve(ImageProvider provider) {
    final completer = Completer<ui.Image>();
    final stream = provider.resolve(ImageConfiguration.empty);
    late ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      completer.complete(info.image.clone());
      stream.removeListener(listener);
    }, onError: (e, s) {
      completer.completeError(e, s);
      stream.removeListener(listener);
    });
    stream.addListener(listener);
    return completer.future;
  }

  Future<void> _buildTextures() async {
    final generation = ++_generation;
    final screen = _screen!;
    try {
      await Liquid.load();
      final background = await _resolve(_background);
      final subject = widget.custom == null ? await _resolve(_subjectAsset) : null;
      final width = screen.width.round(), height = screen.height.round();
      final area = Offset.zero & screen;

      Future<ui.Image> render(double blur) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        final paint = Paint()..filterQuality = FilterQuality.medium;
        if (blur > 0) {
          canvas.saveLayer(area, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.clamp));
        }
        for (final image in [background, if (subject != null) subject]) {
          final source = Size(image.width.toDouble(), image.height.toDouble());
          final fitted = applyBoxFit(BoxFit.cover, source, screen);
          canvas.drawImageRect(image, Alignment.center.inscribe(fitted.source, Offset.zero & source), area, paint);
        }
        if (blur > 0) canvas.restore();
        return recorder.endRecording().toImage(width, height);
      }

      final sharp = await render(0);
      final soft = await render(14);
      background.dispose();
      subject?.dispose();
      if (mounted && generation == _generation) {
        Liquid.textures.value = LiquidTextures(sharp, soft, screen);
      }
    } catch (e) {
      debugPrint('No se pudo preparar el fondo: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(_now);
    final text = '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(image: _background, fit: BoxFit.cover, gaplessPlayback: true),
        RepaintBoundary(child: CustomPaint(painter: _ClockPainter(text))),
        if (widget.custom == null) const Image(image: _subjectAsset, fit: BoxFit.cover),
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  final String text;
  _ClockPainter(this.text);

  @override
  void paint(Canvas canvas, Size size) {
    void draw(Paint paint) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontSize: size.height * 0.42, height: 1, fontWeight: FontWeight.w700, letterSpacing: -4, foreground: paint),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset((size.width - painter.width) / 2, size.height * 0.08));
      painter.dispose();
    }

    draw(Paint()
      ..shader = ui.Gradient.linear(Offset(0, size.height * 0.1), Offset(0, size.height * 0.5),
          const [Color(0xE6FFFFFF), Color(0x73FFFFFF)]));
    draw(Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xCCFFFFFF));
  }

  @override
  bool shouldRepaint(_ClockPainter old) => old.text != text;
}
