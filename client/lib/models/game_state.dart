import 'dart:ui';

class BallState {
  final double x;
  final double y;

  const BallState({required this.x, required this.y});

  BallState lerp(BallState other, double t) {
    return BallState(
      x: x + (other.x - x) * t,
      y: y + (other.y - y) * t,
    );
  }
}

class PlayerState {
  final int idHash;
  final double x;
  final double y;
  final String team; // 'red' or 'blue'

  const PlayerState({
    required this.idHash,
    required this.x,
    required this.y,
    required this.team,
  });

  Color get color =>
      team == 'red' ? const Color(0xFFE74C3C) : const Color(0xFF3498DB);

  PlayerState lerp(PlayerState other, double t) {
    return PlayerState(
      idHash: idHash,
      x: x + (other.x - x) * t,
      y: y + (other.y - y) * t,
      team: team,
    );
  }
}

class GameSnapshot {
  final BallState ball;
  final List<PlayerState> players;
  final int scoreRed;
  final int scoreBlue;
  final int time;
  final bool frozen;
  final double receivedAt;

  const GameSnapshot({
    required this.ball,
    required this.players,
    required this.scoreRed,
    required this.scoreBlue,
    required this.time,
    required this.frozen,
    required this.receivedAt,
  });

  static GameSnapshot lerp(GameSnapshot a, GameSnapshot b, double t) {
    final ball = a.ball.lerp(b.ball, t);
    final players = <PlayerState>[];

    for (final bp in b.players) {
      final ap = a.players.where((p) => p.idHash == bp.idHash).firstOrNull;
      if (ap != null) {
        players.add(ap.lerp(bp, t));
      } else {
        players.add(bp);
      }
    }

    return GameSnapshot(
      ball: ball,
      players: players,
      scoreRed: b.scoreRed,
      scoreBlue: b.scoreBlue,
      time: b.time,
      frozen: b.frozen,
      receivedAt: a.receivedAt + (b.receivedAt - a.receivedAt) * t,
    );
  }
}
