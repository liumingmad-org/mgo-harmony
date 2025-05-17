import { Stone } from "./TCPResponse";

export default class TCPRequest<T> {
  action?: string;
  data?: T;
}

export class SignInRequest {
  tcpToken?: string;
  token?: string;
}

export class EnterRoomRequest {
  room_id?: string;
}

export class ExitRoomRequest {
  room_id?: string;
}

export class GetRoomInfoResquest {
  room_id?: string;
}

export class GaveUpRequest {
  room_id?: string;
}

export class GetChatMessagesRequest {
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