import { WebSocketServer as WSServer, WebSocket } from 'ws';
import { v4 as uuidv4 } from 'uuid';
import { PlayerSession } from './network/PlayerSession';
import { RoomManager } from './rooms/RoomManager';
import {
  MSG,
  decodeClientMessage,
  encodeRoomList,
  encodeRoomJoined,
  encodeError,
  encodePong,
} from './network/Protocol';

export class GameWebSocketServer {
  private wss: WSServer;
  private roomManager: RoomManager;
  private sessions: Map<string, PlayerSession> = new Map();

  constructor(port: number, tickRate: number = 60) {
    this.roomManager = new RoomManager(tickRate);
    this.wss = new WSServer({ port });

    this.wss.on('connection', (ws) => this.handleConnection(ws));
    this.wss.on('error', (err) => console.error('WSS error:', err));

    // Cleanup empty rooms periodically
    setInterval(() => this.roomManager.cleanup(), 30000);

    console.log(`Server running on port ${port}`);
  }

  private handleConnection(ws: WebSocket): void {
    const sessionId = uuidv4();
    const session = new PlayerSession(sessionId, ws);
    this.sessions.set(sessionId, session);

    console.log(`Player connected: ${sessionId}`);

    ws.on('message', (raw: Buffer) => {
      this.handleMessage(session, Buffer.from(raw));
    });

    ws.on('close', () => {
      this.handleDisconnect(session);
    });

    ws.on('error', (err) => {
      console.error(`WS error for ${sessionId}:`, err.message);
    });
  }

  private handleMessage(session: PlayerSession, data: Buffer): void {
    const msg = decodeClientMessage(data);
    if (!msg) return;

    switch (msg.type) {
      case MSG.SET_NAME:
        session.name = msg.payload.name.slice(0, 16) || 'Player';
        break;

      case MSG.LIST_ROOMS:
        session.send(encodeRoomList(this.roomManager.listRooms()));
        break;

      case MSG.CREATE_ROOM: {
        const roomName = msg.payload.roomName.slice(0, 24) || 'New Room';
        const room = this.roomManager.createRoom(roomName);
        room.addPlayer(session);
        session.send(encodeRoomJoined(room.id, session.id));
        break;
      }

      case MSG.JOIN_ROOM: {
        const room = this.roomManager.getRoom(msg.payload.roomId);
        if (!room) {
          session.send(encodeError('Room not found'));
          return;
        }
        if (!room.addPlayer(session)) {
          session.send(encodeError('Room is full'));
          return;
        }
        session.send(encodeRoomJoined(room.id, session.id));
        break;
      }

      case MSG.LEAVE_ROOM: {
        if (session.roomId) {
          const room = this.roomManager.getRoom(session.roomId);
          room?.removePlayer(session.id);
        }
        break;
      }

      case MSG.CHOOSE_TEAM: {
        if (!session.roomId) return;
        const room = this.roomManager.getRoom(session.roomId);
        room?.chooseTeam(session.id, msg.payload.team);
        break;
      }

      case MSG.START_GAME: {
        if (!session.roomId) return;
        const room = this.roomManager.getRoom(session.roomId);
        if (!room) return;
        if (room.ownerId !== session.id) {
          session.send(encodeError('Only the room owner can start the game'));
          return;
        }
        if (!room.startGame(session.id)) {
          session.send(encodeError('Cannot start: need players on both teams'));
        }
        break;
      }

      case MSG.INPUT: {
        if (!session.roomId || !msg.payload) return;
        const room = this.roomManager.getRoom(session.roomId);
        room?.gameLoop?.setInput(session.id, msg.payload);
        break;
      }

      case MSG.PING: {
        session.send(encodePong(msg.payload.timestamp));
        break;
      }
    }
  }

  private handleDisconnect(session: PlayerSession): void {
    console.log(`Player disconnected: ${session.id}`);

    if (session.roomId) {
      const room = this.roomManager.getRoom(session.roomId);
      room?.removePlayer(session.id);
    }

    this.sessions.delete(session.id);
  }

  close(): void {
    this.wss.close();
  }
}
