/*
 * Cristal - subir el fondo desde el movil (misma red). Licencia GPL-3.0.
 */
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

const _maxBytes = 25 * 1024 * 1024;

/// El servidor solo esta abierto mientras se muestra este dialogo.
class UploadDialog extends StatefulWidget {
  const UploadDialog({super.key});

  @override
  State<UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<UploadDialog> {
  HttpServer? _server;
  String? _url;
  String _status = 'Preparando...';
  final String _token = List.generate(8, (_) => 'abcdefghjkmnpqrstuvwxyz23456789'[Random.secure().nextInt(31)]).join();

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
      if (interfaces.isEmpty) throw const SocketException('Sin red');
      final wifi = interfaces.firstWhere((i) => i.name.startsWith('wlan'), orElse: () => interfaces.first);
      final server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
      if (!mounted) {
        await server.close(force: true);
        return;
      }
      _server = server;
      server.listen(_handle);
      setState(() {
        _url = 'http://${wifi.addresses.first.address}:${server.port}/$_token';
        _status = 'Escanea el codigo con el movil, en la misma red wifi.';
      });
    } catch (e) {
      if (mounted) setState(() => _status = 'No hay conexion wifi.');
    }
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      if (request.uri.path != '/$_token') {
        response.statusCode = HttpStatus.notFound;
      } else if (request.method == 'GET') {
        response.headers.contentType = ContentType('text', 'html', charset: 'utf-8');
        response.add(utf8.encode(await rootBundle.loadString('assets/cristal/subir.html')));
      } else if (request.method == 'POST') {
        final builder = BytesBuilder(copy: false);
        await for (final chunk in request) {
          builder.add(chunk);
          if (builder.length > _maxBytes) throw const FormatException('Demasiado grande');
        }
        final bytes = builder.takeBytes();
        final length = int.parse(request.headers.value('x-photo-length') ?? '0');
        if (length <= 0 || length > bytes.length) throw const FormatException('Datos incompletos');
        final photo = Uint8List.sublistView(bytes, 0, length);
        final subject = length < bytes.length ? Uint8List.sublistView(bytes, length) : null;
        if (!_isImage(photo) || (subject != null && !_isImage(subject))) {
          throw const FormatException('No es una imagen');
        }
        if (!mounted) return;
        await context.read<WallpaperService>().saveUpload(photo, subject);
        if (mounted) setState(() => _status = 'Fondo cambiado. Puedes cerrar esta ventana.');
        response.write('ok');
      }
    } catch (e) {
      response.statusCode = HttpStatus.badRequest;
    }
    await response.close();
  }

  static bool _isImage(Uint8List b) =>
      b.length > 8 && ((b[0] == 0xFF && b[1] == 0xD8) || (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E));

  @override
  void dispose() {
    _server?.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Subir desde el movil'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_url != null) ...[
                  Container(
                    width: 180,
                    height: 180,
                    color: Colors.white,
                    child: QrImageView(data: _url!, size: 180),
                  ),
                  const SizedBox(height: 8),
                  Text(_url!),
                ],
                const SizedBox(height: 8),
                Text(_status, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        actions: [TextButton(autofocus: true, onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      );
}
