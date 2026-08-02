import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/scheduler.dart';

class DotField extends StatefulWidget {
  final double dotRadius;
  final double dotSpacing;
  final double cursorRadius;
  final double cursorForce;
  final bool bulgeOnly;
  final double bulgeStrength;
  final double glowRadius;
  final bool sparkle;
  final double waveAmplitude;
  final Color gradientFrom;
  final Color gradientTo;
  final Color glowColor;

  const DotField({
    super.key,
    this.dotRadius = 2.5,
    this.dotSpacing = 16.0,
    this.cursorRadius = 500.0,
    this.cursorForce = 0.1,
    this.bulgeOnly = true,
    this.bulgeStrength = 67.0,
    this.glowRadius = 160.0,
    this.sparkle = false,
    this.waveAmplitude = 0.0,
    this.gradientFrom = const Color(0xFFA855F7),
    this.gradientTo = const Color(0xFFB497CF),
    this.glowColor = const Color(0xFF120F17),
  });

  @override
  State<DotField> createState() => _DotFieldState();
}

class _Dot {
  final double ax, ay;
  double sx, sy;
  double vx, vy;
  double x, y;

  _Dot(this.ax, this.ay)
      : sx = ax,
        sy = ay,
        vx = 0,
        vy = 0,
        x = ax,
        y = ay;
}

class _DotFieldState extends State<DotField> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  List<_Dot> _dots = [];
  Size _lastSize = Size.zero;

  Offset _mousePos = const Offset(-9999, -9999);
  Offset _prevMousePos = const Offset(-9999, -9999);
  double _mouseSpeed = 0.0;
  double _engagement = 0.0;
  double _glowOpacity = 0.0;
  int _frameCount = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _buildDots(Size size) {
    if (size == _lastSize) return;
    _lastSize = size;
    _dots.clear();

    final step = widget.dotRadius + widget.dotSpacing;
    final cols = (size.width / step).floor();
    final rows = (size.height / step).floor();
    final padX = (size.width % step) / 2;
    final padY = (size.height % step) / 2;

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final ax = padX + col * step + step / 2;
        final ay = padY + row * step + step / 2;
        _dots.add(_Dot(ax, ay));
      }
    }
  }

  void _tick(Duration elapsed) {
    setState(() {
      _frameCount++;

      final dx = _prevMousePos.dx - _mousePos.dx;
      final dy = _prevMousePos.dy - _mousePos.dy;
      final dist = sqrt(dx * dx + dy * dy);

      _mouseSpeed += (dist - _mouseSpeed) * 0.5;
      if (_mouseSpeed < 0.001) _mouseSpeed = 0;

      _prevMousePos = _mousePos;

      final targetEngagement = min(_mouseSpeed / 5, 1.0);
      _engagement += (targetEngagement - _engagement) * 0.06;
      if (_engagement < 0.001) _engagement = 0;

      _glowOpacity += (_engagement - _glowOpacity) * 0.08;

      final cr = widget.cursorRadius;
      final crSq = cr * cr;
      final isBulge = widget.bulgeOnly;

      for (var d in _dots) {
        final ddx = _mousePos.dx - d.ax;
        final ddy = _mousePos.dy - d.ay;
        final distSq = ddx * ddx + ddy * ddy;

        if (distSq < crSq && _engagement > 0.01) {
          final distance = sqrt(distSq);
          if (isBulge) {
            final t = 1 - distance / cr;
            final push = t * t * widget.bulgeStrength * _engagement;
            final angle = atan2(ddy, ddx);
            d.sx += (d.ax - cos(angle) * push - d.sx) * 0.15;
            d.sy += (d.ay - sin(angle) * push - d.sy) * 0.15;
          } else {
            final angle = atan2(ddy, ddx);
            final move = (500 / distance) * (_mouseSpeed * widget.cursorForce);
            d.vx += cos(angle) * -move;
            d.vy += sin(angle) * -move;
          }
        } else if (isBulge) {
          d.sx += (d.ax - d.sx) * 0.1;
          d.sy += (d.ay - d.sy) * 0.1;
        }

        if (!isBulge) {
          d.vx *= 0.9;
          d.vy *= 0.9;
          d.x = d.ax + d.vx;
          d.y = d.ay + d.vy;
          d.sx += (d.x - d.sx) * 0.1;
          d.sy += (d.y - d.sy) * 0.1;
        }
      }
    });
  }

  void _updateMousePosition(Offset pos) {
    _mousePos = pos;
  }

  void _resetMousePosition() {
    _mousePos = const Offset(-9999, -9999);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _buildDots(size);

        return MouseRegion(
          onHover: (e) => _updateMousePosition(e.localPosition),
          onExit: (_) => _resetMousePosition(),
          child: GestureDetector(
            onPanUpdate: (details) => _updateMousePosition(details.localPosition),
            onPanEnd: (_) => _resetMousePosition(),
            child: CustomPaint(
              size: Size.infinite,
              painter: _DotFieldPainter(
                dots: _dots,
                mousePos: _mousePos,
                glowOpacity: _glowOpacity,
                frameCount: _frameCount,
                widget: widget,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DotFieldPainter extends CustomPainter {
  final List<_Dot> dots;
  final Offset mousePos;
  final double glowOpacity;
  final int frameCount;
  final DotField widget;

  _DotFieldPainter({
    required this.dots,
    required this.mousePos,
    required this.glowOpacity,
    required this.frameCount,
    required this.widget,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (glowOpacity > 0.01) {
      final glowPaint = Paint()
        ..shader = ui.Gradient.radial(
          mousePos,
          widget.glowRadius,
          [
            widget.glowColor.withOpacity(glowOpacity.clamp(0.0, 1.0)),
            widget.glowColor.withOpacity(0.0),
          ],
        );
      canvas.drawCircle(mousePos, widget.glowRadius, glowPaint);
    }

    final dotPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(size.width, size.height),
        [widget.gradientFrom, widget.gradientTo],
      )
      ..style = PaintingStyle.fill;

    final path = Path();
    final rad = widget.dotRadius / 2;
    final t = frameCount * 0.02;

    for (int i = 0; i < dots.length; i++) {
      final d = dots[i];
      double drawX = d.sx;
      double drawY = d.sy;

      if (widget.waveAmplitude > 0) {
        drawY += sin(d.ax * 0.03 + t) * widget.waveAmplitude;
        drawX += cos(d.ay * 0.03 + t * 0.7) * widget.waveAmplitude * 0.5;
      }

      double currentRad = rad;

      if (widget.sparkle) {
        final hash = ((i * 2654435761) ^ (frameCount >> 3)).toUnsigned(32);
        if ((hash % 100) < 3) {
          currentRad = rad * 1.8;
        }
      }

      path.addOval(Rect.fromCircle(center: Offset(drawX, drawY), radius: currentRad));
    }

    canvas.drawPath(path, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _DotFieldPainter oldDelegate) => true;
}
