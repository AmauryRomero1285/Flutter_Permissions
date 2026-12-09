import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:permisos_test_app/models/permission_item.dart';
import 'package:permisos_test_app/services/permission_services.dart';
import 'package:permisos_test_app/screens/funcionalidades_permisos_screen.dart';

class PermisosHomeScreen extends StatefulWidget {
  const PermisosHomeScreen({super.key});

  @override
  State<PermisosHomeScreen> createState() => _PermisosHomeScreenState();
}

class _PermisosHomeScreenState extends State<PermisosHomeScreen>
    with WidgetsBindingObserver {
  final PermissionService _permissionService = PermissionService();

  final List<PermisoItem> _items = const [
    PermisoItem(
      nombre: 'Cámara',
      tipo: 'Peligroso (Runtime)',
      justificacion: 'Capturar evidencia visual o escanear códigos QR.',
      planAlternativo: 'Ingreso manual de folio o selección desde galería.',
      permission: Permission.camera,
      icono: Icons.camera_alt_outlined,
    ),
    PermisoItem(
      nombre: 'Micrófono',
      tipo: 'Peligroso (Runtime)',
      justificacion: 'Grabar notas de voz o dictar observaciones.',
      planAlternativo: 'Captura de texto mediante teclado.',
      permission: Permission.microphone,
      icono: Icons.mic_none_outlined,
    ),
    PermisoItem(
      nombre: 'Ubicación (Precisa / Aproximada)',
      tipo: 'Peligroso (Runtime)',
      justificacion: 'Obtener coordenadas para reportes o sucursales cercanas.',
      planAlternativo: 'Selección manual de ubicación en el mapa.',
      permission: Permission.locationWhenInUse,
      icono: Icons.location_on_outlined,
    ),
    PermisoItem(
      nombre: 'Internet',
      tipo: 'Normal',
      justificacion: 'Sincronizar datos con servicios y APIs en la nube.',
      planAlternativo: 'Operación en modo local / offline-first.',
      permission: null,
      icono: Icons.wifi_outlined,
    ),
  ];

  final Map<String, String> _estados = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refrescarEstados();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refrescarEstados();
    }
  }

  Future<void> _refrescarEstados() async {
    final Map<String, String> nuevosEstados = {};
    for (final item in _items) {
      nuevosEstados[item.nombre] = await _permissionService
          .obtenerEstadoLegible(item.permission);
    }

    if (mounted) {
      setState(() {
        _estados
          ..clear()
          ..addAll(nuevosEstados);
      });
    }
  }

  Future<void> _manejarPrueba(PermisoItem item) async {
    final resultado = await _permissionService.solicitarConFlujoEducativo(
      context: context,
      item: item,
    );

    await _refrescarEstados();
    if (!mounted) return;

    switch (resultado) {
      case ResultadoGestionPermiso.noRequiereRuntime:
        _mostrarMensaje(
          'INTERNET es un permiso normal; el sistema lo otorga al instalar.',
        );
        break;
      case ResultadoGestionPermiso.concedido:
        _mostrarMensaje(
          '${item.nombre} disponible. Listo para ejecutar acción.',
        );
        break;
      case ResultadoGestionPermiso.canceladoEnDialogo:
        _mostrarMensaje(
          'Solicitud cancelada. Plan alternativo: ${item.planAlternativo}',
        );
        break;
      case ResultadoGestionPermiso.denegadoTemporal:
        _mostrarMensaje(
          '${item.nombre} denegado. Se activa plan alternativo: ${item.planAlternativo}',
        );
        break;
      case ResultadoGestionPermiso.bloqueadoPermanente:
        _mostrarSnackBarAjustes(item.nombre);
        break;
    }
  }

  void _mostrarSnackBarAjustes(String nombrePermiso) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$nombrePermiso bloqueado. Habilítalo en Ajustes.'),
        action: SnackBarAction(
          label: 'Ajustes',
          onPressed: () => _permissionService.abrirAjustesApp(),
        ),
      ),
    );
  }

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test de Permisos - Semana 13'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FuncionalidadesPermisosScreen(),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Probar funciones'),
          ),
          IconButton(
            onPressed: _refrescarEstados,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar estados',
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = _items[index];
          final estadoTexto = _estados[item.nombre] ?? 'Consultando...';
          final esOtorgado =
              estadoTexto.startsWith('Otorgado') ||
              estadoTexto.startsWith('Normal');

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(item.icono, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nombre,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${item.tipo} • $estadoTexto',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: esOtorgado
                                        ? Colors.green.shade700
                                        : Colors.orange.shade800,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item.justificacion),
                  const SizedBox(height: 4),
                  Text(
                    'Plan alternativo: ${item.planAlternativo}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonal(
                      onPressed: () => _manejarPrueba(item),
                      child: const Text('Probar acceso'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
