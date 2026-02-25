import { v4 as uuidv4 } from 'uuid';
import { Room } from './Room';

export class RoomManager {
  private rooms: Map<string, Room> = new Map();
  private tickRate: number;

  constructor(tickRate: number = 60) {
    this.tickRate = tickRate;
  }

  createRoom(name: string): Room {
    const id = uuidv4().slice(0, 8);
    const room = new Room(id, name, this.tickRate);
    this.rooms.set(id, room);
    return room;
  }

  removeRoom(roomId: string): void {
    const room = this.rooms.get(roomId);
    if (room) {
      room.stopGame();
      this.rooms.delete(roomId);
    }
  }

  getRoom(roomId: string): Room | undefined {
    return this.rooms.get(roomId);
  }

  listRooms(): {
    id: string;
    name: string;
    playerCount: number;
    maxPlayers: number;
  }[] {
    return Array.from(this.rooms.values()).map((room) => ({
      id: room.id,
      name: room.name,
      playerCount: room.playerCount,
      maxPlayers: room.maxPlayers,
    }));
  }

  cleanup(): void {
    for (const [id, room] of this.rooms) {
      if (room.isEmpty()) {
        room.stopGame();
        this.rooms.delete(id);
      }
    }
  }
}
