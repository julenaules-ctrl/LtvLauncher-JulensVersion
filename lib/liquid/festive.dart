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

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final snow = f < 2;
    const palettes = {
      2: [0xFFFFD60A, 0xFFFFFFFF],
      3: [0xFFFFD60A, 0xFF64D2FF, 0xFFFF375F],
      4: [0xFFFF375F, 0xFFFF8FAB],
      5: [0xFFBF5AF2, 0xFF30D158, 0xFFFF9F0A, 0xFF0A84FF],
      6: [0xFFFF9F0A, 0xFF8E44AD],
    };
    final colors = palettes[f] ?? [0xFFFFFFFF];
    for (var i = 0; i < (snow ? 60 : 28); i++) {
      final speed = 1 + rnd.nextInt(3);
      final phase = (rnd.nextDouble() + t.value * speed) % 1;
      final x = rnd.nextDouble() * size.width + sin((phase * 3 + i) * pi) * 12;
      final y = (f == 4 ? 1 - phase : phase) * (size.height + 20) - 10;
      final r = 1.5 + rnd.nextDouble() * 2.5;
      final paint = Paint()..color = Color(colors[i % colors.length]).withAlpha(170);
      if (f == 4) {
        final heart = Path()
          ..moveTo(x, y + r * 2)
          ..cubicTo(x - r * 3.5, y - r, x - r, y - r * 2.5, x, y - r * .5)
          ..cubicTo(x + r, y - r * 2.5, x + r * 3.5, y - r, x, y + r * 2);
        canvas.drawPath(heart, paint);
      } else {
        canvas.drawCircle(Offset(x, y), r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Particles old) => old.f != f;
}
