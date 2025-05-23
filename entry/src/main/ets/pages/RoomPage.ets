import Global from "../common/Global";
import { PushMessageListener } from "../tcp/ServerPushHandler";
import {
  ChatMessage,
  ClockTickMessage,
  MoveData,
  MoveTimeoutMessage,
  RClock,
  Room,
  StartGameData,
  Stone
} from "../tcp/TCPResponse";
import TCPService from "../tcp/TCPService";
import BoardWidget from "./BoardWidget";
import GoBoard from "./BoardWidget";
import ChatWidget from "./ChatWidget";
import PlayerInfoWidget from "./PlayerInfoWidget";
import { RoomProvider, TimerText } from "./RoomProvider";
import RotateLoading from "./RotateLoading";
import { promptAction } from '@kit.ArkUI';


export class BoardController {
  refresh?: () => void = () => {};
  move: (x: number, y: number) => void = () => {};
}

@Builder
export function RoomBuilder(pageStack: NavPathStack) {
  RoomPage({ pageStack: pageStack });
}

@Component
export default struct RoomPage {
  @Prop pageStack: NavPathStack;
  @State isLoadingRoomInfo: boolean = true;
  // player info
  @State blackName: string = '';
  @State whiteName: string = '';
  @State blackTime: string = '';
  @State whiteTime: string = '';

  private roomId: string = '';
  private room?: Room;
  private provider?: RoomProvider;
  private pushMessageListener?: PushMessageListener;

  @State boardController: BoardController = {
    move: (x, y) => {
      // 检查是否应该自己落子
      if (this.waittingMoveColor != this.provider?.getSelfColor()) {
        console.log("please waitting opponent move");
        this.getUIContext().getPromptAction().showToast({
          message: "请等待对方落子",
          duration: 2000,
          showMode: promptAction.ToastShowMode.DEFAULT,
          bottom: 80
        });
        return;
      }

      // 通知服务器，落子
      TCPService.getInstance().postMove({
        room_id: this.roomId,
        stone: {
          x: x,
          y: y,
          color: this.provider.getSelfColor()
        }
      });
    }
  };
  @State board: string[] = [];
  private waittingMoveColor: string = 'B';

  aboutToAppear() {


    this.pushMessageListener = {
    //   onMoveTimeout: (data) {
    //   if (data.room_id == room.id) {
    //   String msg;
    //   if (data.player_id == Global.myInfo!.id) {
    //   msg = "你超时";
    // } else {
    //   msg = "对方超时";
    // }
    //   developer.log(msg);
    //   ToastUtils.showMacOSToast(_context, msg);
    // }
    // },

      onStartGame: (data) => {

      },

      onMove: (moveData) => {
        // TODO: has bug
        if (moveData.room_id == this.room!.id) {
          this.updateBoard(moveData.board.data);
          console.log('mgotest onMove updateBoard ' + this.board);

          let stone: Stone = moveData.stone;
          if (stone.color == 'B') {
            this.waittingMoveColor = 'W';
          } else if (stone.color == 'W') {
            this.waittingMoveColor = 'B';
          } else {
            this.waittingMoveColor = 'X';
          }

          // update _currNode
          // dfs(_rootNode, 0);
        }
        // refresh canvas
        this.boardController.refresh?.();
      },

      onChat: (data) => {

      },

      onMoveTimeout: (data) => {

      },

      onClockTick: (data) => {
        this.updateGoClock(data.b_clock!, data.w_clock!);
      },
    };
    TCPService.getInstance().getServerPushHandler().addMessageListener(this.pushMessageListener);
  }

  aboutToDisappear() {
    TCPService.getInstance().getServerPushHandler().removeMessageListener(this.pushMessageListener);
  }

  updateBoard(data: string) {
    this.board = data.split('');
  }

  initGoClock(preTime: number, readSecondCount: number, moveTime: number) {
    const bc: RClock = {
      preTime: preTime,
      readSecondCount: readSecondCount,
      moveTime: moveTime
    };
    const wc: RClock = {
      preTime: preTime,
      readSecondCount: readSecondCount,
      moveTime: moveTime
    };
    this.updateGoClock(bc, wc);
  }

  updateGoClock(bc: RClock, wc: RClock) {
    let bText = new TimerText(bc.preTime, bc.readSecondCount, bc.moveTime);
    this.blackTime = bText.getText();

    let wText = new TimerText(wc.preTime, wc.readSecondCount, wc.moveTime);
    this.whiteTime = wText.getText();
  }

  build() {
    NavDestination() {
      if (this.isLoadingRoomInfo) {
        RotateLoading();
      } else {
        Column() {
          // player info
          PlayerInfoWidget({
            blackName: this.blackName,
            whiteName: this.whiteName,
            blackTime: this.blackTime,
            whiteTime: this.whiteTime
          })
            .width('100%')
            .height('15%')

          // board
          BoardWidget({ board: this.board, boardController: this.boardController })
            .width('100%')
            .height('55%')
            .backgroundColor(Color.Green)

          // chat
          ChatWidget({ room: this.room })
            .width('100%')
            .height('40%')
            .backgroundColor(Color.Blue)
            .onClick(() => {
              console.log("refresh onClick ",  this.boardController.refresh);
              this.boardController.refresh?.();
            })
        }
      }
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.pageStack = context.pathStack;
      const json = this.pageStack.getParamByName('RoomPage') as Object[];
      this.roomId = json[0] as string;
      this.getRoomInfo(this.roomId);
    })
  }

  getRoomInfo(roomId: string) {
    this.isLoadingRoomInfo = true;
    TCPService.getInstance()
      .getRoomInfo(roomId)
      .then((room) => {
        this.initData(room);
      })
      .catch((err: Error) => {
        console.error(err.message);
      })
      .finally(() => {
        this.isLoadingRoomInfo = false;
      });
  }

  initData(room: Room) {
    this.room = room;
    this.provider = new RoomProvider(this.room);

    let color = this.provider.getCurrentNode().stone.color;
    if (color == 'B') {
      this.waittingMoveColor = 'W';
    } else if (color == 'W') {
      this.waittingMoveColor = 'B';
    } else if (color == 'T') {
      this.waittingMoveColor = 'B';
    } else {
      this.waittingMoveColor = 'X';
    }

    // player info
    this.blackName = this.provider.getBalckPlayer().name;
    this.whiteName = this.provider.getWhitePlayer().name;
    this.initGoClock(this.room?.preTime!, this.room?.readSecondCount!, this.room?.moveTime!);

    // board
    this.board = room.board.data.split('');
    this.boardController.refresh?.();

  }
}