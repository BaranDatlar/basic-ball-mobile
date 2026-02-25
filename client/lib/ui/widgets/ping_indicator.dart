import 'package:flutter/material.dart';

class PingIndicator extends StatelessWidget {
  final double pingMs;

  const PingIndicator({super.key, required this.pingMs});

  Color get _color {
    if (pingMs < 50) return Colors.green;
    if (pingMs < 100) return Colors.yellow;
    if (pingMs < 200) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.signal_cellular_alt, color: _color, size: 14),
          const SizedBox(width: 4),
          Text(
            '${pingMs.round()} ms',
            style: TextStyle(color: _color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
