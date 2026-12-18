import 'package:flutter/material.dart';
import 'package:flutter_screen_overlay/flutter_screen_overlay.dart';

@pragma('vm:entry-point')
void overlayMain() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Material(
        color: Colors.transparent,
        child: OverlayControls(),
      ),
    ),
  );
}

class OverlayControls extends StatelessWidget {
  const OverlayControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _botonOverlay(
            icono: Icons.play_arrow,
            color: Colors.blue,
            tooltip: 'Iniciar / Detener clic',
            accion: 'play',
          ),
          _botonOverlay(
            icono: Icons.add,
            color: Colors.green,
            tooltip: 'Añadir objetivo de clic',
            accion: 'add_target',
          ),
          _botonOverlay(
            icono: Icons.redo,
            color: Colors.orange,
            tooltip: 'Eliminar el último objetivo',
            accion: 'remove_target',
          ),
          _botonOverlay(
            icono: Icons.settings,
            color: Colors.blueGrey,
            tooltip: 'Configurar este modo',
            accion: 'settings',
          ),
          _botonOverlay(
            icono: Icons.open_with,
            color: Colors.white,
            tooltip: 'Arrastrar para mover el panel flotante',
            accion: 'move',
          ),
        ],
      ),
    );
  }

  Widget _botonOverlay({
    required IconData icono,
    required Color color,
    required String tooltip,
    required String accion,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icono, color: color),
        onPressed: () {
          FlutterScreenOverlay.shareData({'action': accion});
        },
      ),
    );
  }
}