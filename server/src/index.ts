import 'dotenv/config';
import { GameWebSocketServer } from './WebSocketServer';

const PORT = parseInt(process.env.PORT || '3000', 10);
const TICK_RATE = parseInt(process.env.TICK_RATE || '60', 10);

new GameWebSocketServer(PORT, TICK_RATE);
