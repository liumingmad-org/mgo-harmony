import { Stone } from "./TCPResponse";

export default class TCPRequest<T> {
  action?: string;
  data?: T;
}

export class SignInRequest {
  tcpToken?: string;
  token?: string;
}

export class RoomRequest {
  room_id?: string;
}

export class GameMatchRequest {
  level?: number;
  preTime?: number;
  readSecondCount?: number;
  moveTime?: number;
}

export class MoveRequest {
  room_id?: string;
  stone?: Stone;
}

export class ChatMessageRequest {
  room_id?: string;
  text?: string;
}