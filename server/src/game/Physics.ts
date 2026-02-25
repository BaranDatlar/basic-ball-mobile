import { Vec2 } from '../utils/Vec2';

export interface Disc {
  pos: Vec2;
  vel: Vec2;
  radius: number;
  damping: number;
  invMass: number;
  bounce: number;
}

// Field dimensions
export const FIELD_WIDTH = 1100;
export const FIELD_HEIGHT = 600;
export const GOAL_HEIGHT = 150;

// Goal Y bounds (centered)
const GOAL_Y_MIN = (FIELD_HEIGHT - GOAL_HEIGHT) / 2;
const GOAL_Y_MAX = (FIELD_HEIGHT + GOAL_HEIGHT) / 2;
const GOAL_DEPTH = 40;

// Disc presets
export const PLAYER_DISC: Omit<Disc, 'pos' | 'vel'> = {
  radius: 26,
  damping: 0.96,
  invMass: 0.5,
  bounce: 0.2,
};

export const BALL_DISC: Omit<Disc, 'pos' | 'vel'> = {
  radius: 18,
  damping: 0.99,
  invMass: 1.0,
  bounce: 0.75,
};

export const KICK_FORCE = 8.0;
export const KICK_RADIUS = 55; // generous range for mobile
export const PLAYER_SPEED = 5.5;
export const PLAYER_MAX_SPEED = 6.0;
export const BALL_MAX_SPEED = 15.0;

export function createDisc(
  x: number,
  y: number,
  preset: Omit<Disc, 'pos' | 'vel'>
): Disc {
  return {
    pos: new Vec2(x, y),
    vel: new Vec2(0, 0),
    ...preset,
  };
}

export function stepPhysics(
  ball: Disc,
  players: Disc[],
  dt: number
): 'red' | 'blue' | null {
  const allDiscs = [ball, ...players];

  // 1. Apply velocities
  for (const disc of allDiscs) {
    disc.pos.x += disc.vel.x * dt;
    disc.pos.y += disc.vel.y * dt;
  }

  // 2. Apply damping + speed cap
  for (const disc of allDiscs) {
    disc.vel.x *= disc.damping;
    disc.vel.y *= disc.damping;
    // Stop very small velocities
    if (Math.abs(disc.vel.x) < 0.01) disc.vel.x = 0;
    if (Math.abs(disc.vel.y) < 0.01) disc.vel.y = 0;
  }

  // 3. Speed cap for ball
  const ballSpeed = Math.sqrt(ball.vel.x * ball.vel.x + ball.vel.y * ball.vel.y);
  if (ballSpeed > BALL_MAX_SPEED) {
    const scale = BALL_MAX_SPEED / ballSpeed;
    ball.vel.x *= scale;
    ball.vel.y *= scale;
  }

  // Speed cap for players
  for (const disc of players) {
    const speed = Math.sqrt(disc.vel.x * disc.vel.x + disc.vel.y * disc.vel.y);
    if (speed > PLAYER_MAX_SPEED) {
      const scale = PLAYER_MAX_SPEED / speed;
      disc.vel.x *= scale;
      disc.vel.y *= scale;
    }
  }

  // 3. Wall collisions for players
  for (const disc of players) {
    wallCollision(disc);
  }

  // 4. Wall collision for ball (with goal openings)
  ballWallCollision(ball);

  // 5. Disc-disc collisions
  for (let i = 0; i < allDiscs.length; i++) {
    for (let j = i + 1; j < allDiscs.length; j++) {
      resolveCollision(allDiscs[i], allDiscs[j]);
    }
  }

  // 6. Goal check
  return checkGoal(ball);
}

function wallCollision(disc: Disc): void {
  const r = disc.radius;

  // Left wall
  if (disc.pos.x - r < 0) {
    disc.pos.x = r;
    disc.vel.x = Math.abs(disc.vel.x) * disc.bounce;
  }
  // Right wall
  if (disc.pos.x + r > FIELD_WIDTH) {
    disc.pos.x = FIELD_WIDTH - r;
    disc.vel.x = -Math.abs(disc.vel.x) * disc.bounce;
  }
  // Top wall
  if (disc.pos.y - r < 0) {
    disc.pos.y = r;
    disc.vel.y = Math.abs(disc.vel.y) * disc.bounce;
  }
  // Bottom wall
  if (disc.pos.y + r > FIELD_HEIGHT) {
    disc.pos.y = FIELD_HEIGHT - r;
    disc.vel.y = -Math.abs(disc.vel.y) * disc.bounce;
  }
}

function ballWallCollision(ball: Disc): void {
  const r = ball.radius;

  // Top wall
  if (ball.pos.y - r < 0) {
    ball.pos.y = r;
    ball.vel.y = Math.abs(ball.vel.y) * ball.bounce;
  }
  // Bottom wall
  if (ball.pos.y + r > FIELD_HEIGHT) {
    ball.pos.y = FIELD_HEIGHT - r;
    ball.vel.y = -Math.abs(ball.vel.y) * ball.bounce;
  }

  // Left wall — check if ball is in goal opening
  if (ball.pos.x - r < 0) {
    if (ball.pos.y > GOAL_Y_MIN && ball.pos.y < GOAL_Y_MAX) {
      // Ball is in goal area — allow it, but clamp within goal depth
      if (ball.pos.x - r < -GOAL_DEPTH) {
        ball.pos.x = -GOAL_DEPTH + r;
        ball.vel.x = Math.abs(ball.vel.x) * ball.bounce;
      }
      // Clamp Y within goal posts
      if (ball.pos.y - r < GOAL_Y_MIN) {
        ball.pos.y = GOAL_Y_MIN + r;
        ball.vel.y = Math.abs(ball.vel.y) * ball.bounce;
      }
      if (ball.pos.y + r > GOAL_Y_MAX) {
        ball.pos.y = GOAL_Y_MAX - r;
        ball.vel.y = -Math.abs(ball.vel.y) * ball.bounce;
      }
    } else {
      ball.pos.x = r;
      ball.vel.x = Math.abs(ball.vel.x) * ball.bounce;
    }
  }

  // Right wall — check if ball is in goal opening
  if (ball.pos.x + r > FIELD_WIDTH) {
    if (ball.pos.y > GOAL_Y_MIN && ball.pos.y < GOAL_Y_MAX) {
      if (ball.pos.x + r > FIELD_WIDTH + GOAL_DEPTH) {
        ball.pos.x = FIELD_WIDTH + GOAL_DEPTH - r;
        ball.vel.x = -Math.abs(ball.vel.x) * ball.bounce;
      }
      if (ball.pos.y - r < GOAL_Y_MIN) {
        ball.pos.y = GOAL_Y_MIN + r;
        ball.vel.y = Math.abs(ball.vel.y) * ball.bounce;
      }
      if (ball.pos.y + r > GOAL_Y_MAX) {
        ball.pos.y = GOAL_Y_MAX - r;
        ball.vel.y = -Math.abs(ball.vel.y) * ball.bounce;
      }
    } else {
      ball.pos.x = FIELD_WIDTH - r;
      ball.vel.x = -Math.abs(ball.vel.x) * ball.bounce;
    }
  }
}

function resolveCollision(a: Disc, b: Disc): void {
  const dx = b.pos.x - a.pos.x;
  const dy = b.pos.y - a.pos.y;
  const distSq = dx * dx + dy * dy;
  const minDist = a.radius + b.radius;

  if (distSq >= minDist * minDist || distSq === 0) return;

  const dist = Math.sqrt(distSq);
  const nx = dx / dist;
  const ny = dy / dist;

  // Separate overlapping discs
  const overlap = minDist - dist;
  const totalInvMass = a.invMass + b.invMass;
  if (totalInvMass === 0) return;

  a.pos.x -= nx * (overlap * a.invMass / totalInvMass);
  a.pos.y -= ny * (overlap * a.invMass / totalInvMass);
  b.pos.x += nx * (overlap * b.invMass / totalInvMass);
  b.pos.y += ny * (overlap * b.invMass / totalInvMass);

  // Relative velocity along collision normal
  const dvx = a.vel.x - b.vel.x;
  const dvy = a.vel.y - b.vel.y;
  const dvn = dvx * nx + dvy * ny;

  // Don't resolve if velocities are separating
  if (dvn < 0) return;

  const restitution = Math.max(a.bounce, b.bounce);
  const impulse = (1 + restitution) * dvn / totalInvMass;

  a.vel.x -= impulse * a.invMass * nx;
  a.vel.y -= impulse * a.invMass * ny;
  b.vel.x += impulse * b.invMass * nx;
  b.vel.y += impulse * b.invMass * ny;
}

function checkGoal(ball: Disc): 'red' | 'blue' | null {
  // Ball fully past left wall inside goal area → blue scores
  if (
    ball.pos.x + ball.radius < 0 &&
    ball.pos.y > GOAL_Y_MIN &&
    ball.pos.y < GOAL_Y_MAX
  ) {
    return 'blue';
  }
  // Ball fully past right wall inside goal area → red scores
  if (
    ball.pos.x - ball.radius > FIELD_WIDTH &&
    ball.pos.y > GOAL_Y_MIN &&
    ball.pos.y < GOAL_Y_MAX
  ) {
    return 'red';
  }
  return null;
}
