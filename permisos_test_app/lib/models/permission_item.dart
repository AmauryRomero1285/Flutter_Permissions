import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermisoItem {
  final String nombre;
  final String tipo;
  final String justificacion;
  final String planAlternativo;
  final Permission? permission;
  final IconData icono;

  const PermisoItem({
    required this.nombre,
    required this.tipo,
    required this.justificacion,
    required this.planAlternativo,
    required this.permission,
    required this.icono,
  });
}