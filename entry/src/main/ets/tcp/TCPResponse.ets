export default class TCPResponse<T> {
  code: number = 0;
  message: string = '';
  data?: T;
}

export class SignInResponse {
  token: string = '';
}

export class Player {
  id: string = '';
  level: number = 0;
  name: string = '';
  color: string = '';
}

export class Stone {
  x?: number;
  y?: number;
  color?: string;
}


export class Node {
  stone?: Stone;
  children?: Node[];
}

export class Board {
  width?: number;
  height?: number;
  data?: string;
  tree?: Node;
}

export class Room {
  id?: string;
  players?: Player[];
  board?: Board;
  moveTime?: number;
  preTime?: number;
  readSecondCount?: number;
}

export class ChatMessage {
  room_id?: string;
  uid?: string;
  name?: string;
  text?: string;
}

export class GameMatchResponse {
  waiting_seconds?: number;
}

export class StartGameData {
  room?: Room;
}

export class MoveData {
  room_id?: string;
  player_id?: string;
  stone?: Stone;
  board?: Board;
}

export class MoveTimeoutMessage {
  room_id?: string;
  player_id?: string;
}

export class RClock {
  preTime: number = 0;
  readSecondCount: number = 0;
  moveTime: number = 0;
}

export class ClockTickMessage {
  room_id?: string;
  b_clock?: RClock;
  w_clock?: RClock;
}

