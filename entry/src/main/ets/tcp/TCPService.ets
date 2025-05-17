import Global from '../common/Global'
import Completer from './Completer';
import MgoClient from './MgoClient';
import ServerPushHandler from './ServerPushHandler';
import TCPRequest, {
  ChatMessageRequest,
  EnterRoomRequest,
  ExitRoomRequest,
  GameMatchRequest,
  GaveUpRequest,
  GetChatMessagesRequest,
  GetRoomInfoResquest,
  MoveRequest,
  SignInRequest
} from './TCPRequest';
import TCPResponse, { ChatMessage, GameMatchResponse, Room, SignInResponse } from './TCPResponse';

export default class TCPService {
  private static _instance: TCPService;
  private _client: MgoClient = new MgoClient(Global.getHost(), 9001);

  private constructor() {
    this._client.setOnConnectedListener(() => {
      this.doSignIn();
    });
  }

  public static getInstance(): TCPService {
    if (!TCPService._instance) {
      TCPService._instance = new TCPService();
    }
    return TCPService._instance;
  }

  getServerPushHandler(): ServerPushHandler {
    return this._client.getServerPushHandler();
  }

  isConnected(): boolean {
    return this._client.isConnected();
  }

  init(): void {
    this._client.connect();
  }

  uninit(): void {
    this._client.close();
  }

  public doSignIn(): void {
    if (!Global.isLogin()) {
      return;
    }

    this.signIn({
      token: Global.myInfo.token,
      tcpToken: Global.myInfo.tcpToken

    }).then((response) => {
      return Global.saveTCPToken(response.token);

    }).then((success) => {
      console.info("mgotest get token and tcptoken success");
    });
  }

  // 登录, 使用http服务的token，交换tcp服务的token
  async signIn(request: SignInRequest): Promise<SignInResponse> {
    let completer = new Completer<SignInResponse>();

    let req: TCPRequest<SignInRequest> = {
      action: 'sign_in',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<SignInResponse> = JSON.parse(json);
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

  // enter room
  async enterRoom(request: EnterRoomRequest): Promise<Room> {
    let completer = new Completer<Room>();

    let req: TCPRequest<EnterRoomRequest> = {
      action: 'enter_room',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<Room> = JSON.parse(json);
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

  async exitRoom(request: ExitRoomRequest): Promise<string> {
    let completer = new Completer<string>();

    let req: TCPRequest<ExitRoomRequest> = {
      action: 'exit_room',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<string> = JSON.parse(json);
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

  async getRoomList(request: string): Promise<Room[]> {
    let completer = new Completer<Room[]>();

    let req: TCPRequest<string> = {
      action: 'get_room_list',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<Room[]> = JSON.parse(json);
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

  async getRoomInfo(request: GetRoomInfoResquest): Promise<Room> {
    let completer = new Completer<Room>();

    let req: TCPRequest<GetRoomInfoResquest> = {
      action: 'get_room_info',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<Room> = JSON.parse(json);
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

  async sendGameMatch(request: GameMatchRequest): Promise<GameMatchResponse> {
    let completer = new Completer<GameMatchResponse>();

    let req: TCPRequest<GameMatchRequest> = {
      action: 'match_player',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<GameMatchResponse> = JSON.parse(json);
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

  async postMove(request: MoveRequest): Promise<string> {
    let completer = new Completer<string>();

    let req: TCPRequest<MoveRequest> = {
      action: 'move',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<string> = JSON.parse(json);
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

  // 认输
  async postGaveUp(request: GaveUpRequest): Promise<string> {
    let completer = new Completer<string>();

    let req: TCPRequest<GaveUpRequest> = {
      action: 'gave_up',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<string> = JSON.parse(json);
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

  async sendMessage(request: ChatMessageRequest): Promise<string> {
    let completer = new Completer<string>();

    let req: TCPRequest<ChatMessageRequest> = {
      action: 'chat',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<string> = JSON.parse(json);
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

  // 获取聊天列表
  async getChatList(request: GetChatMessagesRequest): Promise<ChatMessage[]> {
    let completer = new Completer<ChatMessage[]>();

    let req: TCPRequest<GetChatMessagesRequest> = {
      action: 'get_chat_list',
      data: request
    };
    let json = JSON.stringify(req);

    this._client.send(json, (json) => {
      try {
        let resp: TCPResponse<ChatMessage[]> = JSON.parse(json);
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
}