import worker from '@ohos.worker';
import net from '@ohos.net.socket';
import { BusinessError } from '@kit.BasicServicesKit';
import util from '@ohos.util';
import * as protocol from './ProtocolParser'
import RingBuffer from './RingBuffer'
import TCPResponse from './TCPResponse';
import ServerPushHandler from './ServerPushHandler';
import { List } from "@kit.ArkTS";

export interface TCPClientListener {
  onConnectStateChanged: (state: MgoClientState) => void;
}

export enum MgoClientState {
  DISCONNECTED,
  CONNECTING,
  CONNECTED,
  CLOSED,
}

export default class MgoClient {
  private _host: string;
  private _port: number;
  private _socket: net.TCPSocket;

  private _state: number = MgoClientState.DISCONNECTED;

  private _reconnectTimerId: number = -1;
  private _reconnectCount: number = 0;

  private _lastSendTime: number = 0;
  private _heartbeatTimerId: number = -1;

  _parser: protocol.ProtocolParser = new protocol.ProtocolParser();
  private _buffer = new RingBuffer();

  private _serverPushHandler: ServerPushHandler = new ServerPushHandler();
  getServerPushHandler(): ServerPushHandler {
    return this._serverPushHandler;
  }

  _requestId: number = 0;
  _callbacks = new Map<number, (json: string) => void>();

  private _Listeners: List<TCPClientListener> = new List<TCPClientListener>();
  addListener(listener: TCPClientListener): void {
    this._Listeners.add(listener);
  }

  removeListener(listener: TCPClientListener) {
    if (listener == null) {
      return;
    }
    this._Listeners.remove(listener);
  }

  changeConnectState(newState: MgoClientState) {
    this._state = newState;
    for (let listener of this._Listeners) {
      listener.onConnectStateChanged(newState);
    }
  }

  getConnectState(): MgoClientState {
    return this._state;
  }

  constructor(host: string, port: number) {
    this._host = host;
    this._port = port;

    this._socket = net.constructTCPSocketInstance();
    this._socket.on('message', (data) => {
      console.info("mgotest on message " + data.remoteInfo.size);
      this._onData(new Uint8Array(data.message));
    });

    this._socket.on('connect', () => {
      console.info('mgotest Connection connect');
      this.changeConnectState(MgoClientState.CONNECTED);
    });

    this._socket.on('close', () => {
      console.info('mgotest Connection closed');
      clearInterval(this._heartbeatTimerId);
      clearTimeout(this._reconnectTimerId);
      this.changeConnectState(MgoClientState.CLOSED);
      this._scheduleReconnect();
    });

    this._socket.on('error', (err) => {
      console.error('mgotest Connection error:', err);
      clearInterval(this._heartbeatTimerId);
      this.changeConnectState(MgoClientState.DISCONNECTED);
      this._scheduleReconnect();
    });
  }

  async connect(): Promise<void> {
    console.info("mgotest connect()=>" + this._host + ":" + this._port + ", " + this._state);

    if (this._state != MgoClientState.DISCONNECTED) {
      return;
    }

    this.changeConnectState(MgoClientState.CONNECTING);
    await this._socket.connect({ address: { address: this._host, port: this._port }, timeout: 5000 })
      .then(() => {
        this.changeConnectState(MgoClientState.CONNECTED);
        console.log(`mgotest 连接成功: ${this._host}:${this._port}`);

      }).catch((err: BusinessError) => {
        console.log('mgotest 连接失败 ' + err.code + ", " + err.name + ", " + err.message);
        this.changeConnectState(MgoClientState.DISCONNECTED);
        this._scheduleReconnect();
      });

    this._heartbeatTimerId = setInterval(() => {
      this.sendHeartbeat();
    }, 5000);
  }

  close(): void {
    this._socket.close();
  }

  _scheduleReconnect(): void {
    if (this._reconnectCount > 3) {
      console.log('重连次数过多，停止重连');
      return;
    }

    if (this._reconnectTimerId < 0) {
      console.log('准备重连...');
      this._reconnectTimerId = setTimeout(() => {
        this.connect();
        this._reconnectCount++;
      }, 3000);
    }
  }

  _onData(data: Uint8Array): void {
    this._buffer.push(data);

    while (this._buffer.size() >= protocol.HEADER_SIZE) {
      let len = this._parser.existOneProtocol(this._buffer);
      if (len <= 0) {
        break;
      }

      let header = this._parser.parseHeader(this._buffer, len);
      if (header != null) {
        let requestId = header.serialNumber;

        if (header.command == protocol.COMMAND_HEART) {
          let uint8 = this._buffer.peekBulk(protocol.HEADER_SIZE, header.dataLength);
          let decoder = new util.TextDecoder(); // 默认就是 utf-8
          let str = decoder.decodeToString(uint8);
          console.log(`mgotest server: ${str}`);
          if (this._callbacks.has(requestId)) {
            this._callbacks.delete(requestId);
          }

        } else if (header.command == protocol.COMMAND_AUTH) {

        } else if (header.command == protocol.COMMAND_QUERY) {

        } else if (header.command == protocol.COMMAND_BUSSNESS) {
          let uint8 = this._buffer.peekBulk(protocol.HEADER_SIZE, header.dataLength);
          let jsonStr = new util.TextDecoder().decodeToString(uint8);
          console.log(`mgotest ${requestId} ${jsonStr}`);
          if (this._callbacks.has(requestId)) {
            this._callbacks.get(requestId)?.(jsonStr);
            this._callbacks.delete(requestId);
          }

        } else if (header.command == protocol.COMMAND_SERVER_PUSH) {
          let uint8 = this._buffer.peekBulk(protocol.HEADER_SIZE, header.dataLength);
          let jsonStr = new util.TextDecoder().decodeToString(uint8);
          console.log(`mgotest server push: ${jsonStr}`);
          this._serverPushHandler.run(jsonStr);
        }

        // 删除处理过的数据
        this._buffer.pop(protocol.HEADER_SIZE + header.dataLength);
      }
    }
    this._parser.clearInvalidData(this._buffer);
  }


  sendHeartbeat(): void {
    // 如果最近30秒内，发消息了，就发心跳包
    if (Date.now() - this._lastSendTime < 20000) {
      return;
    }
    this.writeToServer(protocol.COMMAND_HEART, 'ping');
  }

  send(json: string, onResponse: (json:string) => void): void {
    this.writeToServer(protocol.COMMAND_BUSSNESS, json, onResponse);
  }

  writeToServer(command: number, json: string,  onResponse?: (json:string) => void): void {
    this._lastSendTime = Date.now();

    this._requestId++;
    if (onResponse) {
      this._callbacks.set(this._requestId, onResponse);
    }

    console.log(`mgotest writeToServer() ${this._requestId},  ${json}`);

    const buffer = new ArrayBuffer(protocol.HEADER_SIZE + json.length);
    const view = new DataView(buffer);
    view.setUint8(0, 'M'.charCodeAt(0));
    view.setUint8(1, 'O'.charCodeAt(0));
    view.setUint8(2, 'G'.charCodeAt(0));
    view.setUint8(3, 'O'.charCodeAt(0));
    view.setUint8(4, 0x01);
    view.setUint8(5, 0x01);
    view.setInt8(6, command);
    view.setUint16(7, this._requestId, false);
    view.setUint32(9, json.length, false);
    for (let i=0; i<json.length; i++) {
      view.setUint8(protocol.HEADER_SIZE+i, json.charCodeAt(i));
    }
    this._socket.send({data: buffer});
  }
}