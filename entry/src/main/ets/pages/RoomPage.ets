import { PushMessageListener } from "../tcp/ServerPushHandler";
import {
  ChatMessage,
  ClockTickMessage,
  MoveData,
  MoveTimeoutMessage,
  RClock,
  Room,
  StartGameData
} from "../tcp/TCPResponse";
import TCPService from "../tcp/TCPService";
import BoardWidget from "./BoardWidget";
import GoBoard from "./BoardWidget";
import ChatWidget from "./ChatWidget";
import PlayerInfoWidget from "./PlayerInfoWidget";
import { RoomProvider, TimerText } from "./RoomProvider";
import RotateLoading from "./RotateLoading";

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

  aboutToAppear() {

    this.pushMessageListener = {
      onStartGame: (data) => {

      },

      onMove: (data) => {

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
          BoardWidget({ room: this.room })
            .width('100%')
            .height('40%')
            .backgroundColor(Color.Green)

          // chat
          ChatWidget({ room: this.room })
            .width('100%')
            .height('45%')
            .backgroundColor(Color.Blue)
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

    // player info
    this.blackName = this.provider.getBalckPlayer().name;
    this.whiteName = this.provider.getWhitePlayer().name;
    this.initGoClock(this.room?.preTime!, this.room?.readSecondCount!, this.room?.moveTime!);

    // board
  }
}