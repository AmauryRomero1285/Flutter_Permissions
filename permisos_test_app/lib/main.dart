import 'package:flutter/material.dart';
import 'package:permisos_test_app/screeen/permissions_home_screen.dart';

void main() {
  runApp(const PermisosTestApp());
}

class PermisosTestApp extends StatelessWidget {
  const PermisosTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Práctica Permisos Móviles',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const PermisosHomeScreen(),
    );
  }
}