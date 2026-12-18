import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../services/clicker_service.dart';
import '../main.dart'; // para navegar o abrir settings

@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppSettings(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Material(color: Colors.transparent, child: FloatingBar()),
      ),
    ),
  );
}

class FloatingBar extends StatefulWidget {
  const FloatingBar({super.key});

  @override
  State<FloatingBar> createState() => _FloatingBarState();
}

class _FloatingBarState extends State<FloatingBar> {
  Offset _position = const Offset(10, 100);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Stack(
      children: [
        Positioned(
          left: _position.dx,
          top: _position.dy,
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _position += details.delta;
              });
            },
            child: Container(
              width: 44 * settings.controlBarSize,
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Botón Play / Detener
                  IconButton(
                    icon: Icon(
                      settings.isClicking ? Icons.stop : Icons.play_arrow,
                      color: Colors.blue,
                      size: 28 * settings.controlBarSize,
                    ),
                    onPressed: () async {
                      // Por simplicidad simula clic en el centro de pantalla;
                      // en producción se usaría el objetivo flotante.
                      final size = MediaQuery.of(context).size;
                      final clicker = ClickerService(settings);
                      if (settings.isClicking) {
                        clicker.stopClicking();
                      } else {
                        clicker.startClicking(size.width / 2, size.height / 2);
                      }
                    },
                  ),
                  // Botón Configuración (rueda dentada)
                  IconButton(
                    icon: Icon(
                      Icons.settings,
                      color: Colors.grey,
                      size: 28 * settings.controlBarSize,
                    ),
                    onPressed: () {
                      // Abre la app principal / configuración
                      FlutterOverlayWindow.closeOverlay();
                      // Nota: al cerrar overlay, el usuario puede abrir la app de nuevo o usar un intent.
                    },
                  ),
                  // Botón Mover (flechas cruzadas)
                  IconButton(
                    icon: Icon(
                      Icons.open_with,
                      color: Colors.grey,
                      size: 28 * settings.controlBarSize,
                    ),
                    onPressed: () {
                      // El arrastre ya está habilitado con onPanUpdate en todo el contenedor.
                      // Este botón puede indicar visualmente que se puede mover.
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}