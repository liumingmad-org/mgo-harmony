import { DEFAULT } from "@ohos/hypium";
import Global from "../common/Global";
import TCPService from "../tcp/TCPService";
import { ImmersiveMode, LevelMode, promptAction } from "@kit.ArkUI";
import ServerPushHandler, { PushMessageListener } from "../tcp/ServerPushHandler";
import { IndexController } from "./Index";
import { StartGameData } from "../tcp/TCPResponse";


@Component
export default struct GameMatchTab {
  @Prop controller: IndexController;
  private customDialogId: number = 0;
  private timerId: number = 0;
  @State waittingSeconds: number = -1;
  private uiContext: UIContext = this.getUIContext();
  private mServerPushListener: PushMessageListener = {
    onStartGame: (data: StartGameData) => {
      console.log('mgotest onStartGame');
      this.closeDialog();
      this.controller.goToPage('RoomPage', data.room!.id ?? '');
    }
  };

  aboutToAppear() {
    TCPService.getInstance().getServerPushHandler().addMessageListener(this.mServerPushListener);
  }

  aboutToDisappear() {
    TCPService.getInstance().getServerPushHandler().removeMessageListener(this.mServerPushListener);
  }

  @Builder
  Item(index: number) {
    Row() {
      Row() {
        Image($r('sys.media.wifi_router_fill'))
          .width(50)
          .height(50)
      }
      .width('25%')
      .justifyContent(FlexAlign.Start)

      Column() {
        Text('1分钟场')
          .fontSize(24)
          .fontColor('#182431')
          .textAlign(TextAlign.Start)
        Text('20秒3次')
          .fontSize(14)
          .fontColor('#182431')
          .textAlign(TextAlign.Start)
      }
      .width('50%')
      .justifyContent(FlexAlign.Center)

      Row() {
        Image($r('sys.media.wifi_router_fill'))
          .width(30)
          .height(30)
        Text('100人')
          .fontSize(14)
          .fontColor('#182431')
          .textAlign(TextAlign.Start)
        Image($r('sys.media.ohos_ic_public_arrow_right'))
          .width(30)
          .height(30)
      }
      .width('25%')
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .height(70)
    .alignItems(VerticalAlign.Center)
    .onClick((event) => {
      // go to game page
      this.matchPlayer(index);
    })
  }

  build() {
    Column() {
      this.Item(0)
      Divider().strokeWidth(1).color(Color.Gray).opacity(0.5)

      this.Item(1)
      Divider().strokeWidth(1).color(Color.Gray).opacity(0.5)

      this.Item(2)
      Divider().strokeWidth(1).color(Color.Gray).opacity(0.5)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Start)
  }

  matchPlayer(index: number): void {
    TCPService.getInstance().sendGameMatch({
      level: Global.myInfo.level,
      preTime: 10 * 60,
      readSecondCount: 3,
      moveTime: 60,
    }).then((response) => {
      this.waittingSeconds = response.waiting_seconds ?? 0;
      if (this.waittingSeconds > 0) {
        this.showDialog();
      }
    }).catch((err: Error) => {
      promptAction.showToast({
        message: '匹配失败',
        alignment: Alignment.Bottom,
      });
      console.error('匹配失败:', err.message);
      return false; // 所有异常情况统一返回 false
    });
  }

  @Builder
  customDialogBuilder() {
    Column() {
      Text(`please waitting ${this.waittingSeconds}s`).fontSize(20).height(100)
      Row() {
        Button("Cancel").onClick(() => {
          this.closeDialog();
        })
      }
    }.padding(20)
  }

  showDialog() {
    const node: FrameNode | null = this.getUIContext().getFrameNodeById("test_text") || null;
    this.uiContext.getPromptAction().openCustomDialog({
      builder: () => {
        this.customDialogBuilder();
      },
      levelMode: LevelMode.EMBEDDED, // 启用页面级弹出框
      levelUniqueId: node?.getUniqueId(), // 设置页面级弹出框所在页面的任意节点ID
      immersiveMode: ImmersiveMode.EXTEND, // 设置页面级弹出框蒙层的显示模式

    }).then((dialogId: number) => {
      this.customDialogId = dialogId;
      this.timerId = setInterval(() => {
        console.log('game match waitting: ' + this.waittingSeconds);
        if (this.waittingSeconds <= 0) {
          this.closeDialog();
        }
        this.waittingSeconds--;
      }, 1000);
    })
  }

  closeDialog() {
    clearInterval(this.timerId);
    this.uiContext.getPromptAction().closeCustomDialog(this.customDialogId);
  }
}