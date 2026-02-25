import 'dart:collection';
import '../../models/game_state.dart';
import '../../core/game_config.dart';

class InterpolationSystem {
  final Queue<GameSnapshot> _buffer = Queue();
  static const int maxBufferSize = 10;

  void addSnapshot(GameSnapshot snapshot) {
    _buffer.addLast(snapshot);
    while (_buffer.length > maxBufferSize) {
      _buffer.removeFirst();
    }
  }

  GameSnapshot? getInterpolatedState() {
    if (_buffer.length < 2) {
      return _buffer.isNotEmpty ? _buffer.last : null;
    }

    final now = DateTime.now().millisecondsSinceEpoch.toDouble();
    final renderTime = now - GameConfig.interpolationDelayMs;

    // Find the two snapshots to interpolate between
    GameSnapshot? before;
    GameSnapshot? after;

    for (final snap in _buffer) {
      if (snap.receivedAt <= renderTime) {
        before = snap;
      } else {
        after = snap;
        break;
      }
    }

    if (before == null) return _buffer.first;
    if (after == null) return before;

    final range = after.receivedAt - before.receivedAt;
    if (range <= 0) return after;

    final t = ((renderTime - before.receivedAt) / range).clamp(0.0, 1.0);
    return GameSnapshot.lerp(before, after, t);
  }

  void clear() {
    _buffer.clear();
  }
}
