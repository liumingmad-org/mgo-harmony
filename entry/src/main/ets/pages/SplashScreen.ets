
import Global from '../common/Global';
import { FirstPage, IndexController } from './Index';


@Component
export default struct SplashScreen {
  @Prop pageStack: NavPathStack;
  @Prop controller: IndexController;

  @State count: number = 3;
  private timerId: number = 0;

  aboutToAppear() {
    console.log('[SplashScreen] aboutToAppear - 组件即将创建');
    this.timerId = setInterval(() => {
      if (this.count > 0) {
        this.count--;
        return;
      }
      this.goPage();
    }, 1000);
  }

  goPage() {
    if (Global.isLogin()) {
      this.controller.switchPage(FirstPage.MAIN);
    } else {
      this.controller.switchPage(FirstPage.SIGNIN);
    }
  }

  aboutToDisappear() {
    console.log('[SplashScreen] aboutToDisappear - 组件即将销毁');
    clearInterval(this.timerId);
  }

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image($r('app.media.welcome'))
      Text(`跳过${this.count}秒`)
        .margin(20)
        .fontColor(Color.White)
        .onClick(() => {
          this.goPage();
        })
    }
    .width('100%')
    .height('100%')
  }
}