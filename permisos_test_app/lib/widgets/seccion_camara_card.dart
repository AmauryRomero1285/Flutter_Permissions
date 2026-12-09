import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permisos_test_app/models/permission_item.dart';
import 'package:permisos_test_app/services/camera_service.dart';
import 'package:permisos_test_app/services/permission_services.dart';
import 'package:permisos_test_app/widgets/permission_action_helper.dart';

class SeccionCamaraCard extends StatefulWidget {
  const SeccionCamaraCard({
    super.key,
    this.permissionService,
    this.cameraService,
  });

  final PermissionService? permissionService;
  final CameraService? cameraService;

  @override
  State<SeccionCamaraCard> createState() => _SeccionCamaraCardState();
}

class _SeccionCamaraCardState extends State<SeccionCamaraCard> {
  late final PermissionService _permissionService =
      widget.permissionService ?? PermissionService();
  late final CameraService _cameraService =
      widget.cameraService ?? CameraService();
  File? _foto;
  bool _ocupado = false;

  Future<void> _tomarFoto() async {
    setState(() => _ocupado = true);
    try {
      final bool permitido = await solicitarPermisoParaAccion(
        context: context,
        permissionService: _permissionService,
        item: const PermisoItem(
          nombre: 'Cámara',
          tipo: 'Peligroso (Runtime)',
          justificacion: 'Se necesita la cámara para tomar una fotografía.',
          planAlternativo: 'Continuar sin tomar una fotografía.',
          permission: Permission.camera,
          icono: Icons.camera_alt_outlined,
        ),
      );
      if (!permitido || !mounted) return;

      final File? foto = await _cameraService.tomarFoto();
      if (!mounted || foto == null) return;
      setState(() => _foto = foto);
    } catch (error) {
      if (mounted) mostrarErrorDeAccion(context, error);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cámara', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _ocupado ? null : _tomarFoto,
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Tomar foto'),
            ),
            if (_foto != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  _foto!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
