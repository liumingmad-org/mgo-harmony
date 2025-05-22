import Global from '../common/Global'
import { JWTParser } from '../common/JWTParser';
import Completer from './Completer';
import MgoClient, { MgoClientState, TCPClientListener } from './MgoClient';
import ServerPushHandler from './ServerPushHandler';
import TCPRequest, {
  RoomRequest,
  ChatMessageRequest,
  GameMatchRequest,
  MoveRequest,
  SignInRequest
} from './TCPRequest';
import TCPResponse, { ChatMessage, GameMatchResponse, Room, SignInResponse } from './TCPResponse';

export default class TCPService {
  private static _instance: TCPService;
  private _client: MgoClient = new MgoClient(Global.getHost(), 9001);

  private constructor() {
    this._client.addListener({
      onConnectStateChanged: (state: MgoClientState) => {
        if (state == MgoClientState.CONNECTED) {
          this.doAuth();
        }
      }
    });
  }

  public static getInstance(): TCPService {
    if (!TCPService._instance) {
      TCPService._instance = new TCPService();
    }
    return TCPService._instance;
  }

  addTCPClientListener(listener: TCPClientListener) {
    this._client.addListener(listener);
  }

  removeTCPClientListener(listener?: TCPClientListener) {
    if (listener) {
      this._client.removeListener(listener);
    }
  }

  getServerPushHandler(): ServerPushHandler {
    return this._client.getServerPushHandler();
  }

  isConnected(): boolean {
    return this._client.getConnectState() == MgoClientState.CONNECTED;
  }

  getConnectState(): MgoClientState {
		return this._client.getConnectState();
	}

  init(): void {
    this._client.connect();
  }

  uninit(): void {
    this._client.close();
  }

  public doAuth(): void {
    if (!Global.isLogin()) {
      return;
    }

    let httpToken = Global.myInfo.token;
    let tcpToken = Global.myInfo.tcpToken;

    if (tcpToken.length == 0) {
      this.signIn({
        token: httpToken,
        tcpToken: ''
      }).then((response) => {
        Global.saveTCPToken(response.token);
      });
      return;
    }

    if (this.shouldRefreshToken()) {
      this.refreshToken(tcpToken)
        .then((resp) => {
          Global.saveTCPToken(resp.token);
        })
        .catch((err: Error) => {
          console.error(err.message);
        });
      return;
    }

    // handshake
    this.handshake(tcpToken)
      .then((resp) => {
        console.log("handshake success");
      })
      .catch((err: Error) => {
        console.error(err.message);
      });
  }

  shouldRefreshToken(): boolean {
    let tokenObj = JWTParser.parse(Global.myInfo.tcpToken);
    if (tokenObj === null) {
      return false;
    }

    // 如果过期时间小于 10天，则 refresh_token
    let exp = (tokenObj.payload.exp ?? 0) * 1000;
    let now = Date.now();
    if (exp - now < 10 * 24 * 3600 * 1000) {
      return true;
    }
    return false;
  }

  async sendRequest<R, P>(action: string, request: R): Promise<P> {
    let completer = new Completer<P>();

    let req: TCPRequest<R> = {
      action: action,
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<P> = JSON.parse(json);
        if (resp.code == 200) {
          completer.resolve(resp.data!);
        } else {
          completer.reject(resp.message);
        }
      } catch (error) {
        if (error instanceof SyntaxError) {
          console.error("JSON格式错误:", error.message);
        } else {
          console.error("未知错误:", error);
        }
        completer.reject(error.message);
      }
    });
    return await completer.promise;
  }

  async signIn(request: SignInRequest): Promise<SignInResponse> {
    return await this.sendRequest<SignInRequest, SignInResponse>('sign_in', request);
  }

  async refreshToken(tcpToken: string): Promise<SignInResponse> {
    return await this.sendRequest<SignInRequest, SignInResponse>('refresh_token', { tcpToken: tcpToken });
  }

  async handshake(tcpToken: string): Promise<SignInResponse> {
    return await this.sendRequest<SignInRequest, SignInResponse>('handshake', { tcpToken: tcpToken });
  }

  async enterRoom(roomId: string): Promise<Room> {
    return await this.sendRequest<RoomRequest, Room>('enter_room', { room_id: roomId });
  }

  async exitRoom(roomId: string): Promise<string> {
    return await this.sendRequest<RoomRequest, string>('exit_room', { room_id: roomId });
  }

  async getRoomList(): Promise<Room[]> {
    return await this.sendRequest<RoomRequest, Room[]>('get_room_list', {});
  }

  async getRoomInfo(roomId: string): Promise<Room> {
    return await this.sendRequest<RoomRequest, Room>('get_room_info', { room_id: roomId });
  }

  async sendGameMatch(request: GameMatchRequest): Promise<GameMatchResponse> {
    return await this.sendRequest<GameMatchRequest, GameMatchResponse>('match_player', request);
  }

  async postMove(request: MoveRequest): Promise<string> {
    return await this.sendRequest<MoveRequest, string>('move', request);
  }

  async postGaveUp(roomId: string): Promise<string> {
    return await this.sendRequest<RoomRequest, string>('gave_up', { room_id: roomId });
  }

  async sendMessage(request: ChatMessageRequest): Promise<string> {
    return await this.sendRequest<ChatMessageRequest, string>('chat', request);
  }

  async getChatList(roomId: string): Promise<ChatMessage[]> {
    return await this.sendRequest<RoomRequest, ChatMessage[]>('get_chat_list', { room_id: roomId });
  }
}