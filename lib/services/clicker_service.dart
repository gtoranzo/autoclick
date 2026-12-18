import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';

class ClickerService {
  /// Realiza un toque/clic en las coordenadas (x, y)
  Future<bool> performClick(double x, double y) async {
    return await FlutterAccessibilityService.dispatchGesture(
      GestureDescription(
        strokes: [
          GestureStroke(
            path: [GesturePoint(x, y)],
            startTime: 0,
            duration: 50, // Duración del toque en milisegundos
          ),
        ],
      ),
    );
  }
}