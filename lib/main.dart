import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const MandoApp());
}

enum Pantalla { inicio, conectar, gamepad, mouse, qwerty, ajustes }

class MandoApp extends StatefulWidget {
  const MandoApp({super.key});
  @override
  State<MandoApp> createState() => _MandoAppState();
}

class _MandoAppState extends State<MandoApp> {
  Pantalla pantalla = Pantalla.inicio;
  bool bluetoothOn = true;
  bool vibracion = true;
  bool sonido = true;
  bool bloqueoAuto = false;
  double sensMouse = 1.0;
  double sensJoy = 1.0;
  Color colorMando = const Color(0xFF9D4EDD);
  List<ScanResult> dispositivos = [];
  BluetoothDevice? conectado;
  bool buscando = false;
  String estado = "Bluetooth Activado";

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => pantalla = Pantalla.conectar);
    });
  }

  void enviar(String cmd) {
    // Aquí se manda el comando por BLE cuando esté conectado
    debugPrint("CMD: $cmd");
    if (vibracion) HapticFeedback.lightImpact();
  }

  Future<void> buscar() async {
    await [Permission.bluetoothScan, Permission.bluetoothConnect, Permission.location].request();
    setState(() { buscando = true; dispositivos = []; });
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
    FlutterBluePlus.scanResults.listen((r) => setState(() => dispositivos = r));
    await Future.delayed(const Duration(seconds: 4));
    setState(() => buscando = false);
  }

  Future<void> conectar(BluetoothDevice d) async {
    try {
      await d.connect(timeout: const Duration(seconds: 5));
      setState(() { conectado = d; pantalla = Pantalla.gamepad; });
    } catch (e) { setState(() => estado = "Error al conectar"); }
  }

  Color get neon => colorMando;
  Color get rosa => const Color(0xFFFF4D8D);
  Color get azul => const Color(0xFF00D4FF);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF0B0620),
        body: SizedBox(
          width: 1600, height: 720,
          child: _pantallaActual(),
        ),
      ),
    );
  }

  Widget _pantallaActual() {
    switch (pantalla) {
      case Pantalla.inicio: return _inicio();
      case Pantalla.conectar: return _conectar();
      case Pantalla.gamepad: return _gamepad();
      case Pantalla.mouse: return _mouse();
      case Pantalla.qwerty: return _qwerty();
      case Pantalla.ajustes: return _ajustes();
    }
  }

  // 1 - INICIO
  Widget _inicio() {
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0B0620), Color(0xFF2A0A5E)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: neon, width: 4), boxShadow: [BoxShadow(color: neon.withOpacity(0.6), blurRadius: 30)]),
          child: const Icon(Icons.videogame_asset, size: 80, color: Colors.white)),
        const SizedBox(height: 20),
        const Text("Mando Bluetooth", style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        const Text("Cargando...", style: TextStyle(color: Colors.white70, fontSize: 20)),
        const SizedBox(height: 15),
        SizedBox(width: 300, child: LinearProgressIndicator(color: neon, backgroundColor: Colors.white24)),
      ]),
    );
  }

  // 2 - CONECTAR
  Widget _conectar() {
    final demo = [
      {"nombre": "TV Sala", "id": "00:11:22:33:44:55"},
      {"nombre": "TV Cuarto", "id": "00:11:22:33:44:66"},
      {"nombre": "Mi Laptop", "id": "00:11:22:33:44:77"},
    ];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text("Mando Bluetooth", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          ElevatedButton.icon(onPressed: buscar, icon: const Icon(Icons.search), label: Text(buscando ? "Buscando..." : "Buscar TV"), style: ElevatedButton.styleFrom(backgroundColor: neon)),
        ]),
        const SizedBox(height: 15),
        Expanded(child: ListView(children: [
          ...demo.map((d) => Card(color: const Color(0xFF1E1040), child: ListTile(
            leading: Icon(Icons.tv, color: neon),
            title: Text(d["nombre"]!, style: const TextStyle(color: Colors.white)),
            subtitle: Text(d["id"]!, style: const TextStyle(color: Colors.white54)),
            trailing: ElevatedButton(onPressed: () => setState(() => pantalla = Pantalla.gamepad), child: const Text("Conectar")),
          ))),
          ...dispositivos.map((r) => Card(color: const Color(0xFF1E1040), child: ListTile(
            leading: Icon(Icons.bluetooth, color: azul),
            title: Text(r.device.platformName.isEmpty ? "Dispositivo" : r.device.platformName, style: const TextStyle(color: Colors.white)),
            trailing: ElevatedButton(onPressed: () => conectar(r.device), child: const Text("Conectar")),
          ))),
        ])),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(estado, style: const TextStyle(color: Colors.white)),
          Row(children: [
            const Text("Bluetooth Activado", style: TextStyle(color: Colors.white)),
            Switch(value: bluetoothOn, activeColor: neon, onChanged: (v) => setState(() { bluetoothOn = v; estado = v ? "Bluetooth Activado" : "Bluetooth Apagado"; })),
          ]),
        ]),
      ]),
    );
  }

  // 3 - GAMEPAD
  Widget _gamepad() {
    return Column(children: [
      _barraTop(titulo: "Gamepad", onFlecha: () => setState(() => pantalla = Pantalla.mouse)),
      Expanded(child: Row(children: [
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          _joystick(),
          const SizedBox(height: 20),
          _cruceta(),
        ])),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _botonChico("L1", () => enviar("L1")), const SizedBox(width: 10),
            _botonChico("R1", () => enviar("R1")),
          ]),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Column(children: [_botonRedondo("Y", rosa, () => enviar("Y")), const SizedBox(height: 10), _botonRedondo("A", neon, () => enviar("A"))]),
            const SizedBox(width: 15),
            Column(children: [_botonRedondo("X", azul, () => enviar("X")), const SizedBox(height: 10), _botonRedondo("B", Colors.orange, () => enviar("B"))]),
          ]),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _botonChico("Select", () => enviar("SELECT")), const SizedBox(width: 10),
            _botonChico("Start", () => enviar("START")),
          ]),
        ])),
      ])),
    ]);
  }

  Widget _barraTop({required String titulo, required VoidCallback onFlecha}) {
    return Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), color: const Color(0xFF1E1040),
      child: Row(children: [
        IconButton(onPressed: () => enviar("PREV"), icon: const Icon(Icons.skip_previous, color: Colors.white)),
        IconButton(onPressed: () => enviar("PLAY"), icon: Icon(Icons.play_arrow, color: neon)),
        IconButton(onPressed: () => enviar("PAUSE"), icon: const Icon(Icons.pause, color: Colors.white)),
        IconButton(onPressed: () => enviar("NEXT"), icon: const Icon(Icons.skip_next, color: Colors.white)),
        const Spacer(),
        Text(titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        const Spacer(),
        IconButton(onPressed: onFlecha, icon: Icon(Icons.arrow_forward_ios, color: neon)),
      ]),
    );
  }

  Widget _joystick() {
    return GestureDetector(
      onPanUpdate: (d) => enviar("JOY ${d.delta.dx.toStringAsFixed(0)},${d.delta.dy.toStringAsFixed(0)}"),
      child: Container(width: 140, height: 140, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF1E1040), border: Border.all(color: neon, width: 3)),
        child: Center(child: Container(width: 60, height: 60, decoration: BoxDecoration(shape: BoxShape.circle, color: neon, boxShadow: [BoxShadow(color: neon, blurRadius: 15)])))),
    );
  }

  Widget _cruceta() {
    return SizedBox(width: 130, height: 130, child: Stack(children: [
      Positioned(top: 0, left: 40, child: _flecha(Icons.keyboard_arrow_up, () => enviar("UP"))),
      Positioned(bottom: 0, left: 40, child: _flecha(Icons.keyboard_arrow_down, () => enviar("DOWN"))),
      Positioned(left: 0, top: 40, child: _flecha(Icons.keyboard_arrow_left, () => enviar("LEFT"))),
      Positioned(right: 0, top: 40, child: _flecha(Icons.keyboard_arrow_right, () => enviar("RIGHT"))),
      Positioned(top: 40, left: 40, child: Container(width: 50, height: 50, decoration: BoxDecoration(color: neon, borderRadius: BorderRadius.circular(10)))),
    ]));
  }

  Widget _flecha(IconData i, VoidCallback f) => GestureDetector(onTap: f, child: Container(width: 50, height: 50, decoration: BoxDecoration(color: const Color(0xFF2A0A5E), borderRadius: BorderRadius.circular(10), border: Border.all(color: neon)), child: Icon(i, color: Colors.white)));
  Widget _botonRedondo(String t, Color c, VoidCallback f) => GestureDetector(onTap: f, child: Container(width: 60, height: 60, decoration: BoxDecoration(shape: BoxShape.circle, color: c, boxShadow: [BoxShadow(color: c, blurRadius: 15)]), child: Center(child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)))));
  Widget _botonChico(String t, VoidCallback f) => ElevatedButton(onPressed: f, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A0A5E)), child: Text(t, style: const TextStyle(color: Colors.white)));

  // 4 - MOUSE + T9
  Widget _mouse() {
    return Column(children: [
      _barraTop(titulo: "Mouse", onFlecha: () => setState(() => pantalla = Pantalla.qwerty)),
      Expanded(child: Row(children: [
        Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
          Expanded(child: GestureDetector(
            onPanUpdate: (d) => enviar("MOUSE ${d.delta.dx * sensMouse},${d.delta.dy * sensMouse}"),
            child: Container(decoration: BoxDecoration(color: const Color(0xFF1E1040), borderRadius: BorderRadius.circular(20), border: Border.all(color: neon)), child: const Center(child: Text("Touchpad", style: TextStyle(color: Colors.white54)))))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: ElevatedButton(onPressed: () => enviar("CLICK_L"), child: const Text("Clic Izq"))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: () => enviar("CLICK_R"), child: const Text("Clic Der"))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: () => enviar("WHEEL"), child: const Text("Ruedita"))),
          ]),
        ]))),
        Expanded(flex: 1, child: _tecladoT9()),
      ])),
    ]);
  }

  Widget _tecladoT9() {
    final teclas = ["1", "2 ABC", "3 DEF", "4 GHI", "5 JKL", "6 MNO", "7 PQRS", "8 TUV", "9 WXYZ", "*", "0 +", "#"];
    return GridView.count(crossAxisCount: 3, childAspectRatio: 1.6, children: teclas.map((t) => Padding(padding: const EdgeInsets.all(4), child: ElevatedButton(onPressed: () => enviar("T9 $t"), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A0A5E)), child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 13))))).toList());
  }

  // 5 - QWERTY
  Widget _qwerty() {
    final filas = ["1234567890", "QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"];
    return Column(children: [
      Container(padding: const EdgeInsets.all(8), color: const Color(0xFF1E1040), child: Row(children: [
        IconButton(onPressed: () => enviar("PREV"), icon: const Icon(Icons.skip_previous, color: Colors.white)),
        IconButton(onPressed: () => enviar("PLAY"), icon: Icon(Icons.play_arrow, color: neon)),
        IconButton(onPressed: () => enviar("PAUSE"), icon: const Icon(Icons.pause, color: Colors.white)),
        IconButton(onPressed: () => enviar("NEXT"), icon: const Icon(Icons.skip_next, color: Colors.white)),
        const Spacer(),
        IconButton(onPressed: () => setState(() => pantalla = Pantalla.gamepad), icon: const Icon(Icons.swap_horiz, color: Colors.white)),
        IconButton(onPressed: () => enviar("LOCK"), icon: const Icon(Icons.lock, color: Colors.white)),
        // Engrane arriba del 7
        IconButton(onPressed: () => setState(() => pantalla = Pantalla.ajustes), icon: Icon(Icons.settings, color: neon)),
        const SizedBox(width: 40), // barrita vacía del 8 al 0
        IconButton(onPressed: () => setState(() => pantalla = Pantalla.mouse), icon: const Icon(Icons.arrow_back_ios, color: Colors.white)),
      ])),
      Expanded(child: Padding(padding: const EdgeInsets.all(10), child: Column(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        ...filas.map((fila) => Row(mainAxisAlignment: MainAxisAlignment.center, children: fila.split("").map((c) => Padding(padding: const EdgeInsets.all(3), child: SizedBox(width: 48, height: 52, child: ElevatedButton(onPressed: () => enviar("KEY $c"), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2A0A5E), padding: EdgeInsets.zero), child: Text(c, style: const TextStyle(color: Colors.white)))))).toList())),
        Row(children: [
          Expanded(child: ElevatedButton(onPressed: () => enviar("SYM"), child: const Text("Símbolos"))),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: ElevatedButton(onPressed: () => enviar("SPACE"), child: const Text("Espacio"))),
          const SizedBox(width: 8),
          Expanded(child: ElevatedButton(onPressed: () => enviar("ENTER"), style: ElevatedButton.styleFrom(backgroundColor: neon), child: const Text("Enter"))),
        ]),
      ]))),
    ]);
  }

  // 6 - AJUSTES
  Widget _ajustes() {
    return Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      Row(children: [
        IconButton(onPressed: () => setState(() => pantalla = Pantalla.qwerty), icon: const Icon(Icons.close, color: Colors.white, size: 30)),
        const Text("Ajustes", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
        const Spacer(),
        const Text("Versión 1.0", style: TextStyle(color: Colors.white54)),
      ]),
      const SizedBox(height: 10),
      Expanded(child: Row(children: [
        Expanded(child: Column(children: [
          _switch("Bluetooth", bluetoothOn, (v) => setState(() => bluetoothOn = v)),
          _switch("Vibración", vibracion, (v) => setState(() => vibracion = v)),
          _switch("Sonido al picar", sonido, (v) => setState(() => sonido = v)),
          _switch("Bloqueo automático", bloqueoAuto, (v) => setState(() => bloqueoAuto = v)),
        ])),
        Expanded(child: Column(children: [
          Text("Sensibilidad del Mouse: ${sensMouse.toStringAsFixed(1)}", style: const TextStyle(color: Colors.white)),
          Slider(value: sensMouse, min: 0.5, max: 2.0, activeColor: neon, onChanged: (v) => setState(() => sensMouse = v)),
          Text("Sensibilidad del Joystick: ${sensJoy.toStringAsFixed(1)}", style: const TextStyle(color: Colors.white)),
          Slider(value: sensJoy, min: 0.5, max: 2.0, activeColor: neon, onChanged: (v) => setState(() => sensJoy = v)),
          const Text("Color del mando", style: TextStyle(color: Colors.white)),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _colorBtn(const Color(0xFF9D4EDD), "Morado"),
            _colorBtn(const Color(0xFFFF4D8D), "Rosa"),
            _colorBtn(const Color(0xFF00D4FF), "Azul"),
          ]),
          const SizedBox(height: 15),
          ElevatedButton(onPressed: () { setState(() { conectado = null; pantalla = Pantalla.conectar; }); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text("Desconectar")),
        ])),
      ])),
    ]));
  }

  Widget _switch(String t, bool v, ValueChanged<bool> f) => Card(color: const Color(0xFF1E1040), child: SwitchListTile(title: Text(t, style: const TextStyle(color: Colors.white)), value: v, activeColor: neon, onChanged: f));
  Widget _colorBtn(Color c, String nombre) => Padding(padding: const EdgeInsets.all(6), child: GestureDetector(onTap: () => setState(() => colorMando = c), child: Column(children: [Container(width: 50, height: 50, decoration: BoxDecoration(shape: BoxShape.circle, color: c, border: Border.all(color: colorMando == c ? Colors.white : Colors.transparent, width: 3))), Text(nombre, style: const TextStyle(color: Colors.white, fontSize: 12))])));
}
