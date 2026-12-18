import 'package:flutter/material.dart';

class AppSettings extends ChangeNotifier {
  // Intervalo de clic
  int intervalMs = 300;
  // Condición de parada: 0 = indefinido, 1 = tiempo, 2 = ciclos
  int stopCondition = 0;
  Duration stopTime = const Duration(minutes: 5);
  int stopCycles = 1;
  bool antiDetection = false;

  // Modo Multi objetivo
  int multiDelayMs = 300;
  int multiSwipeDurationMs = 500;

  // Configuración común
  double targetSize = 50.0; // radio en px lógicos
  double controlBarSize = 1.0; // 0.5 pequeño, 1.0 mediano, 1.5 grande

  // Estado de ejecución
  bool isClicking = false;
  bool isEnabled = false; // Para botón ACTIVAR/DESACTIVAR en ajustes

  void updateInterval(int ms) {
    intervalMs = ms;
    notifyListeners();
  }

  void setClicking(bool val) {
    isClicking = val;
    notifyListeners();
  }
}