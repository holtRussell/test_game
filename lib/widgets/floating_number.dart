import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class FloatingNumberData {
  FloatingNumberData({
    required this.id,
    required this.value,
    required this.offset,
    required this.startTimeMs,
  });

  final int id;
  final double value;
  final Offset offset;
  final int startTimeMs;
}

class FloatingNumberController extends ChangeNotifier {
  final List<FloatingNumberData> _entries = [];
  int _nextId = 0;

  List<FloatingNumberData> get entries => List.unmodifiable(_entries);

  int addNumber(double value, Offset globalPosition) {
    final id = _nextId++;
    _entries.add(
      FloatingNumberData(
        id: id,
        value: value,
        offset: globalPosition,
        startTimeMs: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    notifyListeners();
    return id;
  }

  void removeNumber(int id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

class FloatingNumbersOverlay extends StatefulWidget {
  const FloatingNumbersOverlay({
    super.key,
    required this.controller,
    required this.child,
  });

  final FloatingNumberController controller;
  final Widget child;

  @override
  State<FloatingNumbersOverlay> createState() => _FloatingNumbersOverlayState();
}

class _FloatingNumbersOverlayState extends State<FloatingNumbersOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  int _startTimeMs = 0;

  @override
  void initState() {
    super.initState();
    _startTimeMs = DateTime.now().millisecondsSinceEpoch;
    _ticker = createTicker((elapsed) {
      setState(() {});
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.controller.addListener(() {
      setState(() {});
    });

    final currentTimeMs = DateTime.now().millisecondsSinceEpoch;

    return Stack(
      children: [
        widget.child,
        ..._buildFloatingNumbers(currentTimeMs),
        ..._buildParticles(currentTimeMs),
      ],
    );
  }

  List<Widget> _buildFloatingNumbers(int currentTimeMs) {
    final result = <Widget>[];

    for (final entry in widget.controller.entries) {
      final elapsedMs = currentTimeMs - entry.startTimeMs;
      final t = elapsedMs / 1000.0;

      if (t <= 0 || t > 1.0) continue;

      final opacity = t > 0.5 ? (1.0 - t) * 2 : 1.0;
      final translateY = -80.0 * _easeOut(t.clamp(0.0, 0.8));
      final scale = t < 0.3
          ? 0.5 + 0.7 * (t / 0.3)
          : 1.2 - 0.2 * ((t - 0.3) / 0.7);

      result.add(
        Positioned(
          left: entry.offset.dx - 30,
          top: entry.offset.dy - 20 + translateY,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale,
              child: SizedBox(
                width: 60,
                child: Text(
                  '+${_formatValue(entry.value)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade600,
                    shadows: [
                      Shadow(
                        color: Colors.amber.shade900.withValues(alpha: 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return result;
  }

  List<Widget> _buildParticles(int currentTimeMs) {
    final result = <Widget>[];

    for (final entry in widget.controller.entries) {
      final elapsedMs = currentTimeMs - entry.startTimeMs;
      final t = elapsedMs / 1000.0;

      if (t <= 0 || t > 0.8) continue;

      final particleCount = 6;
      for (var i = 0; i < particleCount; i++) {
        final angle = (i / particleCount) * 3.14159 * 2 + (t * 2);
        final distance = 20.0 + (t * 40.0);
        final particleOpacity = (1.0 - t / 0.8).clamp(0.0, 1.0);
        final particleScale = (1.0 - t / 0.8) * 0.5 + 0.5;

        final offsetX = entry.offset.dx + distance * _cos(angle) - 4;
        final offsetY = entry.offset.dy + distance * _sin(angle) - 4;

        result.add(
          Positioned(
            left: offsetX,
            top: offsetY,
            child: Opacity(
              opacity: particleOpacity,
              child: Transform.scale(
                scale: particleScale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.amber.shade400,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withValues(alpha: 0.6),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return result;
  }

  double _cos(double angle) {
    return _cosTable[(angle * 100).toInt() % 628] ?? 1.0;
  }

  double _sin(double angle) {
    return _sinTable[(angle * 100).toInt() % 628] ?? 0.0;
  }

  static final Map<int, double> _cosTable = {
    for (var i = 0; i < 628; i++) i: _computeCos(i / 100.0),
  };

  static final Map<int, double> _sinTable = {
    for (var i = 0; i < 628; i++) i: _computeSin(i / 100.0),
  };

  static double _computeCos(double angle) {
    var sum = 1.0;
    var term = 1.0;
    for (var n = 1; n <= 10; n++) {
      term *= -angle * angle / ((2 * n - 1) * (2 * n));
      sum += term;
    }
    return sum;
  }

  static double _computeSin(double angle) {
    var sum = angle;
    var term = angle;
    for (var n = 1; n <= 10; n++) {
      term *= -angle * angle / ((2 * n) * (2 * n + 1));
      sum += term;
    }
    return sum;
  }

  double _easeOut(double t) {
    return 1.0 - (1.0 - t) * (1.0 - t);
  }

  String _formatValue(double n) {
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(2)}M';
    if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(2)}K';
    if (n >= 1) return n.toStringAsFixed(0);
    return n.toStringAsFixed(1);
  }
}
