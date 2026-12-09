import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permisos_test_app/models/permission_item.dart';

enum ResultadoGestionPermiso {
  concedido,
  denegadoTemporal,
  bloqueadoPermanente,
  canceladoEnDialogo,
  noRequiereRuntime,
}

class PermissionService {
  /// Consulta el estado actual de un permiso y devuelve una etiqueta legible.
  Future<String> obtenerEstadoLegible(Permission? permission) async {
    if (permission == null) {
      return 'Normal (Otorgado al instalar)';
    }

    final status = await permission.status;
    return formatearEstado(status);
  }

  String formatearEstado(PermissionStatus status) {
    if (status.isGranted) return 'Otorgado (Granted)';
    if (status.isLimited) return 'Limitado (Limited)';
    if (status.isPermanentlyDenied) {
      return 'Bloqueado permanente (PermanentlyDenied)';
    }
    if (status.isRestricted) return 'Restringido (Restricted)';
    return 'Denegado / Pendiente (Denied)';
  }

  /// Ejecuta el flujo completo:
  /// 1. Verificar estado -> 2. Diálogo educativo -> 3. Solicitud nativa -> 4. Resultado
  Future<ResultadoGestionPermiso> solicitarConFlujoEducativo({
    required BuildContext context,
    required PermisoItem item,
  }) async {
    if (item.permission == null) {
      return ResultadoGestionPermiso.noRequiereRuntime;
    }

    final Permission permiso = item.permission!;
    final PermissionStatus estadoActual = await permiso.status;

    if (estadoActual.isGranted || estadoActual.isLimited) {
      return ResultadoGestionPermiso.concedido;
    }

    if (estadoActual.isPermanentlyDenied || estadoActual.isRestricted) {
      return ResultadoGestionPermiso.bloqueadoPermanente;
    }

    if (!context.mounted) {
      return ResultadoGestionPermiso.canceladoEnDialogo;
    }

    final bool? continuar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Permiso de ${item.nombre}'),
        content: Text(
          '${item.justificacion}\n\n'
          'Si decides no otorgarlo, podrás usar: ${item.planAlternativo}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (continuar != true) {
      return ResultadoGestionPermiso.canceladoEnDialogo;
    }

    final PermissionStatus resultado = await permiso.request();

    if (resultado.isGranted || resultado.isLimited) {
      return ResultadoGestionPermiso.concedido;
    }

    if (resultado.isPermanentlyDenied || resultado.isRestricted) {
      return ResultadoGestionPermiso.bloqueadoPermanente;
    }

    return ResultadoGestionPermiso.denegadoTemporal;
  }

  /// Abre los ajustes de la aplicación en el sistema operativo.
  Future<bool> abrirAjustesApp() {
    return openAppSettings();
  }
}