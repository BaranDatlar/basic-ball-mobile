class RoomInfo {
  final String id;
  final String name;
  final int playerCount;
  final int maxPlayers;

  const RoomInfo({
    required this.id,
    required this.name,
    required this.playerCount,
    required this.maxPlayers,
  });

  factory RoomInfo.fromJson(Map<String, dynamic> json) {
    return RoomInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      playerCount: json['playerCount'] as int,
      maxPlayers: json['maxPlayers'] as int,
    );
  }
}

class RoomPlayerInfo {
  final String id;
  final String name;

  const RoomPlayerInfo({required this.id, required this.name});

  factory RoomPlayerInfo.fromJson(Map<String, dynamic> json) {
    return RoomPlayerInfo(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }
}

class RoomState {
  final String id;
  final String name;
  final String? ownerId;
  final List<RoomPlayerInfo> redTeam;
  final List<RoomPlayerInfo> blueTeam;
  final List<RoomPlayerInfo> spectators;
  final bool isPlaying;

  const RoomState({
    required this.id,
    required this.name,
    this.ownerId,
    required this.redTeam,
    required this.blueTeam,
    required this.spectators,
    required this.isPlaying,
  });

  factory RoomState.fromJson(Map<String, dynamic> json) {
    return RoomState(
      id: json['id'] as String,
      name: json['name'] as String,
      ownerId: json['ownerId'] as String?,
      redTeam: (json['redTeam'] as List)
          .map((e) => RoomPlayerInfo.fromJson(e))
          .toList(),
      blueTeam: (json['blueTeam'] as List)
          .map((e) => RoomPlayerInfo.fromJson(e))
          .toList(),
      spectators: (json['spectators'] as List)
          .map((e) => RoomPlayerInfo.fromJson(e))
          .toList(),
      isPlaying: json['isPlaying'] as bool,
    );
  }
}
