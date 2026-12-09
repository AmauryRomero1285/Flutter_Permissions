import 'dart:async';

import 'package:flutter/material.dart';

import 'package:permisos_test_app/models/permission_item.dart';
import 'package:permisos_test_app/services/permission_services.dart';

Future<bool> solicitarPermisoParaAccion({
  required BuildContext context,
  required PermissionService permissionService,
  required PermisoItem item,
}) async {
  final ResultadoGestionPermiso resultado = await permissionService
      .solicitarConFlujoEducativo(context: context, item: item);

  if (!context.mounted) return false;
  if (resultado == ResultadoGestionPermiso.concedido ||
      resultado == ResultadoGestionPermiso.noRequiereRuntime) {
    return true;
  }

  final bool bloqueado =
      resultado == ResultadoGestionPermiso.bloqueadoPermanente;
  final String mensaje = bloqueado
      ? '${item.nombre} está bloqueado. Habilítalo en Ajustes.'
      : 'No se concedió ${item.nombre}. Plan alternativo: ${item.planAlternativo}';
  final SnackBar snackBar = SnackBar(
    content: Text(mensaje),
    action: bloqueado
        ? SnackBarAction(
            label: 'Ajustes',
            onPressed: () => unawaited(permissionService.abrirAjustesApp()),
          )
        : null,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
  return false;
}

void mostrarErrorDeAccion(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('No se pudo completar la acción: $error')),
  );
}
