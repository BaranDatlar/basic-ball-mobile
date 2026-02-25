import { GameState } from '../game/GameState';
import { RulesState } from '../game/Rules';

// Message type constants
export const MSG = {
  // Client → Server
  INPUT: 0x01,
  JOIN_ROOM: 0x02,
  LEAVE_ROOM: 0x03,
  KICK_BALL: 0x04,
  PING: 0x05,
  CREATE_ROOM: 0x06,
  LIST_ROOMS: 0x07,
  CHOOSE_TEAM: 0x08,
  START_GAME: 0x09,
  SET_NAME: 0x0a,

  // Server → Client
  GAME_STATE: 0x80,
  ROOM_LIST: 0x81,
  ROOM_JOINED: 0x82,
  ROOM_LEFT: 0x83,
  GOAL: 0x84,
  GAME_OVER: 0x85,
  PONG: 0x86,
  ERROR: 0x87,
  PLAYER_JOINED: 0x88,
  PLAYER_LEFT: 0x89,
  GAME_STARTED: 0x8a,
  ROOM_STATE: 0x8b,
} as const;

export interface DecodedInput {
  dx: number;
  dy: number;
  kick: boolean;
  seq: number;
}

// ---- Encoding (Server → Client) ----

export function encodeGameState(
  gameState: GameState,
  rules: RulesState
): Buffer {
  const playerCount = gameState.players.size;
  // Header(1) + scores(2) + time(4) + freeze(1) + ball(8) + players(N * 18)
  // Player: id hash(4) + x(4) + y(4) + team(1) = 13 bytes
  const size = 1 + 2 + 4 + 1 + 8 + playerCount * 13;
  const buf = Buffer.alloc(size);
  let offset = 0;

  // Message type
  buf.writeUInt8(MSG.GAME_STATE, offset);
  offset += 1;

  // Scores
  buf.writeUInt8(gameState.scoreRed, offset);
  offset += 1;
  buf.writeUInt8(gameState.scoreBlue, offset);
  offset += 1;

  // Elapsed ticks
  buf.writeUInt32LE(gameState.elapsedTicks, offset);
  offset += 4;

  // Freeze timer active
  buf.writeUInt8(rules.freezeTimer > 0 ? 1 : 0, offset);
  offset += 1;

  // Ball position (float32)
  buf.writeFloatLE(gameState.ball.pos.x, offset);
  offset += 4;
  buf.writeFloatLE(gameState.ball.pos.y, offset);
  offset += 4;

  // Players
  for (const [id, player] of gameState.players) {
    buf.writeUInt32LE(hashId(id), offset);
    offset += 4;
    buf.writeFloatLE(player.disc.pos.x, offset);
    offset += 4;
    buf.writeFloatLE(player.disc.pos.y, offset);
    offset += 4;
    buf.writeUInt8(player.team === 'red' ? 0 : 1, offset);
    offset += 1;
  }

  return buf;
}

export function encodePong(clientTimestamp: number): Buffer {
  const buf = Buffer.alloc(9);
  buf.writeUInt8(MSG.PONG, 0);
  buf.writeDoubleBE(clientTimestamp, 1);
  return buf;
}

export function encodeGoal(team: string): Buffer {
  const buf = Buffer.alloc(2);
  buf.writeUInt8(MSG.GOAL, 0);
  buf.writeUInt8(team === 'red' ? 0 : 1, 1);
  return buf;
}

export function encodeGameOver(winner: string): Buffer {
  const buf = Buffer.alloc(2);
  buf.writeUInt8(MSG.GAME_OVER, 0);
  buf.writeUInt8(winner === 'red' ? 0 : winner === 'blue' ? 1 : 2, 1);
  return buf;
}

export function encodeError(message: string): Buffer {
  const msgBuf = Buffer.from(message, 'utf-8');
  const buf = Buffer.alloc(3 + msgBuf.length);
  buf.writeUInt8(MSG.ERROR, 0);
  buf.writeUInt16LE(msgBuf.length, 1);
  msgBuf.copy(buf, 3);
  return buf;
}

export function encodeRoomJoined(roomId: string, playerId: string): Buffer {
  const roomBuf = Buffer.from(roomId, 'utf-8');
  const playerBuf = Buffer.from(playerId, 'utf-8');
  const buf = Buffer.alloc(5 + roomBuf.length + playerBuf.length);
  buf.writeUInt8(MSG.ROOM_JOINED, 0);
  buf.writeUInt16LE(roomBuf.length, 1);
  roomBuf.copy(buf, 3);
  buf.writeUInt16LE(playerBuf.length, 3 + roomBuf.length);
  playerBuf.copy(buf, 5 + roomBuf.length);
  return buf;
}

export function encodeRoomList(
  rooms: { id: string; name: string; playerCount: number; maxPlayers: number }[]
): Buffer {
  // Build as JSON for room list (not performance critical)
  const json = JSON.stringify(rooms);
  const jsonBuf = Buffer.from(json, 'utf-8');
  const buf = Buffer.alloc(1 + jsonBuf.length);
  buf.writeUInt8(MSG.ROOM_LIST, 0);
  jsonBuf.copy(buf, 1);
  return buf;
}

export function encodeRoomState(
  roomInfo: {
    id: string;
    name: string;
    redTeam: { id: string; name: string }[];
    blueTeam: { id: string; name: string }[];
    spectators: { id: string; name: string }[];
    isPlaying: boolean;
  }
): Buffer {
  const json = JSON.stringify(roomInfo);
  const jsonBuf = Buffer.from(json, 'utf-8');
  const buf = Buffer.alloc(1 + jsonBuf.length);
  buf.writeUInt8(MSG.ROOM_STATE, 0);
  jsonBuf.copy(buf, 1);
  return buf;
}

export function encodeGameStarted(): Buffer {
  return Buffer.from([MSG.GAME_STARTED]);
}

export function encodePlayerEvent(
  type: typeof MSG.PLAYER_JOINED | typeof MSG.PLAYER_LEFT,
  playerName: string
): Buffer {
  const nameBuf = Buffer.from(playerName, 'utf-8');
  const buf = Buffer.alloc(3 + nameBuf.length);
  buf.writeUInt8(type, 0);
  buf.writeUInt16LE(nameBuf.length, 1);
  nameBuf.copy(buf, 3);
  return buf;
}

// ---- Decoding (Client → Server) ----

export function decodeInput(data: Buffer): DecodedInput | null {
  if (data.length < 14 || data.readUInt8(0) !== MSG.INPUT) return null;
  return {
    dx: data.readFloatLE(1),
    dy: data.readFloatLE(5),
    kick: data.readUInt8(9) === 1,
    seq: data.readUInt32LE(10),
  };
}

export interface JoinRoomMessage {
  type: typeof MSG.JOIN_ROOM;
  roomId: string;
}

export interface CreateRoomMessage {
  type: typeof MSG.CREATE_ROOM;
  roomName: string;
}

export interface ChooseTeamMessage {
  type: typeof MSG.CHOOSE_TEAM;
  team: 'red' | 'blue';
}

export interface SetNameMessage {
  type: typeof MSG.SET_NAME;
  name: string;
}

export function decodeClientMessage(
  data: Buffer
): { type: number; payload: any } | null {
  if (data.length < 1) return null;
  const type = data.readUInt8(0);

  switch (type) {
    case MSG.INPUT:
      return { type, payload: decodeInput(data) };

    case MSG.JOIN_ROOM: {
      const roomIdLen = data.readUInt16LE(1);
      const roomId = data.subarray(3, 3 + roomIdLen).toString('utf-8');
      return { type, payload: { roomId } };
    }

    case MSG.CREATE_ROOM: {
      const nameLen = data.readUInt16LE(1);
      const roomName = data.subarray(3, 3 + nameLen).toString('utf-8');
      return { type, payload: { roomName } };
    }

    case MSG.CHOOSE_TEAM: {
      const teamByte = data.readUInt8(1);
      return { type, payload: { team: teamByte === 0 ? 'red' : 'blue' } };
    }

    case MSG.START_GAME:
      return { type, payload: {} };

    case MSG.LEAVE_ROOM:
      return { type, payload: {} };

    case MSG.LIST_ROOMS:
      return { type, payload: {} };

    case MSG.SET_NAME: {
      const nameLen = data.readUInt16LE(1);
      const name = data.subarray(3, 3 + nameLen).toString('utf-8');
      return { type, payload: { name } };
    }

    case MSG.PING: {
      const timestamp = data.readDoubleBE(1);
      return { type, payload: { timestamp } };
    }

    default:
      return null;
  }
}

// Hash a UUID string to a 4-byte integer for compact binary
function hashId(id: string): number {
  let hash = 0;
  for (let i = 0; i < id.length; i++) {
    hash = (hash * 31 + id.charCodeAt(i)) | 0;
  }
  return hash >>> 0;
}
