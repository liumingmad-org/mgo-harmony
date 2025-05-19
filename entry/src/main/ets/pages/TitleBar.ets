import Global from "../common/Global";
import HttpService from "../http/HttpService";
import { promptAction } from "@kit.ArkUI";
import { FirstPage, IndexController } from "./Index";

@Component
export default struct TitleBar {
  @Prop controller: IndexController;

  build() {
    Row() {
      Text(Global.myInfo.username)
        .fontColor(Color.Black)
        .fontSize(20)
        .margin({ left: 10, right: 10 })
        .backgroundColor(Color.Brown)
        .onClick((event) => {
          console.log('click');
        })
      Text('登出')
        .fontColor(Color.Black)
        .fontSize(20)
        .margin({ left: 10, right: 10 })
        .backgroundColor(Color.Brown)
        .onClick((event) => {
          this.logout();
        })
    }
    .width('100%')
    .height('10%')
    .backgroundColor(Color.Gray)
  }

  logout() {
    HttpService.getInstance().logout()
      .then((response) => {
        if (response.code == 200) {
          Global.cleanMyInfo();
          promptAction.showToast({
            message: response.code + ', ' + response.message,
            alignment: Alignment.Bottom,
          });
          // 页面切换到登录
          this.controller.switchPage(FirstPage.SIGNIN);
        }
      })
      .catch((err: Error) => {
        promptAction.showToast({
          message: '登出失败',
          alignment: Alignment.Bottom,
        });
        console.error('登出流程失败:', err.message);
        return false; // 所有异常情况统一返回 false
      });
  }
}