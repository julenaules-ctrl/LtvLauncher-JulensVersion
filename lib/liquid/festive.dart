/*
 * Cristal - detalles de fiestas. Licencia GPL-3.0.
 */
import 'dart:math';
import 'package:flutter/material.dart';
import 'cristal_prefs.dart';

const festiveNames = ['Navidad', 'Nochebuena', 'Nochevieja', 'Año Nuevo', 'San Valentin', 'Carnaval', 'Halloween', 'Reyes Magos', 'Dia de la Paz', 'Fallas', 'Dia del Padre', 'Primavera', 'Semana Santa', 'Santa Faz', 'Dia de la Tierra', 'Dia del Libro', 'Star Wars', 'Dia de la Madre', 'Hogueras', 'Nit de Sant Joan', 'La Crema', 'Verano', 'Virgen del Carmen', 'Virgen del Remedio', 'Misteri d Elx', 'Tomatina', 'Vuelta al cole', 'Dia del Programador', '9 d Octubre', 'Moros y Cristianos', 'Hispanidad', 'Todos los Santos', 'Black Friday', 'Constitucion', 'Santos Inocentes'];

const _extra = [
  ['1.5', '1.6', '¿Carbón? Algo habrás hecho...', '👑🐫🎁⭐', '2'],
  ['1.30', '1.30', 'Paz y amor (y el mando para mi)', '🕊🌿🤍', '1'],
  ['3.15', '3.19', '¡Bones Falles! Ojo con los petardos', '🔥🎆💥🧨', '1'],
  ['3.19', '3.19', 'Papá, hoy eliges tú la peli. Hoy.', '👔🏆☕', '0'],
  ['3.20', '3.22', 'La primavera la sangre altera... y la alergia', '🌸🌼🦋🐝', '0'],
  ['P-7', 'P0', 'Feliz Semana Santa y feliz mona', '🐣🥚🌿🍫', '0'],
  ['P+11', 'P+11', 'A la Peregrina: caña, rollito y a andar', '🥾🍩🥖🌿', '2'],
  ['4.22', '4.22', 'Solo hay un planeta. Apaga la luz, crack', '🌍🌱🍃', '0'],
  ['4.23', '4.23', 'Lee un libro. La tele no se va a ofender', '📚🌹📖', '0'],
  ['5.4', '5.4', 'Que la Fuerza te acompañe al sofá', '🚀⭐🌌✨', '2'],
  ['W5.7.1', 'W5.7.1', 'Llama a tu madre antes de darle al play', '💐🌷💖', '1'],
  ['6.20', '6.22', '¡Fogueres! Que arda Alicante (con control)', '🔥🎇🎶🥁', '1'],
  ['6.23', '6.23', 'Salta las olas y pide tres deseos', '🌊🌙🔥✨', '1'],
  ['6.24', '6.24', '¡Banyà! Toca mojarse con los bomberos', '🚒💦🔥', '0'],
  ['7.1', '7.15', 'Modo verano: ventilador y horchata', '🌞🍉🍦🌴', '2'],
  ['7.16', '7.16', 'Buena mar, marineros de sofá', '⚓⛵🐟🌊', '2'],
  ['8.5', '8.5', 'Felices fiestas, Alicante', '💐🔔🌼', '0'],
  ['8.14', '8.15', 'Elche está de Misteri', '🌴🔔✨', '0'],
  ['W8.3.4', 'W8.3.4', 'Hoy se tira tomate, no el mando', '🍅💦', '0'],
  ['9.7', '9.12', 'Se acabó lo bueno. Ánimo, campeón', '🎒📏📓🍎', '0'],
  ['9.13', '9.13', 'Funciona y no sabes por qué. No lo toques', '💻☕🐛', '0'],
  ['10.9', '10.9', '¡Visca la mocadorà!', '🌹🍬🎉', '0'],
  ['10.11', '10.15', '¡Al desembarco! Pólvora y fiesta en El Campello', '⚔🛡🌙⛵', '2'],
  ['10.12', '10.12', 'Feliz 12 de octubre: puente y manta', '🌍⛵✨', '2'],
  ['11.1', '11.1', 'Huesos de santo para los vivos', '🕯🌼🍂', '0'],
  ['W11.4.4', 'W11.4.4', 'Tu cartera te ha pedido que no mires', '🛍💸🏷', '0'],
  ['12.6', '12.6', 'Puente sagrado: derecho a no hacer nada', '📜🛋😴', '0'],
  ['12.28', '12.28', 'Tienes un monigote en la espalda. ¿Picaste?', '🤡🃏😜', '2'],
];
const _messages = ['Feliz Navidad. El turrón duro es bajo tu responsabilidad', 'Feliz Nochebuena: sonríe cuando pregunten por tu pareja', 'Feliz salida: 12 uvas, sin atragantarse', 'Año nuevo, mismo sofá. ¡Felicidades!', 'Suerte con tu San Valentín (la vas a necesitar)', 'Disfruta Carnaval, que nadie te reconozca', 'Feliz Halloween. No mires detrás de ti'];

DateTime _date(String c, int y) {
  if (c.startsWith('P')) {
    final e = _easter(y);
    return DateTime(y, e.month, e.day + int.parse(c.substring(1)));
  }
  final n = c.replaceAll('W', '').split('.').map(int.parse).toList();
  if (!c.startsWith('W')) return DateTime(y, n[0], n[1]);
  // n-esimo dia de la semana del mes (Black Friday: jueves + 1)
  final first = DateTime(y, n[0], 1);
  final day = 1 + (n[1] - first.weekday) % 7 + 7 * (n[2] - 1);
  return DateTime(y, n[0], n[0] == 11 ? day + 1 : day);
}

DateTime _easter(int y) {
  final a = y % 19, b = y ~/ 100, c = y % 100;
  final h = (19 * a + b - b ~/ 4 - (b - (b + 8) ~/ 25 + 1) ~/ 3 + 15) % 30;
  final l = (32 + 2 * (b % 4) + 2 * (c ~/ 4) - h - c % 4) % 7;
  final n = h + l - 7 * ((a + 11 * h + 22 * l) ~/ 451) + 114;
  return DateTime(y, n ~/ 31, n % 31 + 1);
}

List<DateTime> festiveRange(int i, int y) {
  final e = _easter(y);
  final r = i >= 7
      ? [_date(_extra[i - 7][0], y), _date(_extra[i - 7][1], y)]
      : [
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
  // Si coinciden varias, gana la que dura menos.
  int? best;
  var length = 999;
  for (var i = 0; i < festiveNames.length; i++) {
    if (!p.enabled(i)) continue;
    for (final y in [today.year - 1, today.year, today.year + 1]) {
      final r = festiveRange(i, y);
      final d = r[1].difference(r[0]).inDays;
      if (!today.isBefore(r[0]) && !today.isAfter(r[1]) && d < length) {
        best = i;
        length = d;
      }
    }
  }
  return best;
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

  void _emoji(Canvas c, String s, Offset o, double size, [double angle = 0]) {
    final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(fontSize: size)), textDirection: TextDirection.ltr)..layout();
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(angle);
    tp.paint(c, Offset(-tp.width / 2, -tp.height / 2));
    c.restore();
  }

  void _generic(Canvas c, Size s) {
    final e = _extra[f - 7];
    final icons = e[3].runes.map(String.fromCharCode).toList();
    final motion = e[4];
    final rnd = Random(f);
    for (var i = 0; i < 16; i++) {
      final p = (rnd.nextDouble() + t.value * (1 + rnd.nextInt(2))) % 1;
      final lane = rnd.nextDouble();
      final sway = sin(p * 12 + i) * 18;
      final o = motion == '2'
          ? Offset(p * (s.width + 80) - 40, lane * s.height * .85 + sway)
          : Offset(lane * s.width + sway, (motion == '1' ? 1 - p : p) * (s.height + 60) - 30);
      _emoji(c, icons[i % icons.length], o, 14 + rnd.nextDouble() * 12, sin(p * 9 + i) * .35);
    }
    // Protagonista con halo, abajo a la derecha.
    final o = Offset(s.width - 70, s.height - 78 + sin(t.value * 2 * pi * 8) * 7);
    c.drawCircle(o, 52, Paint()..color = const Color(0x55FFFFFF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22));
    _emoji(c, icons.first, o, 58, sin(t.value * 2 * pi * 6) * .12);
  }

  void _message(Canvas c, Size s) {
    final tp = TextPainter(
      text: TextSpan(text: f < 7 ? _messages[f] : _extra[f - 7][2], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFFFFFFFF))),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: s.width * .7);
    final center = Offset(s.width / 2, s.height - 30 + sin(t.value * 2 * pi * 6) * 3);
    final pill = RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: tp.width + 36, height: tp.height + 16), const Radius.circular(30));
    c.drawRRect(pill, _fill(0x88101018));
    c.drawRRect(pill, Paint()..style = PaintingStyle.stroke..color = const Color(0x77FFFFFF));
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    f < 7 ? _special(canvas, size) : _generic(canvas, size);
    _message(canvas, size);
  }

  void _special(Canvas canvas, Size size) {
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
