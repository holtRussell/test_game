import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Layout: rest position (radius, angle) and offset to cookie edge for animation.
class CursorSlot {
  const CursorSlot({
    required this.restRadius,
    required this.restAngle,
    required this.offsetToCookie,
    required this.restLeft,
    required this.restTop,
  });
  final double restRadius;
  final double restAngle;
  final Offset offsetToCookie;
  final double restLeft;
  final double restTop;
}

/// Computes concentric rings: each ring filled with cursors in a circle; when full, next ring.
List<CursorSlot> computeCursorSlots({
  required int count,
  required double centerX,
  required double centerY,
  required double cookieRadius,
  required double cursorSize,
  double firstRingRadius = 100,
  double ringSpacing = 42,
  int firstRingCount = 8,
  int cursorsPerRingIncrement = 6,
}) {
  if (count <= 0) return [];
  const twoPi = 2 * math.pi;
  final slots = <CursorSlot>[];
  int index = 0;
  int ring = 0;
  while (index < count) {
    final cursorsOnRing = firstRingCount + ring * cursorsPerRingIncrement;
    final radius = firstRingRadius + ring * ringSpacing;
    for (var j = 0; j < cursorsOnRing && index < count; j++, index++) {
      final angle = twoPi * j / cursorsOnRing;
      final restLeft = centerX + radius * math.cos(angle) - cursorSize / 2;
      final restTop = centerY + radius * math.sin(angle) - cursorSize / 2;
      final cookieEdgeLeft = centerX + (cookieRadius + cursorSize / 2) * math.cos(angle) - cursorSize / 2;
      final cookieEdgeTop = centerY + (cookieRadius + cursorSize / 2) * math.sin(angle) - cursorSize / 2;
      slots.add(CursorSlot(
        restRadius: radius,
        restAngle: angle,
        offsetToCookie: Offset(cookieEdgeLeft - restLeft, cookieEdgeTop - restTop),
        restLeft: restLeft,
        restTop: restTop,
      ));
    }
    ring++;
  }
  return slots;
}

/// A single animated cursor that moves to the cookie, clicks (press), then returns to its ring position.
class ClickingCursor extends StatefulWidget {
  const ClickingCursor({
    super.key,
    required this.slot,
    required this.index,
    this.size = 28,
  });

  final CursorSlot slot;
  final int index;
  final double size;

  @override
  State<ClickingCursor> createState() => _ClickingCursorState();
}

class _ClickingCursorState extends State<ClickingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  static const _moveToCookieMs = 320;
  static const _pressMs = 140;
  static const _moveBackMs = 320;
  static const _totalMs = _moveToCookieMs + _pressMs + _moveBackMs;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: _totalMs),
      vsync: this,
    );
    _scheduleNextClick();
  }

  void _scheduleNextClick() {
    final stagger = widget.index * 380;
    Future.delayed(Duration(milliseconds: stagger), () {
      if (!mounted) return;
      _runClickCycle();
    });
  }

  Future<void> _runClickCycle() async {
    while (mounted) {
      _controller.forward(from: 0);
      await _controller.forward();
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 2400));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        // Phase 1: move to cookie (0 -> moveToCookie)
        // Phase 2: press at cookie (moveToCookie -> moveToCookie+press)
        // Phase 3: move back (moveToCookie+press -> 1)
        const t1 = _moveToCookieMs / _totalMs;
        const t2 = (_moveToCookieMs + _pressMs) / _totalMs;

        double moveProgress;
        double press;
        if (t < t1) {
          moveProgress = t / t1;
          press = 0;
        } else if (t < t2) {
          moveProgress = 1;
          final pressT = (t - t1) / (t2 - t1);
          press = pressT < 0.5 ? pressT * 2 : 2 - pressT * 2;
        } else {
          moveProgress = (1 - t) / (1 - t2);
          press = 0;
        }

        final translate = Offset(
          slot.offsetToCookie.dx * moveProgress,
          slot.offsetToCookie.dy * moveProgress,
        );
        final scale = 1.0 - press * 0.2;

        return Transform.translate(
          offset: translate,
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
      child: CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _CursorPointerPainter(
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

/// Draws a simple pointer/cursor shape (arrow pointing upper-left).
class _CursorPointerPainter extends CustomPainter {
  _CursorPointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.78, h * 0.12);
    path.lineTo(w * 0.22, h * 0.48);
    path.lineTo(w * 0.42, h * 0.48);
    path.lineTo(w * 0.42, h * 0.9);
    path.lineTo(w * 0.58, h * 0.9);
    path.lineTo(w * 0.58, h * 0.52);
    path.lineTo(w * 0.82, h * 0.2);
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
