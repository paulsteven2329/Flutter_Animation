import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  final Map<String, List<double>> _frameTimes = {};
  final Map<String, DateTime> _animationStartTimes = {};
  final ValueNotifier<Map<String, dynamic>> _metricsNotifier = ValueNotifier({});

  ValueListenable<Map<String, dynamic>> get metrics => _metricsNotifier;

  void startAnimation(String animationId) {
    _animationStartTimes[animationId] = DateTime.now();
    _frameTimes[animationId] = [];
  }

  void recordFrame(String animationId) {
    if (!_animationStartTimes.containsKey(animationId)) return;
    
    final now = DateTime.now();
    final startTime = _animationStartTimes[animationId]!;
    final frameTime = now.difference(startTime).inMicroseconds / 1000.0;
    
    _frameTimes[animationId]!.add(frameTime);
    _updateMetrics();
  }

  void stopAnimation(String animationId) {
    _animationStartTimes.remove(animationId);
    _updateMetrics();
  }

  void _updateMetrics() {
    final metrics = <String, dynamic>{};
    
    for (final entry in _frameTimes.entries) {
      if (entry.value.isEmpty) continue;
      
      final frames = entry.value;
      final avgFrameTime = frames.reduce((a, b) => a + b) / frames.length;
      final fps = 1000.0 / avgFrameTime;
      final maxFrameTime = frames.reduce((a, b) => a > b ? a : b);
      final minFrameTime = frames.reduce((a, b) => a < b ? a : b);
      
      metrics[entry.key] = {
        'fps': fps.toStringAsFixed(1),
        'avgFrameTime': avgFrameTime.toStringAsFixed(2),
        'maxFrameTime': maxFrameTime.toStringAsFixed(2),
        'minFrameTime': minFrameTime.toStringAsFixed(2),
        'frameCount': frames.length,
        'isSmooth': fps > 50 && maxFrameTime < 20,
      };
    }
    
    _metricsNotifier.value = Map.from(metrics);
  }

  void clearMetrics() {
    _frameTimes.clear();
    _animationStartTimes.clear();
    _metricsNotifier.value = {};
  }

  Map<String, dynamic> getCurrentMetrics() {
    return Map.from(_metricsNotifier.value);
  }
}

class AnimationControllerManager {
  static final AnimationControllerManager _instance = 
      AnimationControllerManager._internal();
  factory AnimationControllerManager() => _instance;
  AnimationControllerManager._internal();

  final Map<String, AnimationController> _controllers = {};
  final Map<String, TickerProvider> _vsyncProviders = {};

  void registerController(
    String id, 
    AnimationController controller,
    TickerProvider vsync,
  ) {
    _controllers[id] = controller;
    _vsyncProviders[id] = vsync;
  }

  AnimationController? getController(String id) {
    return _controllers[id];
  }

  void disposeController(String id) {
    _controllers[id]?.dispose();
    _controllers.remove(id);
    _vsyncProviders.remove(id);
  }

  void disposeAll() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
    _vsyncProviders.clear();
  }

  void pauseAll() {
    for (final controller in _controllers.values) {
      if (controller.isAnimating) {
        controller.stop();
      }
    }
  }

  void resumeAll() {
    for (final controller in _controllers.values) {
      if (!controller.isAnimating && controller.status == AnimationStatus.forward) {
        controller.forward();
      }
    }
  }

  Map<String, String> getControllerStates() {
    final states = <String, String>{};
    
    for (final entry in _controllers.entries) {
      final controller = entry.value;
      String status = 'Unknown';
      
      switch (controller.status) {
        case AnimationStatus.forward:
          status = 'Forward';
          break;
        case AnimationStatus.reverse:
          status = 'Reverse';
          break;
        case AnimationStatus.completed:
          status = 'Completed';
          break;
        case AnimationStatus.dismissed:
          status = 'Dismissed';
          break;
      }
      
      states[entry.key] = 
          '$status (${(controller.value * 100).toStringAsFixed(0)}%)';
    }
    
    return states;
  }
}

class AnimationLogger {
  static final AnimationLogger _instance = AnimationLogger._internal();
  factory AnimationLogger() => _instance;
  AnimationLogger._internal();

  final List<AnimationLogEntry> _logs = [];
  final ValueNotifier<List<AnimationLogEntry>> _logsNotifier = ValueNotifier([]);

  ValueListenable<List<AnimationLogEntry>> get logs => _logsNotifier;

  void logAnimation({
    required String animationId,
    required String action,
    String? details,
    Duration? duration,
  }) {
    final entry = AnimationLogEntry(
      timestamp: DateTime.now(),
      animationId: animationId,
      action: action,
      details: details,
      duration: duration,
    );
    
    _logs.add(entry);
    
    // Keep only last 100 entries
    if (_logs.length > 100) {
      _logs.removeAt(0);
    }
    
    _logsNotifier.value = List.from(_logs);
    
    if (kDebugMode) {
      print('Animation Log: $animationId - $action ${details ?? ""}');
    }
  }

  void clearLogs() {
    _logs.clear();
    _logsNotifier.value = [];
  }

  List<AnimationLogEntry> getLogsForAnimation(String animationId) {
    return _logs.where((log) => log.animationId == animationId).toList();
  }
}

class AnimationLogEntry {
  final DateTime timestamp;
  final String animationId;
  final String action;
  final String? details;
  final Duration? duration;

  AnimationLogEntry({
    required this.timestamp,
    required this.animationId,
    required this.action,
    this.details,
    this.duration,
  });

  String get formattedTimestamp {
    return '${timestamp.hour.toString().padLeft(2, '0')}:'
           '${timestamp.minute.toString().padLeft(2, '0')}:'
           '${timestamp.second.toString().padLeft(2, '0')}';
  }
}

class AnimationUtils {
  static Animation<double> createBounceAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.bounceOut,
    ));
  }

  static Animation<Offset> createSlideAnimation(
    AnimationController controller, {
    Offset begin = const Offset(1.0, 0.0),
    Offset end = Offset.zero,
    Curve curve = Curves.easeInOut,
  }) {
    return Tween<Offset>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  static Animation<double> createFadeAnimation(
    AnimationController controller, {
    double begin = 0.0,
    double end = 1.0,
    Curve curve = Curves.easeInOut,
  }) {
    return Tween<double>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  static Animation<double> createScaleAnimation(
    AnimationController controller, {
    double begin = 0.0,
    double end = 1.0,
    Curve curve = Curves.elasticOut,
  }) {
    return Tween<double>(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  static Animation<Color?> createColorAnimation(
    AnimationController controller, {
    required Color begin,
    required Color end,
    Curve curve = Curves.easeInOut,
  }) {
    return ColorTween(
      begin: begin,
      end: end,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: curve,
    ));
  }

  static AnimationController createController({
    required Duration duration,
    required TickerProvider vsync,
    Duration? reverseDuration,
    String? debugLabel,
  }) {
    return AnimationController(
      duration: duration,
      reverseDuration: reverseDuration,
      vsync: vsync,
      debugLabel: debugLabel,
    );
  }

  static Future<void> animateSequentially(
    List<AnimationController> controllers, {
    Duration? delay,
  }) async {
    for (int i = 0; i < controllers.length; i++) {
      if (delay != null && i > 0) {
        await Future.delayed(delay);
      }
      await controllers[i].forward();
    }
  }

  static void animateStaggered(
    List<AnimationController> controllers, {
    Duration staggerDelay = const Duration(milliseconds: 100),
  }) {
    for (int i = 0; i < controllers.length; i++) {
      Future.delayed(
        Duration(milliseconds: staggerDelay.inMilliseconds * i),
        () => controllers[i].forward(),
      );
    }
  }

  static double calculateDistance(Offset point1, Offset point2) {
    final dx = point1.dx - point2.dx;
    final dy = point1.dy - point2.dy;
    return math.sqrt(dx * dx + dy * dy);
  }

  static double normalizeValue(double value, double min, double max) {
    return (value - min) / (max - min);
  }

  static double lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }

  static Offset lerpOffset(Offset a, Offset b, double t) {
    return Offset(
      lerp(a.dx, b.dx, t),
      lerp(a.dy, b.dy, t),
    );
  }
}

// Extension for easier animation access
extension AnimationControllerExtensions on AnimationController {
  Future<void> animateToWithCallback({
    required double target,
    Duration? duration,
    Curve curve = Curves.linear,
    VoidCallback? onComplete,
  }) async {
    await animateTo(target, duration: duration, curve: curve);
    onComplete?.call();
  }

  void repeatWithDelay({
    required Duration delay,
    double? min,
    double? max,
    bool? reverse,
  }) {
    Future.delayed(delay, () {
      repeat(min: min, max: max, reverse: reverse ?? true);
    });
  }
}

// Import for math functions is already at the top