export default class TCPResponse<T> {
  code: number = 0;
  message: string = '';
  data?: T;
}

export class SignInResponse {
  token: string = '';
}

export class Player {
  id?: string;
  level?: number;
  name?: string;
  color?: string;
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