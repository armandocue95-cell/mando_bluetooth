import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import '../theme/colores.dart';
import 'mando.dart';

class Inicio extends StatefulWidget {
  const Inicio({super.key});
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  List<BluetoothDevice> dispositivos = [];
  bool buscando = false;

  @override
  void initState() {
    super.initState();
    buscar();
  }

  Future<void> buscar() async {
    setState(() => buscando = true);
    try {
      final lista = await FlutterBluetoothSerial.instance.getBondedDevices();
      setState(() => dispositivos = lista);
    } catch (e) {
      debugPrint('Error: $e');
    }
    setState(() => buscando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colores.fondo,
        title: const Text('Mando Bluetooth 🐻'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: buscar),
        ],
      ),
      body: buscando
          ? const Center(child: CircularProgressIndicator(color: Colores.verde))
          : dispositivos.isEmpty
              ? const Center(child: Text('No hay dispositivos emparejados\nEmpareja tu HC-05 en Ajustes > Bluetooth', textAlign: TextAlign.center))
              : ListView.builder(
                  itemCount: dispositivos.length,
                  itemBuilder: (context, i) {
                    final d = dispositivos[i];
                    return ListTile(
                      leading: const Icon(Icons.bluetooth, color: Colores.azul),
                      title: Text(d.name ?? 'Sin nombre'),
                      subtitle: Text(d.address),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => Mando(device: d)));
                      },
                    );
                  },
                ),
    );
  }
}
