import { PlayerSession } from '../network/PlayerSession';
import { GameState, Team } from '../game/GameState';
import { GameLoop, BroadcastFn } from '../game/GameLoop';
import {
  RulesState,
  createRulesState,
  startGame as startGameRules,
} from '../game/Rules';
import {
  encodeGameState,
  encodeGoal,
  encodeGameOver,
  encodeRoomState,
  encodeGameStarted,
  encodePlayerEvent,
  MSG,
} from '../network/Protocol';

export class Room {
  id: string;
  name: string;
  ownerId: string | null = null;
  maxPlayers: number = 10;
  players: Map<string, PlayerSession> = new Map();
  redTeam: string[] = [];
  blueTeam: string[] = [];
  gameState: GameState;
  rules: RulesState;
  gameLoop: GameLoop | null = null;
  private tickRate: number;

  constructor(id: string, name: string, tickRate: number = 60) {
    this.id = id;
    this.name = name;
    this.tickRate = tickRate;
    this.gameState = new GameState();
    this.rules = createRulesState();
  }

  addPlayer(session: PlayerSession): boolean {
    if (this.players.size >= this.maxPlayers) return false;

    // First player becomes owner
    if (this.ownerId === null) {
      this.ownerId = session.id;
    }

    this.players.set(session.id, session);
    session.roomId = this.id;

    // Notify others
    this.broadcast(encodePlayerEvent(MSG.PLAYER_JOINED, session.name));

    // Send room state to all
    this.broadcastRoomState();
    return true;
  }

  removePlayer(sessionId: string): void {
    const session = this.players.get(sessionId);
    if (!session) return;

    // Remove from teams
    this.redTeam = this.redTeam.filter((id) => id !== sessionId);
    this.blueTeam = this.blueTeam.filter((id) => id !== sessionId);

    // Remove from game state if playing
    this.gameState.removePlayer(sessionId);

    session.roomId = null;
    session.team = null;
    this.players.delete(sessionId);

    // Transfer ownership if owner left
    if (this.ownerId === sessionId) {
      const next = this.players.keys().next();
      this.ownerId = next.done ? null : next.value;
    }

    this.broadcast(encodePlayerEvent(MSG.PLAYER_LEFT, session.name));
    this.broadcastRoomState();

    // Stop game if not enough players
    if (this.rules.isPlaying && (this.redTeam.length === 0 || this.blueTeam.length === 0)) {
      this.stopGame();
    }
  }

  chooseTeam(sessionId: string, team: Team): void {
    const session = this.players.get(sessionId);
    if (!session) return;
    if (this.rules.isPlaying) return;

    // Remove from current team
    this.redTeam = this.redTeam.filter((id) => id !== sessionId);
    this.blueTeam = this.blueTeam.filter((id) => id !== sessionId);

    // Add to new team
    if (team === 'red') {
      this.redTeam.push(sessionId);
    } else {
      this.blueTeam.push(sessionId);
    }

    session.team = team;
    this.broadcastRoomState();
  }

  startGame(requesterId: string): boolean {
    if (requesterId !== this.ownerId) return false;
    if (this.redTeam.length === 0 || this.blueTeam.length === 0) return false;
    if (this.rules.isPlaying) return false;

    // Initialize game state with players
    this.gameState = new GameState();
    this.rules = createRulesState();

    for (const playerId of this.redTeam) {
      const session = this.players.get(playerId);
      if (session) {
        this.gameState.addPlayer(playerId, session.name, 'red');
      }
    }
    for (const playerId of this.blueTeam) {
      const session = this.players.get(playerId);
      if (session) {
        this.gameState.addPlayer(playerId, session.name, 'blue');
      }
    }

    startGameRules(this.gameState, this.rules);

    const broadcastFn: BroadcastFn = (gs, rules, goalTeam) => {
      this.broadcast(encodeGameState(gs, rules));

      if (goalTeam) {
        this.broadcast(encodeGoal(goalTeam));
      }

      if (rules.winner) {
        this.broadcast(encodeGameOver(rules.winner));
        this.stopGame();
      }
    };

    this.gameLoop = new GameLoop(
      this.gameState,
      this.rules,
      broadcastFn,
      this.tickRate
    );
    this.gameLoop.start();

    this.broadcast(encodeGameStarted());
    return true;
  }

  stopGame(): void {
    if (this.gameLoop) {
      this.gameLoop.stop();
      this.gameLoop = null;
    }
    this.rules.isPlaying = false;
    this.broadcastRoomState();
  }

  broadcast(data: Buffer): void {
    for (const session of this.players.values()) {
      session.send(data);
    }
  }

  broadcastRoomState(): void {
    const info = {
      id: this.id,
      name: this.name,
      ownerId: this.ownerId,
      redTeam: this.redTeam.map((id) => ({
        id,
        name: this.players.get(id)?.name || 'Unknown',
      })),
      blueTeam: this.blueTeam.map((id) => ({
        id,
        name: this.players.get(id)?.name || 'Unknown',
      })),
      spectators: Array.from(this.players.values())
        .filter(
          (s) => !this.redTeam.includes(s.id) && !this.blueTeam.includes(s.id)
        )
        .map((s) => ({ id: s.id, name: s.name })),
      isPlaying: this.rules.isPlaying,
    };
    this.broadcast(encodeRoomState(info));
  }

  get playerCount(): number {
    return this.players.size;
  }

  isEmpty(): boolean {
    return this.players.size === 0;
  }
}
