// Index.ets
import { worker, MessageEvents, ErrorEvent } from '@kit.ArkTS';
import Global from '../common/Global';
import HttpService from '../http/HttpService';
import MgoClient from '../tcp/MgoClient';
import TCPService from '../tcp/TCPService';
import promptAction from '@ohos.promptAction';


@Entry
@Component
struct Index {
  pageStack: NavPathStack = new NavPathStack();
  @State message: string = 'Hello World';
  @State tcpService: TCPService = TCPService.getInstance();

  // test() {
  //   // 宿主线程中创建Worker对象
  //   const workerInstance = new worker.ThreadWorker("entry/ets/workers/Worker.ets");
  //   // 宿主线程向worker线程传递信息
  //   const buffer = new ArrayBuffer(8);
  //   workerInstance.postMessage(buffer, [buffer]);
  //   // 宿主线程接收worker线程信息
  //   workerInstance.onmessage = (e: MessageEvents): void => {
  //     // data：worker线程发送的信息
  //     let data: number = e.data;
  //     console.info("main thread data is  " + data);
  //     // 销毁Worker对象
  //     workerInstance.terminate();
  //   }
  //   // 在调用terminate后，执行onexit
  //   workerInstance.onexit = (code) => {
  //     console.info("main thread terminate");
  //   }
  //
  //
  //   workerInstance.onerror = (err: ErrorEvent) => {
  //     console.error("main error message " + err.message);
  //   }
  // }

  login() {
    HttpService.getInstance().login({
      username: 'gouzi',
      password: '123456'

    }).then((resp) => {
      if (resp.code != 200) {
        return false;
      }
      let token = resp.data!.token;
      Global.saveToken(token).then((success) => {
        this.myInfo();
        // this.logout();
        // TCPService.getInstance().doSignIn();
      });
      return true;
    });
  }

  register() {
    HttpService.getInstance().register(
      {
        username: 'gouzi',
        password: '123456',
        email: 'mingxxd@gmail.com'
      }
    ).then((response)=> {
      promptAction.showToast({
        message: response.code + ', ' + response.message,
        alignment: Alignment.Bottom,
      });
    });
  }

  logout() {
    HttpService.getInstance().logout()
      .then((response) => {
        promptAction.showToast({
          message: response.code + ', ' + response.message,
          alignment: Alignment.Bottom,
        });

        if (response.code == 200) {
          Global.cleanMyInfo();
        }
      });
  }

  myInfo() {
    HttpService.getInstance().myInfo()
      .then((response) => {
        promptAction.showToast({
          message: response.code + ', ' + response.message,
          alignment: Alignment.Bottom,
        });

        if (response.code == 200) {
          Global.saveMyInfo(response.data!);
        }
      });
  }

  build() {
    Navigation(this.pageStack) {
      Row() {
        Column() {
          Text(this.message)
            .fontSize(50)
            .fontWeight(FontWeight.Bold)
            .onClick(() => {
              promptAction.showToast({
                message: this.message,
                alignment: Alignment.Bottom,
              });
              this.pageStack.pushPathByName("SplashScreen", null, false);
            })
        }
        .width('100%')
        .height('100%')
      }
    }
  }
}