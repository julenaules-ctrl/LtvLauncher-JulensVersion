import 'package:flutter/cupertino.dart' show CupertinoIcons;
/*
 * Cristal - pantalla y reloj. Licencia GPL-3.0.
 */
import 'package:flauncher/liquid/festive.dart';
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
                    leading: const Icon(CupertinoIcons.arrow_left_right),
                    title: Text('Margen lateral: ${prefs.marginX} %', style: style),
                    onPressed: () => prefs.update(x: (prefs.marginX + 1) % 11),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.arrow_up_down),
                    title: Text('Margen arriba y abajo: ${prefs.marginY} %', style: style),
                    onPressed: () => prefs.update(y: (prefs.marginY + 1) % 11),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Pulsa para subir el margen hasta ver entera la fecha. Despues de 10 vuelve a 0.'),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.clock),
                    title: Text('Reloj grande: ${prefs.bigClock ? 'si' : 'no'}', style: style),
                    onPressed: () => prefs.update(clock: !prefs.bigClock),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.textformat_size),
                    title: Text('Tamano del reloj: ${const ['pequeno', 'mediano', 'grande'][prefs.clockSize]}', style: style),
                    onPressed: () => prefs.update(size: (prefs.clockSize + 1) % 3),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.paintbrush),
                    title: Text('Color del cristal: ${CristalPrefs.tintNames[prefs.tint]}', style: style),
                    onPressed: () => prefs.setTint((prefs.tint + 1) % CristalPrefs.tintNames.length),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.gift),
                    title: Text('Fiesta: ${festiveNames[prefs.festive]}', style: style),
                    onPressed: () => prefs.select((prefs.festive + 1) % festiveNames.length),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.checkmark_circle),
                    title: Text('Activada: ${prefs.enabled(prefs.festive) ? 'si' : 'no'}', style: style),
                    onPressed: () => prefs.toggle(prefs.festive),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.calendar_badge_plus),
                    title: Text('Empieza: ${_day(prefs.festive, 0)}', style: style),
                    onPressed: () => prefs.move(prefs.festive, false),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.calendar_badge_minus),
                    title: Text('Termina: ${_day(prefs.festive, 1)}', style: style),
                    onPressed: () => prefs.move(prefs.festive, true),
                  ),
                  FocusableSettingsTile(
                    leading: const Icon(CupertinoIcons.eye),
                    title: Text(prefs.preview == null ? 'Previsualizar' : 'Quitar vista previa', style: style),
                    onPressed: () => prefs.showPreview(prefs.preview == null ? prefs.festive : null),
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

String _day(int i, int end) {
  final d = festiveRange(i, DateTime.now().year)[end];
  return '${d.day}/${d.month}';
}
