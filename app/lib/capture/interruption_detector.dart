import 'dart:async';
import 'dart:math';

import 'package:sensors_plus/sensors_plus.dart';

enum InterruptionReason { motion, call, manual }

/// Watches the accelerometer for a "stood up and walked away" pattern and
/// emits an event so the UI can offer a one-tap "Park this?" prompt.
///
/// Call state (incoming call) should be wired in through a platform channel
/// and pushed with [reportCall]. This MVP detector uses sustained movement
/// as a simple, battery-friendly heuristic.
class InterruptionDetector {
  final _controller = StreamController<InterruptionReason>.broadcast();
  StreamSubscription<UserAccelerometerEvent>? _sub;

  DateTime? _movingSince;
  DateTime? _lastFired;

  /// Sustained movement above [threshold] for [window] counts as walking away.
  final double threshold;
  final Duration window;
  final Duration cooldown;

  InterruptionDetector({
    this.threshold = 1.2,
    this.window = const Duration(seconds: 4),
    this.cooldown = const Duration(minutes: 2),
  });

  Stream<InterruptionReason> get events => _controller.stream;

  void start() {
    _sub ??= userAccelerometerEventStream().listen(_onSample);
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }

  void reportCall() => _fire(InterruptionReason.call);

  void _onSample(UserAccelerometerEvent e) {
    final magnitude = sqrt(e.x * e.x + e.y * e.y + e.z * e.z);
    final now = DateTime.now();

    if (magnitude > threshold) {
      _movingSince ??= now;
      if (now.difference(_movingSince!) >= window) {
        _fire(InterruptionReason.motion);
        _movingSince = null;
      }
    } else {
      _movingSince = null;
    }
  }

  void _fire(InterruptionReason reason) {
    final now = DateTime.now();
    if (_lastFired != null && now.difference(_lastFired!) < cooldown) return;
    _lastFired = now;
    _controller.add(reason);
  }

  void dispose() {
    stop();
    _controller.close();
  }
}
