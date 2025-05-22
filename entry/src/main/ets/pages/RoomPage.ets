import { PushMessageListener } from "../tcp/ServerPushHandler";
import { ChatMessage, ClockTickMessage, MoveData, MoveTimeoutMessage, Room, StartGameData } from "../tcp/TCPResponse";
import TCPService from "../tcp/TCPService";
import BoardWidget from "./BoardWidget";
import GoBoard from "./BoardWidget";
import ChatWidget from "./ChatWidget";
import PlayerInfoWidget from "./PlayerInfoWidget";
import { RoomProvider } from "./RoomProvider";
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
  private pushMessageListener: PushMessageListener = {
    onStartGame(data: StartGameData) {

    },

    onMove(data: MoveData) {

    },

    onChat(data: ChatMessage) {

    },

    onMoveTimeout(data: MoveTimeoutMessage) {

    },

    onClockTick(data: ClockTickMessage) {
      // _blackTimeText.preTime = data.b_clock.preTime;
      // _blackTimeText.readSecondCount = data.b_clock.readSecondCount;
      // _blackTimeText.moveTime = data.b_clock.moveTime;
      //
      // _whiteTimeText.preTime = data.w_clock.preTime;
      // _whiteTimeText.readSecondCount = data.w_clock.readSecondCount;
      // _whiteTimeText.moveTime = data.w_clock.moveTime;
    },
  };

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

    this.blackName = this.provider.getBalckPlayer().name;
    this.whiteName = this.provider.getWhitePlayer().name;
  }
}