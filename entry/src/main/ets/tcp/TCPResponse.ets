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
  x: number = -1;
  y: number = -1;
  color: string = 'X';
}


export class Node {
  stone: Stone = {
    x: 0,
    y: 0,
    color: ""
  };
  children: Node[] = [];
}

export class Board {
  width: number = 0;
  height: number = 0;
  data: string = '';
  tree: Node = {
    stone: new Stone,
    children: []
  };
}

export class Room {
  id: string = '';
  players: Player[] = [];
  board: Board = {
    width: 0,
    height: 0,
    data: "",
    tree: new Node
  };
  moveTime: number = 0;
  preTime: number = 0;
  readSecondCount: number = 0;
}

export class ChatMessage {
  room_id: string = '';
  uid: string = '';
  name: string = '';
  text: string = '';
}

export class GameMatchResponse {
  waiting_seconds: number = 0;
}

export class StartGameData {
  room?: Room;
}

export class MoveData {
  room_id: string = '';
  player_id: string = '';
  stone: Stone = {
    x: 0,
    y: 0,
    color: ""
  };
  board: Board = {
    width: 0,
    height: 0,
    data: "",
    tree: new Node
  };
}

export class MoveTimeoutMessage {
  room_id: string = '';
  player_id: string = '';
}

export class RClock {
  preTime: number = 0;
  readSecondCount: number = 0;
  moveTime: number = 0;
}

export class ClockTickMessage {
  room_id: string = '';
  b_clock: RClock = {
    preTime: 0,
    readSecondCount: 0,
    moveTime: 0
  };
  w_clock: RClock = {
    preTime: 0,
    readSecondCount: 0,
    moveTime: 0
  };
}

