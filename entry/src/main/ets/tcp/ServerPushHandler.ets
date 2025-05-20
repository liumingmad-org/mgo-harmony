import { ArrayList, List } from "@kit.ArkTS";
import { ChatMessage, ClockTickMessage, MoveData, MoveTimeoutMessage, StartGameData } from "./TCPResponse";

export class PushMessage<T> {
  action?: string;
  data?: T;
}

export interface  PushMessageListener {
  // 匹配到对手，开始游戏
  onStartGame?: (data: StartGameData)=>void;

  // room内有人落子
  onMove?: (data: MoveData)=>void;

  // room内有人发信息
  onChat?: (data: ChatMessage)=>void;

  // room内落子超时
  onMoveTimeout?: (data: MoveTimeoutMessage)=>void;

  // room内时钟走动
  onClockTick?: (data: ClockTickMessage)=>void;

}

export default class ServerPushHandler {
  private _messageListeners: List<PushMessageListener> = new List<PushMessageListener>();

  addMessageListener(listener: PushMessageListener): void {
    this._messageListeners.add(listener);
  }

  removeMessageListener(listener: PushMessageListener) {
    if (listener == null) {
      return;
    }
    this._messageListeners.remove(listener);
  }

  run(json: string): void {
  let pmsg = JSON.parse(json) as PushMessage<string>;
  console.log("server push: " + pmsg);

  for (let listener of this._messageListeners) {
    if (pmsg.action == 'start_game') {
      let data: StartGameData = JSON.parse(pmsg.data!);
      listener.onStartGame?.(data);

    } else if (pmsg.action == 'move') {
      let data: MoveData = JSON.parse(pmsg.data!);
      listener.onMove?.(data);

    } else if (pmsg.action == 'chat_message') {
      let data: ChatMessage = JSON.parse(pmsg.data!);
      listener.onChat?.(data);

    } else if (pmsg.action == 'move_timeout') {
      let data: MoveTimeoutMessage = JSON.parse(pmsg.data!);
      listener.onMoveTimeout?.(data);

    } else if (pmsg.action == 'clock_tick') {
      let data: ClockTickMessage = JSON.parse(pmsg.data!);
      listener.onClockTick?.(data);
    }
  }
}
}