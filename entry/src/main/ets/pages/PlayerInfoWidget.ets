import { Room } from "../tcp/TCPResponse";
import { RoomProvider } from "./RoomProvider";

@Component
export default struct PlayerInfoWidget {
  @Prop blackName: string;
  @Prop whiteName: string;

  aboutToAppear() {
  }

  build() {
    Row() {
      Column() {
        // black
        Image($r('sys.media.wifi_router_fill'))
          .width(10)
          .height(10)
        Text(this.blackName)
        Text('10:30')
      }

      Column() {
        // white
        Image($r('sys.media.wifi_router_fill'))
          .width(10)
          .height(10)
        Text(this.whiteName)
        Text('10:30')
      }
    }
  }
}