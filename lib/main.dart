import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screen_overlay/flutter_screen_overlay.dart';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'services/clicker_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => ClickerService()),
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const AutoClickerApp(),
    ),
  );
}

class AppState extends ChangeNotifier {
  int intervalMs = 300;
  String stopCondition = 'indefinitely'; // 'indefinitely', 'time', 'cycles'
  bool isRunning = false;
  bool antiDeteccion = false;

  void updateInterval(int ms) {
    intervalMs = ms;
    notifyListeners();
  }

  void setRunning(bool running) {
    isRunning = running;
    notifyListeners();
  }
}

class AutoClickerApp extends StatelessWidget {
  const AutoClickerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Clicker',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Clicker * (Gratis)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            tooltip: 'Más opciones',
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildModeCard(
            context,
            title: 'MODO UN OBJETIVO',
            onEnable: () => _startSingleTargetMode(context),
          ),
          const SizedBox(height: 16),
          _buildModeCard(
            context,
            title: 'MODO VARIOS OBJETIVOS',
            onEnable: () => _startMultiTargetMode(context),
            showManageConfig: true,
          ),
          const SizedBox(height: 24),
          const Text(
            'OTROS',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración común'),
            onTap: () => _showCommonSettings(context),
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

  Widget _buildModeCard(
    BuildContext context, {
    required String title,
    required VoidCallback onEnable,
    bool showManageConfig = false,
  }) {
    final appState = context.watch<AppState>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Configuración'),
              dense: true,
              onTap: () => _showSettingsDialog(context),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Instrucciones'),
              dense: true,
              onTap: () => _showInstructions(context),
            ),
            if (showManageConfig)
              ListTile(
                leading: const Icon(Icons.build),
                title: const Text('Administrar configuraciones'),
                dense: true,
                onTap: () => _showManageConfigurations(context),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: appState.isRunning ? null : onEnable,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                child: Text(appState.isRunning ? 'DESACTIVAR' : 'ACTIVAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Diálogo de intervalo de clic traducido
  void _showSettingsDialog(BuildContext context) {
    final appState = context.read<AppState>();
    final controller = TextEditingController(text: appState.intervalMs.toString());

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
              const SizedBox(height: 4),
              const Text(
                'Un tiempo menor a 40 milisegundos puede congelar tu dispositivo',
                style: TextStyle(fontSize: 12, color: Colors.orange),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  suffixText: 'Milisegundo(s)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Detener después de',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('Elige una condición para detener'),
              RadioListTile<String>(
                title: const Text('Ejecutar indefinidamente'),
                value: 'indefinitely',
                groupValue: appState.stopCondition,
                onChanged: (v) => appState.stopCondition = v!,
              ),
              RadioListTile<String>(
                title: const Text('Cantidad de tiempo: 00:05:00'),
                value: 'time',
                groupValue: appState.stopCondition,
                onChanged: (v) => appState.stopCondition = v!,
              ),
              RadioListTile<String>(
                title: const Text('Número de ciclos: 1'),
                value: 'cycles',
                groupValue: appState.stopCondition,
                onChanged: (v) => appState.stopCondition = v!,
              ),
              CheckboxListTile(
                title: const Text('Anti-detección'),
                value: appState.antiDeteccion,
                onChanged: (v) => appState.antiDeteccion = v ?? false,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCELAR'),
          ),
          TextButton(
            onPressed: () {
              appState.updateInterval(int.tryParse(controller.text) ?? 300);
              Navigator.pop(ctx);
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
  }

  Future<void> _startSingleTargetMode(BuildContext context) async {
    final appState = context.read<AppState>();
    await _checkPermissions(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Modo Un Objetivo ACTIVADO (panel flotante visible)')),
    );
    appState.setRunning(true);
  }

  Future<void> _startMultiTargetMode(BuildContext context) async {
    await _checkPermissions(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Modo Varios Objetivos ACTIVADO')),
    );
    context.read<AppState>().setRunning(true);
  }

  Future<void> _checkPermissions(BuildContext context) async {
    bool accEnabled = await FlutterAccessibilityService.isAccessibilityPermissionEnabled();
    if (!accEnabled) {
      await FlutterAccessibilityService.requestAccessibilityPermission();
    }

    bool overlayGranted = await FlutterScreenOverlay.isPermissionGranted();
    if (!overlayGranted) {
      await FlutterScreenOverlay.requestPermission();
    }
  }

  void _showCommonSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Configuración común'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CERRAR'),
          ),
        ],
      ),
    );
  }

  void _showInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Instrucciones'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('▶  Para iniciar/detener el clic'),
              SizedBox(height: 8),
              Text('➕  Toca para añadir un objetivo de clic'),
              SizedBox(height: 8),
              Text('🎯  Arrastra el objetivo a cualquier lugar donde quieras hacer clic\n     Toca para configurar este objetivo'),
              SizedBox(height: 8),
              Text('➖  Para eliminar el último objetivo'),
              SizedBox(height: 8),
              Text('⚙  Para configurar este modo'),
              SizedBox(height: 8),
              Text('✥  Arrastra esto para mover el panel flotante'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CERRAR'),
          ),
        ],
      ),
    );
  }

  void _showManageConfigurations(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Configuración 0'),
        content: const Text('Cargar configuración / Detener después de...'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('GUARDAR')),
        ],
      ),
    );
  }

  void _showTroubleshooting(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Solución de problemas'),
        content: const Text('Asegúrate de tener activado el servicio de accesibilidad y el permiso de superposición.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CERRAR')),
        ],
      ),
    );
  }
}