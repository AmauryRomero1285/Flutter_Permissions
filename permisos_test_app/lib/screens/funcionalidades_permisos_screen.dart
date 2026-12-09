import 'package:flutter/material.dart';

import 'package:permisos_test_app/widgets/seccion_camara_card.dart';
import 'package:permisos_test_app/widgets/seccion_microfono_card.dart';
import 'package:permisos_test_app/widgets/seccion_ubicacion_card.dart';
import 'package:permisos_test_app/widgets/seccion_wifi_card.dart';

class FuncionalidadesPermisosScreen extends StatelessWidget {
  const FuncionalidadesPermisosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pruebas de funcionalidades')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SeccionCamaraCard(),
          SizedBox(height: 12),
          SeccionMicrofonoCard(),
          SizedBox(height: 12),
          SeccionWifiCard(),
          SizedBox(height: 12),
          SeccionUbicacionCard(),
        ],
      ),
    );
  }
}
