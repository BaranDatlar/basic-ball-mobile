import { Vec2 } from '../utils/Vec2';
import { stepPhysics, PLAYER_SPEED, KICK_FORCE, KICK_RADIUS, BALL_MAX_SPEED } from './Physics';
import { GameState } from './GameState';
import { RulesState, tickRules, handleGoal } from './Rules';

export interface PlayerInput {
  dx: number;
  dy: number;
  kick: boolean;
  seq: number;
}

export type BroadcastFn = (
  gameState: GameState,
  rules: RulesState,
  goalTeam: string | null
) => void;

export class GameLoop {
  gameState: GameState;
  rules: RulesState;
  private intervalId: ReturnType<typeof setInterval> | null = null;
  private pendingInputs: Map<string, PlayerInput> = new Map();
  private broadcastFn: BroadcastFn;
  private tickRate: number;

  constructor(
    gameState: GameState,
    rules: RulesState,
    broadcastFn: BroadcastFn,
    tickRate: number = 60
  ) {
    this.gameState = gameState;
    this.rules = rules;
    this.broadcastFn = broadcastFn;
    this.tickRate = tickRate;
  }

  start(): void {
    if (this.intervalId !== null) return;
    const interval = 1000 / this.tickRate;
    this.intervalId = setInterval(() => this.tick(), interval);
  }

  stop(): void {
    if (this.intervalId !== null) {
      clearInterval(this.intervalId);
      this.intervalId = null;
    }
  }

  setInput(playerId: string, input: PlayerInput): void {
    this.pendingInputs.set(playerId, input);
  }

  private tick(): void {
    // 1. Process inputs
    this.processInputs();

    // 2. Step physics (only if not frozen)
    let goalTeam: string | null = null;
    if (this.rules.isPlaying && this.rules.freezeTimer === 0) {
      const result = stepPhysics(
        this.gameState.ball,
        this.gameState.getAllDiscs(),
        1.0 // fixed timestep
      );

      if (result) {
        handleGoal(this.gameState, this.rules, result);
        goalTeam = result;
      }
    }

    // 3. Tick rules (freeze timer, time limit)
    tickRules(this.gameState, this.rules);

    // 4. Broadcast state
    this.broadcastFn(this.gameState, this.rules, goalTeam);
  }

  private processInputs(): void {
    if (!this.rules.isPlaying || this.rules.freezeTimer > 0) {
      this.pendingInputs.clear();
      return;
    }

    for (const [playerId, input] of this.pendingInputs) {
      const player = this.gameState.players.get(playerId);
      if (!player) continue;

      // Apply movement — SET velocity directly, don't accumulate
      const dx = Math.max(-1, Math.min(1, input.dx));
      const dy = Math.max(-1, Math.min(1, input.dy));
      const inputVec = new Vec2(dx, dy);
      const len = inputVec.length();

      if (len > 0) {
        const normalized = len > 1 ? inputVec.scale(1 / len) : inputVec;
        player.disc.vel.x = normalized.x * PLAYER_SPEED;
        player.disc.vel.y = normalized.y * PLAYER_SPEED;
      }

      // Apply kick
      if (input.kick) {
        const ball = this.gameState.ball;
        const dist = player.disc.pos.distanceTo(ball.pos);

        if (dist < KICK_RADIUS) {
          const dir = ball.pos.sub(player.disc.pos).normalize();
          ball.vel.x += dir.x * KICK_FORCE;
          ball.vel.y += dir.y * KICK_FORCE;
        }
      }
    }

    this.pendingInputs.clear();
  }
}
