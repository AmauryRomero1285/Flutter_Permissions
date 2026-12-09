import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permisos_test_app/models/permission_item.dart';
import 'package:permisos_test_app/services/audio_service.dart';
import 'package:permisos_test_app/services/permission_services.dart';
import 'package:permisos_test_app/widgets/permission_action_helper.dart';

class SeccionMicrofonoCard extends StatefulWidget {
  const SeccionMicrofonoCard({
    super.key,
    this.permissionService,
    this.audioService,
  });

  final PermissionService? permissionService;
  final AudioService? audioService;

  @override
  State<SeccionMicrofonoCard> createState() => _SeccionMicrofonoCardState();
}

class _SeccionMicrofonoCardState extends State<SeccionMicrofonoCard> {
  late final PermissionService _permissionService =
      widget.permissionService ?? PermissionService();
  late final AudioService _audioService = widget.audioService ?? AudioService();
  bool _ocupado = false;
  String? _rutaArchivo;

  @override
  void dispose() {
    if (widget.audioService == null) unawaited(_audioService.dispose());
    super.dispose();
  }

  Future<void> _alternarGrabacion() async {
    if (_ocupado) return;
    setState(() => _ocupado = true);
    try {
      if (_audioService.estaGrabando) {
        final String? ruta = await _audioService.detenerGrabacion();
        if (mounted) setState(() => _rutaArchivo = ruta);
      } else {
        final bool permitido = await solicitarPermisoParaAccion(
          context: context,
          permissionService: _permissionService,
          item: const PermisoItem(
            nombre: 'Micrófono',
            tipo: 'Peligroso (Runtime)',
            justificacion:
                'Se necesita el micrófono para grabar una nota de audio.',
            planAlternativo: 'Registrar la nota como texto.',
            permission: Permission.microphone,
            icono: Icons.mic_none_outlined,
          ),
        );
        if (!permitido || !mounted) return;

        await _audioService.iniciarGrabacion();
        if (mounted) setState(() => _rutaArchivo = null);
      }
    } catch (error) {
      if (mounted) mostrarErrorDeAccion(context, error);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool estaGrabando = _audioService.estaGrabando;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Micrófono', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  estaGrabando ? Icons.fiber_manual_record : Icons.mic_none,
                  color: estaGrabando ? Colors.red : null,
                ),
                const SizedBox(width: 8),
                Text(estaGrabando ? 'Grabando' : 'Detenido'),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _ocupado ? null : _alternarGrabacion,
              icon: Icon(estaGrabando ? Icons.stop : Icons.mic),
              label: Text(estaGrabando ? 'Detener grabación' : 'Grabar audio'),
            ),
            if (_rutaArchivo != null) ...[
              const SizedBox(height: 8),
              SelectableText('Archivo: $_rutaArchivo'),
            ],
          ],
        ),
      ),
    );
  }
}
