import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../theme/colores.dart';

class Mando extends StatefulWidget {
  final BluetoothDevice device;
  const Mando({super.key, required this.device});
  @override
  State<Mando> createState() => _MandoState();
}

class _MandoState extends State<Mando> {
  BluetoothConnection? conn;
  bool conectado = false;
  String estado = 'Conectando...';

  @override
  void initState() {
    super.initState();
    conectar();
  }

  Future<void> conectar() async {
    try {
      final c = await BluetoothConnection.toAddress(widget.device.address);
      setState(() {
        conn = c;
        conectado = true;
        estado = 'Conectado a ${widget.device.name}';
      });
    } catch (e) {
      setState(() => estado = 'No se pudo conectar: $e');
    }
  }

  void enviar(String cmd) {
    if (conn != null && conectado) {
      conn!.output.add(Uint8List.fromList(utf8.encode(cmd)));
    }
  }

  Widget boton(String letra, String cmd, Color color, {double size = 70}) {
    return GestureDetector(
      onTapDown: (_) => enviar(cmd),
      onTapUp: (_) => enviar('S'),
      onTapCancel: () => enviar('S'),
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(letra, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  @override
  void dispose() {
    conn?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colores.fondo, title: Text(widget.device.name ?? 'Mando')),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.all(12), child: Text(estado, style: const TextStyle(color: Colores.textoSuave))),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  boton('↑', 'U', Colores.tarjeta, size: 65),
                  Row(children: [boton('←', 'L', Colores.tarjeta, size: 65), const SizedBox(width: 65), boton('→', 'R', Colores.tarjeta, size: 65)]),
                  boton('↓', 'D', Colores.tarjeta, size: 65),
                ],
              ),
              Column(
                children: [
                  boton('A', 'A', Colores.verde),
                  const SizedBox(height: 12),
                  boton('B', 'B', Colores.rojo),
                  const SizedBox(height: 12),
                  boton('X', 'X', Colores.azul),
                  const SizedBox(height: 12),
                  boton('Y', 'Y', Colores.morado),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(onPressed: () => enviar('1'), child: const Text('START')),
              const SizedBox(width: 16),
              ElevatedButton(onPressed: () => enviar('2'), child: const Text('SELECT')),
            ],
          ),
        ],
      ),
    );
  }
}
