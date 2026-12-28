/*
 * Cristal - fondo en tres capas: foto, reloj de cristal y sujeto recortado.
 * Licencia GPL-3.0.
 */
import 'festive.dart';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flauncher/liquid/cristal_prefs.dart';
import 'package:flauncher/liquid/liquid_glass.dart';
import 'package:flutter/material.dart';

const _defaultBackground = AssetImage('assets/cristal/fondo.jpg');
const _defaultSubject = AssetImage('assets/cristal/sujeto.png');

class DepthWallpaper extends StatefulWidget {
  /// Foto del usuario y su recorte. Con [gradient] se usa un degradado.
  final ImageProvider? photo;
  final ImageProvider? subject;
  final Gradient? gradient;

  const DepthWallpaper({super.key, this.photo, this.subject, this.gradient});

  @override
  State<DepthWallpaper> createState() => _DepthWallpaperState();
}

class _DepthWallpaperState extends State<DepthWallpaper> {
  Size? _screen;
  int _generation = 0;
  int _clockGeneration = 0;
  Timer? _timer;
  DateTime _now = DateTime.now();
  ui.FragmentProgram? _clockProgram;
  ui.FragmentShader? _clockShader;
  ui.Image? _mask;
  ui.Image? _back;

  ImageProvider? get _photo => widget.photo ?? (widget.gradient == null ? _defaultBackground : null);
  ImageProvider? get _subject =>
      widget.photo != null ? widget.subject : (widget.gradient == null ? _defaultSubject : null);

  @override
  void initState() {
    super.initState();
    CristalPrefs.instance.addListener(_buildClock);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (now.minute != _now.minute) {
        _now = now;
        _buildClock();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    if (screen != _screen) {
      _screen = screen;
      _buildTextures();
      _buildClock();
    }
  }

  @override
  void didUpdateWidget(DepthWallpaper old) {
    super.didUpdateWidget(old);
    if (old.photo != widget.photo || old.subject != widget.subject || old.gradient != widget.gradient) {
      _buildTextures();
    }
  }

  @override
  void dispose() {
    CristalPrefs.instance.removeListener(_buildClock);
    _timer?.cancel();
    _clockShader?.dispose();
    _mask?.dispose();
    _back?.dispose();
    super.dispose();
  }

  /// Libera una imagen cuando ya no la usa ningun fotograma pendiente.
  void _disposeLater(List<ui.Image?> images) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final image in images) {
        image?.dispose();
      }
    });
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
    final gradient = widget.gradient;
    final photo = _photo, cutout = _subject;
    try {
      await Liquid.load();
      final background = photo == null ? null : await _resolve(photo);
      final subject = cutout == null ? null : await _resolve(cutout);
      final area = Offset.zero & screen;

      Future<ui.Image> render(double blur, {bool withSubject = true}) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        final paint = Paint()..filterQuality = FilterQuality.medium;
        if (blur > 0) {
          canvas.saveLayer(area, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.clamp));
        }
        if (background == null) {
          canvas.drawRect(area, Paint()..shader = gradient!.createShader(area));
        }
        for (final image in [background, if (withSubject) subject]) {
          if (image == null) continue;
          final source = Size(image.width.toDouble(), image.height.toDouble());
          final fitted = applyBoxFit(BoxFit.cover, source, screen);
          canvas.drawImageRect(image, Alignment.center.inscribe(fitted.source, Offset.zero & source), area, paint);
        }
        if (blur > 0) canvas.restore();
        return recorder.endRecording().toImage(screen.width.round(), screen.height.round());
      }

      final sharp = await render(0);
      final soft = await render(14);
      final back = await render(4, withSubject: false);
      background?.dispose();
      subject?.dispose();
      if (!mounted || generation != _generation) {
        _disposeLater([sharp, soft, back]);
        return;
      }
      final old = Liquid.textures.value;
      final oldBack = _back;
      Liquid.textures.value = LiquidTextures(sharp, soft, screen);
      setState(() => _back = back);
      _disposeLater([old?.sharp, old?.soft, oldBack]);
    } catch (e) {
      debugPrint('No se pudo preparar el fondo: $e');
    }
  }

  /// Dibuja la forma de las cifras; el sombreador la convierte en cristal.
  Future<void> _buildClock() async {
    final screen = _screen;
    if (screen == null) return;
    final generation = ++_clockGeneration;
    try {
      _clockProgram ??= await ui.FragmentProgram.fromAsset('shaders/clock_glass.frag');
      final prefs = CristalPrefs.instance;
      final ratio = MediaQuery.devicePixelRatioOf(context);
      final text = '${_now.hour}:${_now.minute.toString().padLeft(2, '0')}';
      final area = Offset.zero & screen;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)..scale(ratio);
      canvas.drawRect(area, Paint()..color = const Color(0xFF000000));

      void draw(Paint paint) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontSize: screen.height * const [0.28, 0.40, 0.50][prefs.clockSize],
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -4,
              foreground: paint,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final at = Offset((screen.width - painter.width) / 2, prefs.insets(screen).top + screen.height * 0.07);
        prefs.clockRect = at & painter.size;
        painter.paint(canvas, at);
        painter.dispose();
      }

      draw(Paint()..color = const Color(0xFFFF0000));
      draw(Paint()
        ..color = const Color(0xFF00FF00)
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
      final mask = await recorder.endRecording().toImage((screen.width * ratio).round(), (screen.height * ratio).round());
      if (!mounted || generation != _clockGeneration) {
        _disposeLater([mask]);
        return;
      }
      final old = _mask;
      setState(() {
        _mask = mask;
        _clockShader ??= _clockProgram!.fragmentShader();
      });
      _disposeLater([old]);
    } catch (e) {
      debugPrint('No se pudo dibujar el reloj: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo, subject = _subject;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (photo != null)
          Image(image: photo, fit: BoxFit.cover, gaplessPlayback: true)
        else
          DecoratedBox(decoration: BoxDecoration(gradient: widget.gradient)),
        if (CristalPrefs.instance.bigClock && _clockShader != null && _mask != null && _back != null)
          RepaintBoundary(child: CustomPaint(painter: _ClockPainter(_clockShader!, _mask!, _back!))),
        if (subject != null) Image(image: subject, fit: BoxFit.cover, gaplessPlayback: true),
      ],
    );
  }
}

class _ClockPainter extends CustomPainter {
  final ui.FragmentShader shader;
  final ui.Image mask, back;
  _ClockPainter(this.shader, this.mask, this.back) : super(repaint: CristalPrefs.instance);

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, CristalPrefs.instance.tintRaw.red / 255)
      ..setFloat(3, CristalPrefs.instance.tintRaw.green / 255)
      ..setFloat(4, CristalPrefs.instance.tintRaw.blue / 255)
      ..setFloat(5, CristalPrefs.instance.tint == 0 ? 0 : 0.45)
      ..setFloat(6, snowing ? 1 : 0)
      ..setImageSampler(0, mask)
      ..setImageSampler(1, back);
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_ClockPainter old) => old.mask != mask || old.back != back;
}
