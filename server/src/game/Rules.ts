import { GameState, Team } from './GameState';

export const SCORE_LIMIT = 5;
export const FREEZE_TICKS = 90; // 1.5 seconds at 60 ticks/s
export const GAME_DURATION_TICKS = 60 * 60 * 3; // 3 minutes

export interface RulesState {
  freezeTimer: number;
  isPlaying: boolean;
  winner: Team | 'draw' | null;
  lastGoalTeam: Team | null;
}

export function createRulesState(): RulesState {
  return {
    freezeTimer: 0,
    isPlaying: false,
    winner: null,
    lastGoalTeam: null,
  };
}

export function handleGoal(
  gameState: GameState,
  rules: RulesState,
  scoringTeam: Team
): void {
  if (scoringTeam === 'red') {
    gameState.scoreRed++;
  } else {
    gameState.scoreBlue++;
  }

  rules.lastGoalTeam = scoringTeam;
  rules.freezeTimer = FREEZE_TICKS;

  // Check win condition
  if (gameState.scoreRed >= SCORE_LIMIT) {
    rules.winner = 'red';
    rules.isPlaying = false;
  } else if (gameState.scoreBlue >= SCORE_LIMIT) {
    rules.winner = 'blue';
    rules.isPlaying = false;
  }
}

export function tickRules(gameState: GameState, rules: RulesState): void {
  if (!rules.isPlaying) return;

  if (rules.freezeTimer > 0) {
    rules.freezeTimer--;
    if (rules.freezeTimer === 0 && rules.winner === null) {
      gameState.resetPositions();
    }
    return;
  }

  gameState.elapsedTicks++;

  // Time limit check
  if (gameState.elapsedTicks >= GAME_DURATION_TICKS) {
    if (gameState.scoreRed > gameState.scoreBlue) {
      rules.winner = 'red';
    } else if (gameState.scoreBlue > gameState.scoreRed) {
      rules.winner = 'blue';
    } else {
      rules.winner = 'draw';
    }
    rules.isPlaying = false;
  }
}

export function startGame(gameState: GameState, rules: RulesState): void {
  gameState.reset();
  rules.freezeTimer = 0;
  rules.isPlaying = true;
  rules.winner = null;
  rules.lastGoalTeam = null;
}
