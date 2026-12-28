/*
 * Cristal - detalles de fiestas. Licencia GPL-3.0.
 */
import 'dart:math';
import 'package:flutter/material.dart';
import 'cristal_prefs.dart';

const festiveNames = ['Navidad', 'Nochebuena', 'Nochevieja', 'Año Nuevo', 'San Valentin', 'Carnaval', 'Halloween'];

DateTime _easter(int y) {
  final a = y % 19, b = y ~/ 100, c = y % 100;
  final h = (19 * a + b - b ~/ 4 - (b - (b + 8) ~/ 25 + 1) ~/ 3 + 15) % 30;
  final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
  final n = h + l - 7 * ((a + 11 * h + 22 * l) ~/ 451) + 114;
  return DateTime(y, n ~/ 31, n % 31 + 1);
}

List<DateTime> festiveRange(int i, int y) {
  final e = _easter(y);
  final r = [
    [DateTime(y, 12, 8), DateTime(y, 12, 30)],
    [DateTime(y, 12, 24), DateTime(y, 12, 24)],
    [DateTime(y, 12, 31), DateTime(y, 12, 31)],
    [DateTime(y, 1, 1), DateTime(y, 1, 2)],
    [DateTime(y, 2, 13), DateTime(y, 2, 14)],
    [DateTime(y, e.month, e.day - 52), DateTime(y, e.month, e.day - 47)],
    [DateTime(y, 10, 25), DateTime(y, 10, 31)],
  ][i];
  final p = CristalPrefs.instance;
  return [
    DateTime(y, r[0].month, r[0].day + p.shift(i, false)),
    DateTime(y, r[1].month, r[1].day + p.shift(i, true)),
  ];
}

int? activeFestive() {
  final p = CristalPrefs.instance;
  if (p.preview != null) return p.preview;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  // Primero los dias concretos, para que ganen a la Navidad.
  for (final i in const [1, 2, 3, 4, 5, 6, 0]) {
    if (!p.enabled(i)) continue;
    for (final y in [today.year - 1, today.year, today.year + 1]) {
      final r = festiveRange(i, y);
      if (!today.isBefore(r[0]) && !today.isAfter(r[1])) return i;
    }
  }
  return null;
}

bool get snowing => const [0, 1].contains(activeFestive());

class FestiveOverlay extends StatefulWidget {
  const FestiveOverlay({super.key});
  @override
  State<FestiveOverlay> createState() => _FestiveOverlayState();
}

class _FestiveOverlayState extends State<FestiveOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: CristalPrefs.instance,
        builder: (context, _) {
          final f = activeFestive();
          if (f == null || MediaQuery.disableAnimationsOf(context)) {
            _c.stop();
            return const SizedBox.shrink();
          }
          if (!_c.isAnimating) _c.repeat();
          return IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Particles(_c, f))));
        },
      );
}

class _Particles extends CustomPainter {
  _Particles(this.t, this.f) : super(repaint: t);
  final Animation<double> t;
  final int f;

  Paint _fill(int c) => Paint()..color = Color(c);

  void _text(Canvas c, String s, Offset center, double size) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: const Color(0xFFFFFFFF), shadows: const [Shadow(blurRadius: 12)])),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _heart(Canvas c, Offset o, double r, int color) => c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy + r * 2)
        ..cubicTo(o.dx - r * 3.5, o.dy - r, o.dx - r, o.dy - r * 2.5, o.dx, o.dy - r * .5)
        ..cubicTo(o.dx + r, o.dy - r * 2.5, o.dx + r * 3.5, o.dy - r, o.dx, o.dy + r * 2),
      _fill(color));

  void _pumpkin(Canvas c, Offset o, double r, double glow) {
    c.drawCircle(o, r * 1.7, Paint()..color = Color.fromRGBO(255, 150, 20, .18 + .08 * glow)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
    c.drawRect(Rect.fromLTWH(o.dx - r * .1, o.dy - r * 1.15, r * .2, r * .4), _fill(0xFF3E6B2F));
    for (final d in const [-.55, .55, 0.0]) {
      c.drawOval(Rect.fromCenter(center: o + Offset(d * r, 0), width: r * 1.2, height: r * 1.7), _fill(d == 0 ? 0xFFFF8A1F : 0xFFE06B0A));
    }
    final face = _fill(0xFFFFE066);
    for (final d in const [-1.0, 1.0]) {
      c.drawPath(Path()..moveTo(o.dx + d * r * .6, o.dy - r * .05)..lineTo(o.dx + d * r * .15, o.dy - r * .05)..lineTo(o.dx + d * r * .38, o.dy - r * .4)..close(), face);
    }
    final mouth = Path()..moveTo(o.dx - r * .6, o.dy + r * .2);
    for (var i = 1; i <= 6; i++) {
      mouth.lineTo(o.dx - r * .6 + r * .2 * i, o.dy + r * (i.isOdd ? .45 : .25));
    }
    c.drawPath(mouth..quadraticBezierTo(o.dx, o.dy + r * .9, o.dx - r * .6, o.dy + r * .2), face);
  }

  void _confetti(Canvas c, Size s, int n) {
    const colors = [0xFFFFD60A, 0xFF64D2FF, 0xFFFF375F, 0xFF30D158, 0xFFBF5AF2];
    final rnd = Random(3);
    for (var i = 0; i < n; i++) {
      final phase = (rnd.nextDouble() + t.value * (2 + rnd.nextInt(3))) % 1;
      final spin = phase * 40 + i;
      c.save();
      c.translate(rnd.nextDouble() * s.width + sin(spin / 3) * 25, phase * (s.height + 30) - 15);
      c.rotate(spin / 4);
      c.scale(1, cos(spin / 2)); // da la vuelta en el aire
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: i.isEven ? 6 : 4, height: i.isEven ? 12 : 18), const Radius.circular(1.5)), _fill(colors[i % 5]));
      c.restore();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, secs = t.value * 24;
    final clock = CristalPrefs.instance.bigClock ? CristalPrefs.instance.clockRect : Rect.zero;
    final now = DateTime.now();
    if (f < 2) {
      final rnd = Random(7);
      for (var i = 0; i < 60; i++) {
        final phase = (rnd.nextDouble() + t.value * (1 + rnd.nextInt(3))) % 1;
        canvas.drawCircle(Offset(rnd.nextDouble() * w + sin(phase * 9 + i) * 12, phase * h), 1.5 + rnd.nextDouble() * 2.5, _fill(0xB0FFFFFF));
      }
      // Guirnalda de luces.
      for (var i = 0; i <= 24; i++) {
        final o = Offset(w * i / 24, 8 + 10 * sin(i * pi / 4).abs());
        final on = (i + secs.floor()) % 3 != 0;
        final color = const [0xFFFF453A, 0xFFFFD60A, 0xFF30D158, 0xFF64D2FF][i % 4];
        if (on) canvas.drawCircle(o, 11, Paint()..color = Color(color).withAlpha(90)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
        canvas.drawOval(Rect.fromCenter(center: o, width: 7, height: 11), _fill(on ? color : 0xFF555555));
      }
    } else if (f == 2) {
      final left = DateTime(now.year + 1).difference(now);
      final campanadas = now.month == 1 && now.day == 1 && now.hour == 0 && now.minute == 0;
      String two(int v) => '$v'.padLeft(2, '0');
      final msg = campanadas
          ? '¡Feliz ${now.year}!'
          : left.inSeconds <= 12
              ? '${left.inSeconds}'
              : '${left.inDays > 0 ? '${left.inDays} d  ' : ''}${two(left.inHours % 24)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
      _text(canvas, msg, Offset(w / 2, h * .045), left.inSeconds <= 12 ? 48 : 26);
      // Las 12 uvas: en las campanadas desaparece una cada 3 segundos.
      final grapes = campanadas ? max(0, 12 - now.second ~/ 3) : 12;
      final base = Offset(w - 70, h - 110);
      const rows = [5, 4, 2, 1];
      var k = 0;
      for (var row = 0; row < 4; row++) {
        for (var i = 0; i < rows[row]; i++) {
          if (k++ >= grapes) break;
          final o = base + Offset((i - (rows[row] - 1) / 2) * 19, row * 17);
          canvas.drawCircle(o, 11, _fill(0xFF9BCB3C));
          canvas.drawCircle(o + const Offset(-3, -4), 3, _fill(0x99FFFFFF));
        }
      }
      canvas.drawRect(Rect.fromLTWH(base.dx - 2, base.dy - 25, 4, 16), _fill(0xFF7A5230));
    } else if (f == 3) {
      _confetti(canvas, size, 70);
      // Fuegos artificiales.
      for (var k = 0; k < 3; k++) {
        final p = (secs / 4 + k / 3) % 1;
        final o = Offset(w * (.18 + .32 * k), h * (.2 + .08 * (k % 2)));
        final color = const [0xFFFFD60A, 0xFFFF375F, 0xFF64D2FF][k];
        for (var i = 0; i < 18; i++) {
          final d = Offset(cos(i * pi / 9), sin(i * pi / 9)) * (90 * sqrt(p));
          canvas.drawLine(o + d * .8, o + d, Paint()..color = Color(color).withOpacity(1 - p)..strokeWidth = 2.5);
        }
      }
    } else if (f == 4) {
      for (var i = 0; i < 18; i++) {
        final p = (i * .137 + t.value * (1 + i % 2)) % 1;
        _heart(canvas, Offset((i * 137.0) % w + sin(p * 8) * 15, h * (1 - p)), 3.0 + i % 4, i.isEven ? 0xAAFF375F : 0xAAFF8FAB);
      }
      final p = (secs % 12) / 1.6; // flecha de Cupido cada 12 s
      if (p < 1) {
        final o = Offset(-100 + (w + 200) * p, h * .35 - sin(p * pi) * 60);
        final line = Paint()..color = const Color(0xFFFFD9A0)..strokeWidth = 4;
        canvas.drawLine(o - const Offset(80, 0), o, line);
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(o - Offset(80.0 - i * 9, 0), o - Offset(92.0 - i * 9, 10), line);
          canvas.drawLine(o - Offset(80.0 - i * 9, 0), o - Offset(92.0 - i * 9, -10), line);
        }
        _heart(canvas, o + const Offset(6, -3), 5, 0xFFFF375F);
      }
    } else if (f == 5) {
      _confetti(canvas, size, 30);
      if (clock != Rect.zero) {
        // Antifaz apoyado en la esquina superior derecha del reloj.
        canvas.save();
        canvas.translate(clock.right - clock.width * .06, clock.top + clock.height * .2);
        canvas.rotate(.3);
        final r = clock.height * .13;
        final mask = Path()
          ..moveTo(-r * 2, -r * .5)
          ..quadraticBezierTo(-r, -r * 1.3, 0, -r * .5)
          ..quadraticBezierTo(r, -r * 1.3, r * 2, -r * .5)
          ..quadraticBezierTo(r * 1.6, r, r * .7, r * .7)
          ..quadraticBezierTo(0, 0, -r * .7, r * .7)
          ..quadraticBezierTo(-r * 1.6, r, -r * 2, -r * .5)
          ..addOval(Rect.fromCenter(center: Offset(-r, 0), width: r * .8, height: r * .45))
          ..addOval(Rect.fromCenter(center: Offset(r, 0), width: r * .8, height: r * .45))
          ..fillType = PathFillType.evenOdd;
        for (var i = -1; i <= 1; i++) {
          canvas.drawOval(Rect.fromCenter(center: Offset(r * 1.9 + i * r * .35, -r * 1.3), width: r * .35, height: r * 1.5), _fill(const [0xFF30D158, 0xFFFF9F0A, 0xFF0A84FF][i + 1]));
        }
        canvas.drawPath(mask, _fill(0xFF7B2FBF));
        canvas.drawPath(mask, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFFFFD60A));
        canvas.restore();
      }
    } else {
      canvas.drawRect(Offset.zero & size, _fill(0x40100018)); // un poco mas oscuro
      final glow = sin(t.value * 2 * pi * 12);
      _pumpkin(canvas, Offset(55, h - 50), 34, glow);
      _pumpkin(canvas, Offset(120, h - 34), 20, -glow);
      _pumpkin(canvas, Offset(w - 55, h - 46), 28, glow);
      for (var i = 0; i < 3; i++) {
        final p = (t.value * 2 + i * .31) % 1;
        final o = Offset(w * p, h * (.12 + .09 * i) + sin(p * 20) * 20);
        final flap = 8 * sin(secs * 9 + i);
        canvas.drawPath(
            Path()
              ..moveTo(o.dx, o.dy)
              ..quadraticBezierTo(o.dx - 14, o.dy - 12 - flap, o.dx - 28, o.dy - flap)
              ..quadraticBezierTo(o.dx - 12, o.dy - 2, o.dx, o.dy + 8)
              ..quadraticBezierTo(o.dx + 12, o.dy - 2, o.dx + 28, o.dy - flap)
              ..quadraticBezierTo(o.dx + 14, o.dy - 12 - flap, o.dx, o.dy),
            _fill(0xFF0B0610));
      }
    }
  }

  @override
  bool shouldRepaint(_Particles old) => old.f != f;
}
