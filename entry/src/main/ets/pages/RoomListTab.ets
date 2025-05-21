import { Room } from "../tcp/TCPResponse";
import TCPService from "../tcp/TCPService";
import { AnimateToExample } from "./AnimateToExample";
import { IndexController } from "./Index";
import RotateLoading from "./RotateLoading";

class DividerTmp {
  strokeWidth: Length = 1;
  startMargin: Length = 60;
  endMargin: Length = 10;
  color: ResourceColor = '#ffe9f0f0';

  constructor(strokeWidth: Length, startMargin: Length, endMargin: Length, color: ResourceColor) {
    this.strokeWidth = strokeWidth;
    this.startMargin = startMargin;
    this.endMargin = endMargin;
    this.color = color;
  }
}

@Component
export default struct RoomListTab {
  @Prop controller: IndexController;
  @State egDivider: DividerTmp = new DividerTmp(1, 60, 10, '#ffe9f0f0');
  @State datas: Room[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.getRoomList();
  }

  build() {
    if (this.isLoading) {
      RotateLoading();
    } else if (this.datas.length == 0) {
      Text('No rooms available')
    } else {
      List() {
        ForEach(this.datas, (item: Room) => {
          ListItem() {
            Row() {
              Text(item.id)
                .fontSize(20)
            }
            .width('100%')
            .height(70)
          }
          .backgroundColor('#ffa1a1f1')
          .onClick(()=>{
            this.controller.goToPage('RoomPage', item.id);
          })
        }, (item: string) => JSON.stringify(item))
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Auto)
      .divider(this.egDivider)
    }
  }

  getRoomList(): boolean {
    this.isLoading = true;
    TCPService.getInstance().getRoomList()
      .then((resp) => {
        this.datas = resp;
        this.isLoading = false;
      })
      .catch((err: Error) => {
        console.error('Error:', err.message);
        return false; // 所有异常情况统一返回 false
      });
    return true;
  }
}