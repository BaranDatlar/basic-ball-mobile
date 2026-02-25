import '../../network/socket_service.dart';

class InputSystem {
  final SocketService _socket;
  int _seq = 0;
  double _dx = 0;
  double _dy = 0;
  bool _kick = false;

  InputSystem(this._socket);

  void setDirection(double dx, double dy) {
    _dx = dx;
    _dy = dy;
  }

  void setKick(bool kick) {
    _kick = kick;
  }

  void sendInput() {
    if (_dx != 0 || _dy != 0 || _kick) {
      _socket.sendInput(_dx, _dy, _kick, _seq);
      _seq++;
      _kick = false; // Reset kick after sending
    }
  }
}
