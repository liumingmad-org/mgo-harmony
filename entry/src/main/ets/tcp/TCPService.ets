import Global from '../common/Global'
import Completer from './Completer';
import MgoClient from './MgoClient';
import ServerPushHandler from './ServerPushHandler';
import TCPRequest, { SignInRequest } from './TCPRequest';
import TCPResponse, { SignInResponse } from './TCPResponse';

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

    }).then((success)=> {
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
}