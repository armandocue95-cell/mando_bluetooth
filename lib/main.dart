import 'package:flutter/material.dart';
import 'pantallas/inicio.dart';
import 'theme/colores.dart';

void main() => runApp(const MandoBluetoothApp());

class MandoBluetoothApp extends StatelessWidget {
  const MandoBluetoothApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mando Bluetooth',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colores.fondo,
      ),
      home: const Inicio(),
    );
  }
}
