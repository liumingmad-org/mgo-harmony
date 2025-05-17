// Index.ets
import { worker, MessageEvents, ErrorEvent } from '@kit.ArkTS';
import Global from '../common/Global';
import HttpService from '../http/HttpService';
import MgoClient from '../tcp/MgoClient';
import TCPService from '../tcp/TCPService';


@Entry
@Component
struct Index {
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

  build() {
    Row() {
      Column() {
        Text(this.message)
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
          .onClick(() => {
            console.info(this.message);
            // this.tcpService.doSignIn();
            HttpService.getInstance().login({
              username: 'ming',
              password: '123456'

            }).then((resp) => {
              console.info('login code:' + resp.code + ', ' + resp.data?.token);
              if (resp.code != 200) {
                return false;
              }
              Global.saveToken(resp.data!.token);
              return true;

            }).then((success) => {
              if (success) {
                TCPService.getInstance().doSignIn();
              }
            });
          })
      }
      .width('100%')
      .height('100%')
    }
  }
}