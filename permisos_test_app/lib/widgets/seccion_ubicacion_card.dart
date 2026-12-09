import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permisos_test_app/models/permission_item.dart';
import 'package:permisos_test_app/services/location_service.dart';
import 'package:permisos_test_app/services/permission_services.dart';
import 'package:permisos_test_app/widgets/permission_action_helper.dart';

class SeccionUbicacionCard extends StatefulWidget {
  const SeccionUbicacionCard({
    super.key,
    this.permissionService,
    this.locationService,
  });

  final PermissionService? permissionService;
  final LocationService? locationService;

  @override
  State<SeccionUbicacionCard> createState() => _SeccionUbicacionCardState();
}

class _SeccionUbicacionCardState extends State<SeccionUbicacionCard> {
  late final PermissionService _permissionService =
      widget.permissionService ?? PermissionService();
  late final LocationService _locationService =
      widget.locationService ?? LocationService();
  Position? _position;
  bool _ocupado = false;

  Future<void> _obtenerCoordenadas() async {
    setState(() => _ocupado = true);
    try {
      final bool permitido = await solicitarPermisoParaAccion(
        context: context,
        permissionService: _permissionService,
        item: const PermisoItem(
          nombre: 'Ubicación',
          tipo: 'Peligroso (Runtime)',
          justificacion: 'Se necesita la ubicación precisa del dispositivo para obtener las coordenadas GPS.',
          planAlternativo: 'Ingresar la ubicación manualmente.',
          permission: Permission.locationWhenInUse,
          icono: Icons.location_on_outlined,
        ),
      );
      if (!permitido || !mounted) return;

      final Position position = await _locationService
          .obtenerCoordenadasActuales();
      if (mounted) setState(() => _position = position);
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
            Text('Ubicación', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _ocupado ? null : _obtenerCoordenadas,
              icon: const Icon(Icons.my_location),
              label: const Text('Obtener coordenadas'),
            ),
            if (_position != null) ...[
              const SizedBox(height: 12),
              Text('Latitud: ${_position!.latitude.toStringAsFixed(6)}'),
              Text('Longitud: ${_position!.longitude.toStringAsFixed(6)}'),
              Text('Precisión: ${_position!.accuracy.toStringAsFixed(1)} m'),
            ],
          ],
        ),
      ),
    );
  }
}
