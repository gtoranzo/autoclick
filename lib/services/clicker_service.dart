import 'dart:async';
import 'package:flutter_accessibility_service/flutter_accessibility_service.dart';
import 'package:flutter_accessibility_service/gesture_description.dart';
import '../models/app_settings.dart';

class ClickerService {
  Timer? _timer;
  final AppSettings settings;

  ClickerService(this.settings);

  Future<bool> performClick(double x, double y) async {
    return await FlutterAccessibilityService.dispatchGesture(
      GestureDescription(
        strokes: [
          GestureStroke(
            path: [GesturePoint(x, y)],
            startTime: 0,
            duration: 50,
          ),
        ],
      ),
    );
  }

  void startClicking(double x, double y) {
    if (settings.isClicking) return;
    settings.setClicking(true);

    int count = 0;
    final stopwatch = Stopwatch()..start();

    _timer = Timer.periodic(Duration(milliseconds: settings.intervalMs), (timer) async {
      if (!settings.isClicking) {
        timer.cancel();
        return;
      }

      await performClick(x, y);
      count++;

      // Verificar condiciones de parada
      if (settings.stopCondition == 1) {
        if (stopwatch.elapsed >= settings.stopTime) {
          stopClicking();
        }
      } else if (settings.stopCondition == 2) {
        if (count >= settings.stopCycles) {
          stopClicking();
        }
      }
    });
  }

  void stopClicking() {
    _timer?.cancel();
    settings.setClicking(false);
  }
}