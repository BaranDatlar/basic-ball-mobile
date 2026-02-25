import 'package:flutter/material.dart';

class ScoreboardWidget extends StatelessWidget {
  final int scoreRed;
  final int scoreBlue;

  const ScoreboardWidget({
    super.key,
    required this.scoreRed,
    required this.scoreBlue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Red score
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE74C3C),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$scoreRed',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '-',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 24,
              ),
            ),
          ),
          Text(
            '$scoreBlue',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF3498DB),
            ),
          ),
        ],
      ),
    );
  }
}
