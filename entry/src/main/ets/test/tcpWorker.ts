import worker from '@ohos.worker';
import net from '@ohos.net.socket';

const parentPort = worker.workerPort;

parentPort.onmessage = (message) => {
  // 处理来自主线程的消息
};

const client = net.constructTCPSocketInstance();
console.info('client=' + client);

client.connect({address: { address: 'localhost', port: 10001}, timeout: 5000}, () => {
  console.info('Connected to server');
});

client.on('message', (data) => {
  // 处理接收到的数据
  parentPort.postMessage(data.toString());
});

client.on('close', () => {
  console.info('Connection closed');
});

client.on('error', (err) => {
  console.error('Connection error:', err);
});