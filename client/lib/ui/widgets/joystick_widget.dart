import 'package:flutter/material.dart';

class JoystickWidget extends StatefulWidget {
  final void Function(double dx, double dy) onDirectionChanged;
  final double size;

  const JoystickWidget({
    super.key,
    required this.onDirectionChanged,
    this.size = 150,
  });

  @override
  State<JoystickWidget> createState() => _JoystickWidgetState();
}

class _JoystickWidgetState extends State<JoystickWidget> {
  double _dx = 0;
  double _dy = 0;

  void _handleDrag(Offset localPosition) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final maxRadius = widget.size / 2 - 20;
    var delta = localPosition - center;

    if (delta.distance > maxRadius) {
      delta = Offset.fromDirection(delta.direction, maxRadius);
    }

    setState(() {
      _dx = delta.dx / maxRadius;
      _dy = delta.dy / maxRadius;
    });
    widget.onDirectionChanged(_dx, _dy);
  }

  void _handleEnd() {
    setState(() {
      _dx = 0;
      _dy = 0;
    });
    widget.onDirectionChanged(0, 0);
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.size / 2;
    final maxRadius = center - 20;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: GestureDetector(
        onPanStart: (d) => _handleDrag(d.localPosition),
        onPanUpdate: (d) => _handleDrag(d.localPosition),
        onPanEnd: (_) => _handleEnd(),
        child: CustomPaint(
          painter: _JoystickPainter(
            knobX: center + _dx * maxRadius,
            knobY: center + _dy * maxRadius,
            center: center,
            baseRadius: maxRadius + 10,
            knobRadius: 28,
          ),
        ),
      ),
    );
  }
}

class _JoystickPainter extends CustomPainter {
  final double knobX, knobY, center, baseRadius, knobRadius;

  _JoystickPainter({
    required this.knobX,
    required this.knobY,
    required this.center,
    required this.baseRadius,
    required this.knobRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Base circle
    canvas.drawCircle(
      Offset(center, center),
      baseRadius,
      Paint()..color = const Color(0x30FFFFFF),
    );
    canvas.drawCircle(
      Offset(center, center),
      baseRadius,
      Paint()
        ..color = const Color(0x50FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Knob
    canvas.drawCircle(
      Offset(knobX, knobY),
      knobRadius,
      Paint()..color = const Color(0x80FFFFFF),
    );
    canvas.drawCircle(
      Offset(knobX, knobY),
      knobRadius,
      Paint()
        ..color = const Color(0xB0FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _JoystickPainter old) {
    return old.knobX != knobX || old.knobY != knobY;
  }
}
