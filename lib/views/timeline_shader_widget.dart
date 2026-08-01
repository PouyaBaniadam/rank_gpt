import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class ShaderTimelineSegment extends StatefulWidget {
  final double fill;
  final bool isDone;
  final bool isCancelled;

  const ShaderTimelineSegment({
    super.key,
    required this.fill,
    required this.isDone,
    this.isCancelled = false,
  });

  @override
  State<ShaderTimelineSegment> createState() => _ShaderTimelineSegmentState();
}

class _ShaderTimelineSegmentState extends State<ShaderTimelineSegment>
    with SingleTickerProviderStateMixin {
  ui.FragmentProgram? _program;
  late final Ticker _ticker;
  double _time = 0.0;
  double _displayFill = 0.0;
  double _targetFill = 0.0;

  @override
  void initState() {
    super.initState();
    _displayFill = widget.fill.clamp(0.0, 1.0);
    _targetFill = _displayFill;

    _ticker = createTicker((elapsed) {
      _time = elapsed.inMilliseconds / 1000.0;

      final diff = _targetFill - _displayFill;
      if (diff.abs() > 0.0005) {
        _displayFill += diff * 0.08;
        if ((_targetFill - _displayFill).abs() < 0.0015) {
          _displayFill = _targetFill;
        }
      }

      if (mounted) setState(() {});
    });

    _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset('assets/shaders/timeline_connector.frag');
      if (mounted) {
        setState(() => _program = program);
        _updateTicker();
      }
    } catch (e) {
      debugPrint("Error loading shader: $e");
    }
  }

  void _updateTicker() {
    final shouldRun = _program != null &&
        (widget.isDone ||
            widget.isCancelled ||
            widget.fill > 0.0 ||
            (_displayFill - _targetFill).abs() > 0.001);
    if (shouldRun && !_ticker.isActive) {
      _ticker.start();
    } else if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void didUpdateWidget(covariant ShaderTimelineSegment oldWidget) {
    super.didUpdateWidget(oldWidget);

    final newTarget = widget.isDone ? 1.0 : widget.fill.clamp(0.0, 1.0);
    if ((newTarget - _targetFill).abs() > 0.001) {
      _targetFill = newTarget;
    }

    _updateTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_program == null) {
      return Container(
        width: 8,
        decoration: BoxDecoration(
          color: widget.isCancelled
              ? Colors.redAccent
              : widget.isDone
                  ? const Color(0xFF10B981)
                  : Colors.grey.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(48, constraints.maxHeight),
          painter: _SegmentPainter(
            shader: _program!.fragmentShader(),
            time: _time,
            fill: _displayFill,
            isDone: widget.isDone,
            isCancelled: widget.isCancelled,
          ),
        );
      },
    );
  }
}

class _SegmentPainter extends CustomPainter {
  final ui.FragmentShader shader;
  final double time;
  final double fill;
  final bool isDone;
  final bool isCancelled;

  _SegmentPainter({
    required this.shader,
    required this.time,
    required this.fill,
    required this.isDone,
    required this.isCancelled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time)
      ..setFloat(3, fill)
      ..setFloat(4, isDone ? 1.0 : 0.0)
      ..setFloat(5, isCancelled ? 1.0 : 0.0);

    final paint = Paint()..shader = shader;
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _SegmentPainter old) {
    return old.time != time ||
        old.fill != fill ||
        old.isDone != isDone ||
        old.isCancelled != isCancelled;
  }
}
