// Worker.ets
import { worker, MessageEvents, ErrorEvent } from '@kit.ArkTS';


// 创建worker线程中与宿主线程通信的对象
const workerPort = worker.workerPort;


// worker线程接收宿主线程信息
workerPort.onmessage = (e: MessageEvents): void => {
  // data：宿主线程发送的信息
  let data: number = e.data;
  console.info("worker thread data=" + data);
  // 往收到的buffer里写入数据
  const view = new Int8Array(data).fill(3);
  // worker线程向宿主线程发送信息
  workerPort.postMessage(view);
}


// worker线程发生error的回调
workerPort.onerror = (err: ErrorEvent) => {
  console.error("worker.ets onerror" + err.message);
}