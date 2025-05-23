import { ChatMessage, Room } from "../tcp/TCPResponse";
import TCPService from "../tcp/TCPService";
import { DividerTmp } from "./DividerTmp";
import RotateLoading from "./RotateLoading";

@Component
export default struct ChatWidget {
  @Prop room: Room;
  @State egDivider: DividerTmp = new DividerTmp(1, 60, 10, '#ffe9f0f0');
  @Link datas: ChatMessage[];
  @State isLoading: boolean = true;
  @State msgText: string = '';
  private listScroller: Scroller = new Scroller();

  aboutToAppear() {
    this.getChatMessageList();
  }

  getChatMessageList() {
    this.isLoading = true;
    TCPService.getInstance()
      .getChatList(this.room.id)
      .then((datas) => {
        this.datas = datas;
      })
      .catch((err: Error) => {
        console.error(err.message);
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  sendMessage(text: string) {
    TCPService.getInstance()
      .sendMessage({
        room_id: this.room.id,
        text: text
      }).then((resp) => {
      this.msgText = '';
      this.listScroller.scrollEdge(Edge.Bottom);
    }).catch((err: Error) => {
      console.error(err.message);
    })
  }

  build() {
    if (this.isLoading) {
      RotateLoading();
    } else if (this.datas.length == 0) {
      Text('No chat message')
    } else {
      Column() {
        List({ scroller: this.listScroller }) {
          ForEach(this.datas, (item: ChatMessage) => {
            ListItem() {
              Row() {
                Text(item.name)
                  .fontSize(20)
                  .fontColor(Color.Blue)
                Text(item.text)
                  .fontSize(15)
                  .fontColor(Color.Black)
                  .margin({ left: 10 })
              }
              .width('100%')
              .height(40)
            }
            .backgroundColor('#ffa1a1f1')
          })
        }
        .width('100%')
        .height('70%')
        .scrollBar(BarState.Auto)
        .divider(this.egDivider)

        Row() {
          TextInput({ text: this.msgText, placeholder: 'input your word...' })
            .placeholderColor(Color.Grey)
            .placeholderFont({ size: 14, weight: 400 })
            .caretColor(Color.Blue)
            .width('70%')
            .height(40)
            .margin(5)
            .fontSize(14)
            .fontColor(Color.Black)
            .inputFilter('[a-z]', (e) => {
              console.log(JSON.stringify(e));
            })
            .onChange((value: string) => {
              this.msgText = value;
            })
          Button("send")
            .width('30%')
            .height(40)
            .onClick((event) => {
              this.sendMessage(this.msgText);
            })
        }
        .width('100%')
        .height('10%')
      }
    }
  }
}