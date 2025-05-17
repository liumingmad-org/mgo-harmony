import http from '@ohos.net.http';
import { LoginRequest, RegisterRequest } from './HttpRequest';
import { HttpResponse, LoginResponse, RegisterResponse } from './HttpResponse';
import { JSON } from '@kit.ArkTS';
import Global, { MyInfo } from '../common/Global';

export default class HttpService {
  private static _instance: HttpService;
  private constructor() {
  }

  public static getInstance(): HttpService {
    if (!HttpService._instance) {
      HttpService._instance = new HttpService();
    }
    return HttpService._instance;
  }

  private getUrl(): string {
    return 'http://' + Global.getHost() + ':8080';
  }

  async logout(): Promise<HttpResponse<RegisterResponse>> {
    let url = this.getUrl() + '/api/users/logout';
    let resp = await this.httpRequest(url, http.RequestMethod.GET);
    let response = JSON.parse(resp) as HttpResponse<RegisterResponse>;
    return response;
  }

  async myInfo(): Promise<HttpResponse<MyInfo>> {
    let url = this.getUrl() + '/api/users/me';
    let resp = await this.httpRequest(url, http.RequestMethod.GET);
    let response = JSON.parse(resp) as HttpResponse<MyInfo>;
    return response;
  }

  async register(request: RegisterRequest): Promise<HttpResponse<RegisterResponse>> {
    let json = JSON.stringify(request);
    let url = this.getUrl() + '/register';
    let resp = await this.httpRequest(url, http.RequestMethod.POST, json);
    let response = JSON.parse(resp) as HttpResponse<RegisterResponse>;
    return response;
  }

  async login(request: LoginRequest): Promise<HttpResponse<LoginResponse>> {
    let json = JSON.stringify(request);
    let url = this.getUrl() + '/login';
    let resp = await this.httpRequest(url, http.RequestMethod.POST, json);
    let response = JSON.parse(resp) as HttpResponse<LoginResponse>;
    return response;
	}

  httpRequest(url: string, method: http.RequestMethod, params?: string): Promise<string> {
    // options.headers["Authorization"] = "Bearer $token";
    const httpRequest = http.createHttp();
    return httpRequest.request(
      url,
      {
        method: method,
        readTimeout: 10000, // 读取超时时间，可选
        header: {
          'Content-Type': 'application/json', // 数据提交方式
          'Authorization': 'Bearer ' + Global.myInfo.token
        },
        connectTimeout: 10000, // 连接超时时间
        extraData: params
      }
    ).then((response: http.HttpResponse) => {
      console.log('请求状态码:', response.responseCode);
      if (response.responseCode === 200) {
        console.log('请求成功 ' + response.result);
        return response.result as string;
      } else {
        console.error('请求失败，状态码:', response.responseCode);
        return '';
      }
    }).catch((error: string) => {
      console.error('请求异常:', JSON.stringify(error));
      return '';
    }).finally(() => {
      httpRequest.destroy();
    });
  }
}