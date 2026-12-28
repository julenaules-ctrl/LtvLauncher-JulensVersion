/*
 * Cristal - cristal liquido sobre el fondo de pantalla.
 * Basado en LTvLauncher / FLauncher. Licencia GPL-3.0.
 */
import 'cristal_prefs.dart';
import 'festive.dart';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Texturas del fondo a tamano de pantalla, compartidas por todos los cristales.
class LiquidTextures {
  final ui.Image sharp;
  final ui.Image soft;
  final Size screen;
  LiquidTextures(this.sharp, this.soft, this.screen);
}

class Liquid {
  static final ValueNotifier<LiquidTextures?> textures = ValueNotifier(null);
  static ui.FragmentProgram? program;

  static Future<void> load() async {
    try {
      program ??= await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
    } catch (e) {
      // Sin sombreador se usa un cristal translucido sencillo.
      debugPrint('Liquid glass no disponible: $e');
    }
  }
}

class LiquidGlass extends StatefulWidget {
  final Widget child;
  final double radius;
  final double bezel;
  final double strength;
  final double frost;

  const LiquidGlass({
    super.key,
    required this.child,
    this.radius = 22,
    this.bezel = 18,
    this.strength = 26,
    this.frost = 0.35,
  });

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  ui.FragmentShader? _shader;
  Listenable _repaint = Liquid.textures;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Hay que repintar al desplazarse cualquier lista contenedora.
    final List<Listenable> sources = [Liquid.textures];
    ScrollableState? scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      sources.add(scrollable.position);
      scrollable = Scrollable.maybeOf(scrollable.context);
    }
    _repaint = Listenable.merge(sources);
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  // El sombreador se carga despues que las primeras tarjetas: se crea al llegar las texturas.
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: Liquid.textures,
        child: widget.child,
        builder: (context, _, child) => _LiquidPaint(
          shader: _shader ??= Liquid.program?.fragmentShader(),
          repaint: _repaint,
          radius: widget.radius,
          bezel: widget.bezel,
          strength: widget.strength,
          frost: widget.frost,
          child: child!,
        ),
      );
}

class _LiquidPaint extends SingleChildRenderObjectWidget {
  final ui.FragmentShader? shader;
  final Listenable repaint;
  final double radius, bezel, strength, frost;

  const _LiquidPaint({
    required this.shader,
    required this.repaint,
    required this.radius,
    required this.bezel,
    required this.strength,
    required this.frost,
    required super.child,
  });

  @override
  _RenderLiquid createRenderObject(BuildContext context) => _RenderLiquid(this);

  @override
  void updateRenderObject(BuildContext context, _RenderLiquid renderObject) => renderObject.config = this;
}

class _RenderLiquid extends RenderProxyBox {
  _LiquidPaint _config;
  _RenderLiquid(this._config);

  set config(_LiquidPaint value) {
    if (attached && value.repaint != _config.repaint) {
      _config.repaint.removeListener(markNeedsPaint);
      value.repaint.addListener(markNeedsPaint);
    }
    _config = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _config.repaint.addListener(markNeedsPaint);
    CristalPrefs.instance.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _config.repaint.removeListener(markNeedsPaint);
    CristalPrefs.instance.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    final rect = offset & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(_config.radius));
    final shader = _config.shader;
    final textures = Liquid.textures.value;

    if (shader != null && textures != null) {
      final origin = localToGlobal(Offset.zero);
      final values = <double>[
        size.width, size.height,
        origin.dx, origin.dy,
        textures.screen.width, textures.screen.height,
        _config.radius, _config.bezel, _config.strength, _config.frost,
      ];
      for (var i = 0; i < values.length; i++) {
        shader.setFloat(i, values[i]);
      }
      shader.setImageSampler(0, textures.sharp);
      shader.setImageSampler(1, textures.soft);
      canvas.save();
      canvas.translate(offset.dx, offset.dy);
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
      canvas.restore();
    } else {
      canvas.drawRRect(rrect, Paint()..color = const Color(0x40FFFFFF));
      canvas.drawRRect(
          rrect.deflate(0.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0x80FFFFFF));
    }
    final tint = CristalPrefs.instance.tintColor;
    if (tint != null) canvas.drawRRect(rrect, Paint()..color = tint);
    super.paint(context, offset);
    if (snowing && size.width > 60) {
      // Nieve acumulada sobre la tarjeta.
      final top = rect.top, l = rect.left + _config.radius * .5, w = size.width - _config.radius;
      final cap = Path()..moveTo(l, top + 2);
      for (var i = 0; i < 5; i++) {
        cap.quadraticBezierTo(l + w * (i + .5) / 5, top - (i.isEven ? 9 : 5), l + w * (i + 1) / 5, top + 1);
      }
      cap.quadraticBezierTo(l + w / 2, top + 6, l, top + 2);
      context.canvas.drawPath(cap, Paint()..color = const Color(0xE6FFFFFF));
    }
  }
}
