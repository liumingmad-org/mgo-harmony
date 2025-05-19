import { Room } from "../tcp/TCPResponse";
import TCPService from "../tcp/TCPService";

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
export default struct RoomListPage {
  @Prop pageStack: NavPathStack;
  @State egDivider: DividerTmp = new DividerTmp(1, 60, 10, '#ffe9f0f0');
  @State data: Room[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.getRoomList();
  }

  build() {
    if (this.isLoading) {
      Progress({ value: 40, total: 150, type: ProgressType.Ring }).width(100).height(100)
    } else {
      List() {
        ForEach(this.data, (item: string) => {
          ListItem() {
            Row() {
              Text(item).fontSize(20)
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)
          }
        }, (item: string) => JSON.stringify(item))
      }
      .scrollBar(BarState.Auto)
      .divider(this.egDivider)
      .backgroundColor('#FFF1F3F5')
      .alignListItem(ListItemAlign.Center)
    }
  }

  getRoomList(): boolean {
    this.isLoading = true;
    TCPService.getInstance().getRoomList()
      .then((resp) => {
        this.data = resp;
        this.isLoading = false;
      })
      .catch((err: Error) => {
        console.error('Error:', err.message);
        return false; // 所有异常情况统一返回 false
      });
    return true;
  }
}