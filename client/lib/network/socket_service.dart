import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/game_state.dart';
import '../models/room_info.dart';
import 'message_types.dart';
import 'protocol.dart';

class SocketService {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;

  // Streams
  final _gameStateController = StreamController<GameSnapshot>.broadcast();
  final _roomListController = StreamController<List<RoomInfo>>.broadcast();
  final _roomStateController = StreamController<RoomState>.broadcast();
  final _goalController = StreamController<String>.broadcast();
  final _gameOverController = StreamController<String>.broadcast();
  final _gameStartedController = StreamController<void>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final _roomJoinedController =
      StreamController<({String roomId, String playerId})>.broadcast();
  final _pingController = StreamController<double>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<GameSnapshot> get gameStateStream => _gameStateController.stream;
  Stream<List<RoomInfo>> get roomListStream => _roomListController.stream;
  Stream<RoomState> get roomStateStream => _roomStateController.stream;
  Stream<String> get goalStream => _goalController.stream;
  Stream<String> get gameOverStream => _gameOverController.stream;
  Stream<void> get gameStartedStream => _gameStartedController.stream;
  Stream<String> get errorStream => _errorController.stream;
  Stream<({String roomId, String playerId})> get roomJoinedStream =>
      _roomJoinedController.stream;
  Stream<double> get pingStream => _pingController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  // Cached last values — solves broadcast race conditions
  String? playerId;
  RoomState? lastRoomState;
  bool lastGameStarted = false;

  void connect(String url) {
    _channel = WebSocketChannel.connect(Uri.parse(url));
    _connectionController.add(true);

    _subscription = _channel!.stream.listen(
      (data) {
        if (data is List<int>) {
          _handleMessage(Uint8List.fromList(data));
        }
      },
      onDone: () {
        _connectionController.add(false);
      },
      onError: (error) {
        _errorController.add('Connection error: $error');
        _connectionController.add(false);
      },
    );
  }

  void disconnect() {
    _subscription?.cancel();
    _channel?.sink.close();
    _channel = null;
    lastRoomState = null;
    lastGameStarted = false;
    _connectionController.add(false);
  }

  void _send(Uint8List data) {
    _channel?.sink.add(data);
  }

  // ---- Client Actions ----

  void setName(String name) => _send(encodeSetName(name));
  void listRooms() => _send(encodeListRooms());
  void createRoom(String name) => _send(encodeCreateRoom(name));
  void joinRoom(String roomId) => _send(encodeJoinRoom(roomId));
  void leaveRoom() {
    _send(encodeLeaveRoom());
    lastRoomState = null;
    lastGameStarted = false;
  }

  void chooseTeam(String team) => _send(encodeChooseTeam(team));
  void startGame() => _send(encodeStartGame());

  void sendInput(double dx, double dy, bool kick, int seq) {
    _send(encodeInput(dx, dy, kick, seq));
  }

  void sendPing() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toDouble();
    _send(encodePing(timestamp));
  }

  // ---- Message Handling ----

  void _handleMessage(Uint8List data) {
    if (data.isEmpty) return;
    final type = data[0];

    switch (type) {
      case MSG.gameState:
        final snapshot = decodeGameState(data);
        if (snapshot != null) {
          _gameStateController.add(snapshot);
        }
        break;

      case MSG.roomList:
        final jsonStr = utf8.decode(data.sublist(1));
        final list = (jsonDecode(jsonStr) as List)
            .map((e) => RoomInfo.fromJson(e))
            .toList();
        _roomListController.add(list);
        break;

      case MSG.roomJoined:
        final buf = ByteData.sublistView(data);
        final roomIdLen = buf.getUint16(1, Endian.little);
        final roomId = utf8.decode(data.sublist(3, 3 + roomIdLen));
        final playerIdLen = buf.getUint16(3 + roomIdLen, Endian.little);
        final pid = utf8.decode(
            data.sublist(5 + roomIdLen, 5 + roomIdLen + playerIdLen));
        playerId = pid;
        _roomJoinedController.add((roomId: roomId, playerId: pid));
        break;

      case MSG.roomState:
        final jsonStr = utf8.decode(data.sublist(1));
        final state = RoomState.fromJson(jsonDecode(jsonStr));
        lastRoomState = state;
        _roomStateController.add(state);
        break;

      case MSG.goal:
        final team = data[1] == 0 ? 'red' : 'blue';
        _goalController.add(team);
        break;

      case MSG.gameOver:
        final winner =
            data[1] == 0 ? 'red' : (data[1] == 1 ? 'blue' : 'draw');
        lastGameStarted = false;
        _gameOverController.add(winner);
        break;

      case MSG.pong:
        final buf = ByteData.sublistView(data);
        final sentAt = buf.getFloat64(1, Endian.big);
        final now = DateTime.now().millisecondsSinceEpoch.toDouble();
        final rtt = now - sentAt;
        _pingController.add(rtt);
        break;

      case MSG.error:
        final buf = ByteData.sublistView(data);
        final msgLen = buf.getUint16(1, Endian.little);
        final message = utf8.decode(data.sublist(3, 3 + msgLen));
        _errorController.add(message);
        break;

      case MSG.gameStarted:
        lastGameStarted = true;
        _gameStartedController.add(null);
        break;

      case MSG.playerJoined:
      case MSG.playerLeft:
        // Handled via roomState updates
        break;
    }
  }

  void dispose() {
    disconnect();
    _gameStateController.close();
    _roomListController.close();
    _roomStateController.close();
    _goalController.close();
    _gameOverController.close();
    _gameStartedController.close();
    _errorController.close();
    _roomJoinedController.close();
    _pingController.close();
    _connectionController.close();
  }
}
