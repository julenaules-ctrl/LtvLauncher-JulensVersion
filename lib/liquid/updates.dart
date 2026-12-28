/*
 * Cristal - actualizaciones desde GitHub. Licencia GPL-3.0.
 */
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('cristal/update');

/// Numero de compilacion que pone GitHub Actions; 0 en compilaciones locales.
const _build = int.fromEnvironment('CRISTAL_BUILD');

bool _busy = false;

/// Con [manual] a true avisa tambien cuando no hay nada nuevo o falla.
Future<void> checkForUpdate(BuildContext context, {bool manual = false}) async {
  if (_busy || (_build == 0 && !manual)) return;
  _busy = true;
  try {
    final tag = await _channel.invokeMethod<String>('latest');
    final latest = int.tryParse((tag ?? '').replaceFirst('v', '')) ?? 0;
    if (!context.mounted) return;
    if (latest <= _build) {
      if (manual) await _message(context, 'Ya tienes la ultima version (v$_build).');
      return;
    }
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hay una version nueva'),
        content: Text('Tienes la v$_build y esta disponible la v$latest.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Ahora no')),
          TextButton(autofocus: true, onPressed: () => Navigator.pop(context, true), child: const Text('Actualizar')),
        ],
      ),
    );
    if (accepted != true || !context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('Descargando...')));
    await _channel.invokeMethod('install');
  } on PlatformException catch (e) {
    if (!context.mounted) return;
    if (e.code == 'PERMISSION') {
      await _message(context,
          'Activa Cristal en Ajustes > Mi Fire TV > Opciones de desarrollador > Instalar apps desconocidas, y vuelve a buscar.');
    } else if (manual || e.code == 'INSTALL') {
      await _message(context, 'No se ha podido actualizar. Revisa la conexion.');
    }
  } on MissingPluginException {
    // En las pruebas no hay parte nativa.
  } finally {
    _busy = false;
  }
}

Future<void> _message(BuildContext context, String text) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(text),
        actions: [TextButton(autofocus: true, onPressed: () => Navigator.pop(context), child: const Text('Vale'))],
      ),
    );
