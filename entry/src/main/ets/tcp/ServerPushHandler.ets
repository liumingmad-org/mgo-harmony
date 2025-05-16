import { ArrayList, List } from "@kit.ArkTS";

export class PushMessage<T> {
  action?: string;
  data?: T;
}

export class PushMessageListener {
  // 匹配到对手，开始游戏
  // Function(StartGameData)? onStartGame;
  public onStartGame?: ()=>void;

  // room内有人落子
  // final void Function(MoveData)? onMove;
  public onMove?: ()=>void;

  // room内有人发信息
  // final void Function(ChatMessage)? onChat;
  public onChat?: ()=>void;

  // room内落子超时
  // final void Function(MoveTimeoutMessage)? onMoveTimeout;
  public onMoveTimeout?: ()=>void;

  // room内时钟走动
  // final void Function(ClockTickMessage)? onClockTick;
  public onClockTick?: ()=>void;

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
      // StartGameData data = StartGameData.fromJson(pmsg.data!);
      // listener.onStartGame?.call(data);

    } else if (pmsg.action == 'move') {
      // MoveData data = MoveData.fromJson(pmsg.data!);
      // listener.onMove?.call(data);

    } else if (pmsg.action == 'chat_message') {
      // ChatMessage data = ChatMessage.fromJson(pmsg.data!);
      // listener.onChat?.call(data);

    } else if (pmsg.action == 'move_timeout') {
      // MoveTimeoutMessage data = MoveTimeoutMessage.fromJson(pmsg.data!);
      // listener.onMoveTimeout?.call(data);

    } else if (pmsg.action == 'clock_tick') {
      // ClockTickMessage data = ClockTickMessage.fromJson(pmsg.data!);
      // listener.onClockTick?.call(data);
    }
  }
}
}