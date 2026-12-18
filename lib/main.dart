import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'models/app_settings.dart';
import 'widgets/floating_bar.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppSettings(),
      child: const AutoClickerApp(),
    ),
  );
}

class AutoClickerApp extends StatelessWidget {
  const AutoClickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Clicker',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const SettingsHomePage(),
    );
  }
}

class SettingsHomePage extends StatelessWidget {
  const SettingsHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: const Text('Auto Clicker - Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- MODO UN OBJETIVO ---
          _sectionCard(
            title: 'MODO UN OBJETIVO',
            children: [
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Configuración'),
                onTap: () => _showClickIntervalDialog(context, settings),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Instrucciones'),
                onTap: () => _showInstructions(context),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _enableMode(context, settings, singleTarget: true),
                child: Text(settings.isEnabled ? 'DESACTIVAR' : 'ACTIVAR'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // --- MODO VARIOS OBJETIVOS ---
          _sectionCard(
            title: 'MODO VARIOS OBJETIVOS',
            children: [
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Configuración'),
                onTap: () => _showMultiTargetSettings(context, settings),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Instrucciones'),
                onTap: () => _showInstructions(context),
              ),
              ListTile(
                leading: const Icon(Icons.build),
                title: const Text('Administrar configuraciones'),
                onTap: () => _showManageConfigurations(context),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _enableMode(context, settings, singleTarget: false),
                child: Text(settings.isEnabled ? 'DESACTIVAR' : 'ACTIVAR'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // --- OTROS ---
          const Text('OTROS', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración común'),
            onTap: () => _showCommonSettings(context, settings),
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Solución de problemas'),
            onTap: () => _showTroubleshooting(context),
          ),
          const SizedBox(height: 16),
          const Text(
            'Por favor, no elimine la aplicación de la lista de recientes, de lo contrario no funcionará',
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  // Diálogo: Intervalo de clic y parada
  void _showClickIntervalDialog(BuildContext context, AppSettings settings) {
    final controller = TextEditingController(text: settings.intervalMs.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Intervalo de clic'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tiempo de intervalo entre cada clic'),
              const Text(
                'Un tiempo menor a 40 milisegundos puede congelar tu dispositivo',
                style: TextStyle(fontSize: 12, color: Colors.orange),
              ),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  suffixText: 'Milisegundo(s)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Detener después de', style: TextStyle(fontWeight: FontWeight.bold)),
              const Text('Elige una condición para detener'),
              RadioListTile<int>(
                title: const Text('Ejecutar indefinidamente'),
                value: 0,
                groupValue: settings.stopCondition,
                onChanged: (v) => settings.stopCondition = v!,
              ),
              RadioListTile<int>(
                title: const Text('Cantidad de tiempo: 00:05:00'),
                value: 1,
                groupValue: settings.stopCondition,
                onChanged: (v) => settings.stopCondition = v!,
              ),
              RadioListTile<int>(
                title: const Text('Número de ciclos: 1'),
                value: 2,
                groupValue: settings.stopCondition,
                onChanged: (v) => settings.stopCondition = v!,
              ),
              CheckboxListTile(
                title: const Text('Anti-detección'),
                value: settings.antiDetection,
                onChanged: (v) => settings.antiDetection = v ?? false,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () {
              settings.updateInterval(int.tryParse(controller.text) ?? 300);
              Navigator.pop(ctx);
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
  }

  void _showMultiTargetSettings(BuildContext context, AppSettings settings) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modo Varios Objetivos - Configuración'),
        content: const Text('Retardo: 300 ms\nDuración de deslizamiento: 500 ms'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR')),
        ],
      ),
    );
  }

  void _showManageConfigurations(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Config 0'),
        content: const Text('Cargar configuración\nDetener después de: Indefinidamente'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('GUARDAR')),
        ],
      ),
    );
  }

  void _showCommonSettings(BuildContext context, AppSettings settings) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Configuración común'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Tamaño del objetivo'),
            Slider(value: 0.5, onChanged: null),
            SizedBox(height: 12),
            Text('Tamaño de la barra de control'),
            Slider(value: 0.5, onChanged: null),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pequeño', style: TextStyle(fontSize: 12)),
                Text('Mediano', style: TextStyle(fontSize: 12)),
                Text('Grande', style: TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR')),
        ],
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Instrucciones'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('▶ Para iniciar/detener el clic'),
              SizedBox(height: 8),
              Text('➕ Toca para añadir un objetivo de clic'),
              SizedBox(height: 8),
              Text('🎯 Arrastra el objetivo a cualquier lugar\nToca para configurar este objetivo'),
              SizedBox(height: 8),
              Text('➖ Para eliminar el último objetivo'),
              SizedBox(height: 8),
              Text('⚙ Para configurar este modo'),
              SizedBox(height: 8),
              Text('✥ Arrastra esto para mover el panel flotante'),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR')),
        ],
      ),
    );
  }

  void _showTroubleshooting(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Solución de problemas'),
        content: const Text(
          'Asegúrate de activar el servicio de Accesibilidad en Ajustes de Android y conceder el permiso de Superposición.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR')),
        ],
      ),
    );
  }

  // Habilitar modo y mostrar la barra flotante
  Future<void> _enableMode(BuildContext context, AppSettings settings, {required bool singleTarget}) async {
    // 1. Verificar permisos de accesibilidad
    bool accEnabled = await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
    if (!accEnabled) {
      await FlutterAccessibilityService.requestAccessibilityPermission();
      return;
    }

    // 2. Verificar permiso de overlay
    bool overlayGranted = await FlutterOverlayWindow.isPermission();
    if (!overlayGranted) {
      await FlutterOverlayWindow.requestPermission();
      return;
    }

    // 3. Mostrar barra flotante
    await FlutterOverlayWindow.showOverlay(
      height: 300,
      width: 60,
      alignment: OverlayAlignment.centerLeft,
      flag: OverlayFlag.defaultFlag,
      visibility: NotificationVisibility.visibilityPublic,
      positionGravity: PositionGravity.auto,
      enableDrag: true,
      overlayTitle: "Auto Clicker",
      overlayContent: "Barra de control activa",
    );

    settings.isEnabled = true;
    settings.notifyListeners();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barra flotante activada. Usa los botones para controlar.')),
      );
    }
  }
}