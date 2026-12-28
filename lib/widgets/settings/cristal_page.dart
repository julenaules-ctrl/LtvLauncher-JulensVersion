/*
 * Cristal - pantalla y reloj. Licencia GPL-3.0.
 */
import 'package:flauncher/liquid/cristal_prefs.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';

class CristalPage extends StatelessWidget {
  static const String routeName = "cristal_panel";

  const CristalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final prefs = CristalPrefs.instance;
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) => Column(
        children: [
          Text('Pantalla y reloj', style: Theme.of(context).textTheme.titleLarge),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  FocusableSettingsTile(
                    autofocus: true,
                    leading: const Icon(Icons.swap_horiz),
                    title: Text('Margen lateral: ${prefs.marginX} %', style: style),
                    onPressed: () => prefs.update(x: (prefs.marginX + 1) % 11),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(Icons.swap_vert),
                    title: Text('Margen arriba y abajo: ${prefs.marginY} %', style: style),
                    onPressed: () => prefs.update(y: (prefs.marginY + 1) % 11),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Pulsa para subir el margen hasta ver entera la fecha. Despues de 10 vuelve a 0.'),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(Icons.schedule),
                    title: Text('Reloj grande: ${prefs.bigClock ? 'si' : 'no'}', style: style),
                    onPressed: () => prefs.update(clock: !prefs.bigClock),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(Icons.format_size),
                    title: Text('Tamano del reloj: ${const ['pequeno', 'mediano', 'grande'][prefs.clockSize]}', style: style),
                    onPressed: () => prefs.update(size: (prefs.clockSize + 1) % 3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
