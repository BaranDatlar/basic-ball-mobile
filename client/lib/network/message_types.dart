// Must match server Protocol.ts MSG constants exactly

class MSG {
  // Client → Server
  static const int input = 0x01;
  static const int joinRoom = 0x02;
  static const int leaveRoom = 0x03;
  static const int kickBall = 0x04;
  static const int ping = 0x05;
  static const int createRoom = 0x06;
  static const int listRooms = 0x07;
  static const int chooseTeam = 0x08;
  static const int startGame = 0x09;
  static const int setName = 0x0A;

  // Server → Client
  static const int gameState = 0x80;
  static const int roomList = 0x81;
  static const int roomJoined = 0x82;
  static const int roomLeft = 0x83;
  static const int goal = 0x84;
  static const int gameOver = 0x85;
  static const int pong = 0x86;
  static const int error = 0x87;
  static const int playerJoined = 0x88;
  static const int playerLeft = 0x89;
  static const int gameStarted = 0x8A;
  static const int roomState = 0x8B;
}
