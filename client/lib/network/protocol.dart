import 'dart:typed_data';
import 'dart:convert';
import '../models/game_state.dart';
import 'message_types.dart';

// ---- Encoding (Client → Server) ----

Uint8List encodeInput(double dx, double dy, bool kick, int seq) {
  final buf = ByteData(14);
  buf.setUint8(0, MSG.input);
  buf.setFloat32(1, dx, Endian.little);
  buf.setFloat32(5, dy, Endian.little);
  buf.setUint8(9, kick ? 1 : 0);
  buf.setUint32(10, seq, Endian.little);
  return buf.buffer.asUint8List();
}

Uint8List encodeJoinRoom(String roomId) {
  final roomBytes = utf8.encode(roomId);
  final buf = ByteData(3 + roomBytes.length);
  buf.setUint8(0, MSG.joinRoom);
  buf.setUint16(1, roomBytes.length, Endian.little);
  final result = buf.buffer.asUint8List();
  result.setRange(3, 3 + roomBytes.length, roomBytes);
  return result;
}

Uint8List encodeCreateRoom(String name) {
  final nameBytes = utf8.encode(name);
  final buf = ByteData(3 + nameBytes.length);
  buf.setUint8(0, MSG.createRoom);
  buf.setUint16(1, nameBytes.length, Endian.little);
  final result = buf.buffer.asUint8List();
  result.setRange(3, 3 + nameBytes.length, nameBytes);
  return result;
}

Uint8List encodeChooseTeam(String team) {
  final buf = ByteData(2);
  buf.setUint8(0, MSG.chooseTeam);
  buf.setUint8(1, team == 'red' ? 0 : 1);
  return buf.buffer.asUint8List();
}

Uint8List encodeStartGame() {
  return Uint8List.fromList([MSG.startGame]);
}

Uint8List encodeLeaveRoom() {
  return Uint8List.fromList([MSG.leaveRoom]);
}

Uint8List encodeListRooms() {
  return Uint8List.fromList([MSG.listRooms]);
}

Uint8List encodeSetName(String name) {
  final nameBytes = utf8.encode(name);
  final buf = ByteData(3 + nameBytes.length);
  buf.setUint8(0, MSG.setName);
  buf.setUint16(1, nameBytes.length, Endian.little);
  final result = buf.buffer.asUint8List();
  result.setRange(3, 3 + nameBytes.length, nameBytes);
  return result;
}

Uint8List encodePing(double timestamp) {
  final buf = ByteData(9);
  buf.setUint8(0, MSG.ping);
  buf.setFloat64(1, timestamp, Endian.big);
  return buf.buffer.asUint8List();
}

// ---- Decoding (Server → Client) ----

GameSnapshot? decodeGameState(Uint8List data) {
  if (data.isEmpty || data[0] != MSG.gameState) return null;
  final buf = ByteData.sublistView(data);
  int offset = 1;

  final scoreRed = buf.getUint8(offset);
  offset += 1;
  final scoreBlue = buf.getUint8(offset);
  offset += 1;

  final time = buf.getUint32(offset, Endian.little);
  offset += 4;

  final frozen = buf.getUint8(offset) == 1;
  offset += 1;

  final ballX = buf.getFloat32(offset, Endian.little);
  offset += 4;
  final ballY = buf.getFloat32(offset, Endian.little);
  offset += 4;

  final players = <PlayerState>[];
  while (offset + 13 <= data.length) {
    final idHash = buf.getUint32(offset, Endian.little);
    offset += 4;
    final x = buf.getFloat32(offset, Endian.little);
    offset += 4;
    final y = buf.getFloat32(offset, Endian.little);
    offset += 4;
    final team = buf.getUint8(offset) == 0 ? 'red' : 'blue';
    offset += 1;
    players.add(PlayerState(idHash: idHash, x: x, y: y, team: team));
  }

  return GameSnapshot(
    ball: BallState(x: ballX, y: ballY),
    players: players,
    scoreRed: scoreRed,
    scoreBlue: scoreBlue,
    time: time,
    frozen: frozen,
    receivedAt: DateTime.now().millisecondsSinceEpoch.toDouble(),
  );
}
