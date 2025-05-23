import { ArrayList, List } from "@kit.ArkTS";
import { ChatMessage, ClockTickMessage, MoveData, MoveTimeoutMessage, StartGameData } from "./TCPResponse";

export class PushMessage {
  action?: string;
  data?: object;
}

export interface PushMessageListener {
  // 匹配到对手，开始游戏
  onStartGame?: (data: StartGameData) => void;

  // room内有人落子
  onMove?: (data: MoveData) => void;

  // room内有人发信息
  onChat?: (data: ChatMessage) => void;

  // room内落子超时
  onMoveTimeout?: (data: MoveTimeoutMessage) => void;

  // room内时钟走动
  onClockTick?: (data: ClockTickMessage) => void;

}

export default class ServerPushHandler {
  private _messageListeners: List<PushMessageListener> = new List<PushMessageListener>();

  addMessageListener(listener: PushMessageListener): void {
    this._messageListeners.add(listener);
  }

  removeMessageListener(listener?: PushMessageListener) {
    if (listener == null) {
      return;
    }
    this._messageListeners.remove(listener);
  }

  run(json: string): void {
    let pmsg: PushMessage | null = null;
    try {
      pmsg = JSON.parse(json) as PushMessage;
    } catch (e) {
      console.error('mgotest JSON解析失败:', json, e);
    }

    if (pmsg == null) {
      return;
    }

    for (let listener of this._messageListeners) {
      if (pmsg.action == 'start_game') {
        listener.onStartGame?.(pmsg.data as StartGameData);

      } else if (pmsg.action == 'move') {
        listener.onMove?.(pmsg.data as MoveData);

      } else if (pmsg.action == 'chat_message') {
        listener.onChat?.(pmsg.data as ChatMessage);

      } else if (pmsg.action == 'move_timeout') {
        listener.onMoveTimeout?.(pmsg.data as MoveTimeoutMessage);

      } else if (pmsg.action == 'clock_tick') {
        listener.onClockTick?.(pmsg.data as ClockTickMessage);
      }
    }
  }
}