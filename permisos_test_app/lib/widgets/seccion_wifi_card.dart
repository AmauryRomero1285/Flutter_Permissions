import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permisos_test_app/models/permission_item.dart';
import 'package:permisos_test_app/services/network_service.dart';
import 'package:permisos_test_app/services/permission_services.dart';
import 'package:permisos_test_app/widgets/permission_action_helper.dart';

class SeccionWifiCard extends StatefulWidget {
  const SeccionWifiCard({
    super.key,
    this.permissionService,
    this.networkService,
  });

  final PermissionService? permissionService;
  final NetworkService? networkService;

  @override
  State<SeccionWifiCard> createState() => _SeccionWifiCardState();
}

class _SeccionWifiCardState extends State<SeccionWifiCard> {
  late final PermissionService _permissionService =
      widget.permissionService ?? PermissionService();
  late final NetworkService _networkService =
      widget.networkService ?? NetworkService();
  WifiInfoData? _info;
  bool _ocupado = false;

  Future<void> _consultarRed() async {
    setState(() => _ocupado = true);
    try {
      final bool permitido = await solicitarPermisoParaAccion(
        context: context,
        permissionService: _permissionService,
        item: const PermisoItem(
          nombre: 'Ubicación para consultar WiFi',
          tipo: 'Peligroso (Runtime)',
          justificacion: 'Android requiere ubicación para permitir consultar el SSID y BSSID de la red WiFi.',
          planAlternativo:
              'Consultar el nombre de la red en los ajustes del dispositivo.',
          permission: Permission.locationWhenInUse,
          icono: Icons.wifi_outlined,
        ),
      );
      if (!permitido || !mounted) return;

      final WifiInfoData info = await _networkService.obtenerInfoWifi();
      if (mounted) setState(() => _info = info);
    } catch (error) {
      if (mounted) mostrarErrorDeAccion(context, error);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  String _valor(String? value) =>
      value?.isNotEmpty == true ? value! : 'No disponible';

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Red WiFi / Internet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _ocupado ? null : _consultarRed,
              icon: const Icon(Icons.wifi),
              label: const Text('Ver red WiFi actual'),
            ),
            if (_info != null) ...[
              const SizedBox(height: 12),
              _DatoRed(label: 'SSID', value: _valor(_info!.ssid)),
              _DatoRed(label: 'BSSID', value: _valor(_info!.bssid)),
              _DatoRed(label: 'IP local', value: _valor(_info!.ip)),
            ],
          ],
        ),
      ),
    );
  }
}

class _DatoRed extends StatelessWidget {
  const _DatoRed({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text('$label: $value'),
    );
  }
}
