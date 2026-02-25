import WebSocket from 'ws';

export class PlayerSession {
  id: string;
  name: string;
  ws: WebSocket;
  roomId: string | null = null;
  team: 'red' | 'blue' | null = null;

  constructor(id: string, ws: WebSocket) {
    this.id = id;
    this.name = 'Player';
    this.ws = ws;
  }

  send(data: Buffer): void {
    if (this.ws.readyState === WebSocket.OPEN) {
      this.ws.send(data);
    }
  }

  isConnected(): boolean {
    return this.ws.readyState === WebSocket.OPEN;
  }
}
