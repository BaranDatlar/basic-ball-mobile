import { Vec2 } from '../utils/Vec2';
import {
  Disc,
  createDisc,
  PLAYER_DISC,
  BALL_DISC,
  FIELD_WIDTH,
  FIELD_HEIGHT,
} from './Physics';

export type Team = 'red' | 'blue';

export interface PlayerInfo {
  id: string;
  name: string;
  team: Team;
  disc: Disc;
}

export interface GameStateSnapshot {
  ball: { x: number; y: number };
  players: {
    id: string;
    x: number;
    y: number;
    team: Team;
  }[];
  scoreRed: number;
  scoreBlue: number;
  time: number;
}

// Kickoff positions
const RED_KICKOFF: Vec2[] = [
  new Vec2(FIELD_WIDTH * 0.25, FIELD_HEIGHT * 0.5),
  new Vec2(FIELD_WIDTH * 0.15, FIELD_HEIGHT * 0.3),
  new Vec2(FIELD_WIDTH * 0.15, FIELD_HEIGHT * 0.7),
  new Vec2(FIELD_WIDTH * 0.35, FIELD_HEIGHT * 0.3),
  new Vec2(FIELD_WIDTH * 0.35, FIELD_HEIGHT * 0.7),
];

const BLUE_KICKOFF: Vec2[] = [
  new Vec2(FIELD_WIDTH * 0.75, FIELD_HEIGHT * 0.5),
  new Vec2(FIELD_WIDTH * 0.85, FIELD_HEIGHT * 0.3),
  new Vec2(FIELD_WIDTH * 0.85, FIELD_HEIGHT * 0.7),
  new Vec2(FIELD_WIDTH * 0.65, FIELD_HEIGHT * 0.3),
  new Vec2(FIELD_WIDTH * 0.65, FIELD_HEIGHT * 0.7),
];

export class GameState {
  ball: Disc;
  players: Map<string, PlayerInfo> = new Map();
  scoreRed = 0;
  scoreBlue = 0;
  elapsedTicks = 0;

  constructor() {
    this.ball = createDisc(FIELD_WIDTH / 2, FIELD_HEIGHT / 2, BALL_DISC);
  }

  addPlayer(id: string, name: string, team: Team): PlayerInfo {
    const teamPlayers = this.getTeamPlayers(team);
    const positions = team === 'red' ? RED_KICKOFF : BLUE_KICKOFF;
    const posIndex = Math.min(teamPlayers.length, positions.length - 1);
    const pos = positions[posIndex];

    const player: PlayerInfo = {
      id,
      name,
      team,
      disc: createDisc(pos.x, pos.y, PLAYER_DISC),
    };
    this.players.set(id, player);
    return player;
  }

  removePlayer(id: string): void {
    this.players.delete(id);
  }

  getTeamPlayers(team: Team): PlayerInfo[] {
    return Array.from(this.players.values()).filter((p) => p.team === team);
  }

  getAllDiscs(): Disc[] {
    return Array.from(this.players.values()).map((p) => p.disc);
  }

  snapshot(): GameStateSnapshot {
    return {
      ball: { x: this.ball.pos.x, y: this.ball.pos.y },
      players: Array.from(this.players.values()).map((p) => ({
        id: p.id,
        x: p.disc.pos.x,
        y: p.disc.pos.y,
        team: p.team,
      })),
      scoreRed: this.scoreRed,
      scoreBlue: this.scoreBlue,
      time: this.elapsedTicks,
    };
  }

  resetPositions(): void {
    // Reset ball
    this.ball.pos.set(FIELD_WIDTH / 2, FIELD_HEIGHT / 2);
    this.ball.vel.set(0, 0);

    // Reset player positions
    let redIndex = 0;
    let blueIndex = 0;

    for (const player of this.players.values()) {
      if (player.team === 'red') {
        const pos = RED_KICKOFF[Math.min(redIndex, RED_KICKOFF.length - 1)];
        player.disc.pos.set(pos.x, pos.y);
        player.disc.vel.set(0, 0);
        redIndex++;
      } else {
        const pos = BLUE_KICKOFF[Math.min(blueIndex, BLUE_KICKOFF.length - 1)];
        player.disc.pos.set(pos.x, pos.y);
        player.disc.vel.set(0, 0);
        blueIndex++;
      }
    }
  }

  reset(): void {
    this.scoreRed = 0;
    this.scoreBlue = 0;
    this.elapsedTicks = 0;
    this.resetPositions();
  }
}
