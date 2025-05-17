import http from '@ohos.net.http';
import { LoginRequest } from './HttpRequest';
import { HttpResponse, LoginResponse } from './HttpResponse';
import { JSON } from '@kit.ArkTS';
import Global from '../common/Global';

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

  /*
    @POST("/register")
  Future<ApiResponse<RegisterResponse>> register(@Body() RegisterRequest request);

  @POST("/login")
  Future<ApiResponse<LoginResponse>> login(@Body() LoginRequest request);

  @GET("/api/users/logout")
  Future<ApiResponse> logout();

  @GET("/api/users/me")
  Future<ApiResponse<MyInfo>> myinfo();

  @GET("/api/users/usernames")
  Future<ApiResponse> test();
  *
  let url = 'https://api.example.com/submit';
let params = JSON.stringify({ key: 'value' });
httpRequest(url, http.RequestMethod.POST, params).then((data) => {
  console.log('POST 请求结果:', data);
});
   */

  private getUrl(): string {
    return 'http://' + Global.getHost() + ':8080';
  }

  async login(request: LoginRequest): Promise<HttpResponse<LoginResponse>> {
    let json = JSON.stringify(request);
    let url = this.getUrl() + '/login';
    let resp = await this.httpRequest(url, http.RequestMethod.POST, json);
    let response = JSON.parse(resp) as HttpResponse<LoginResponse>;
    return response;
	}

  httpRequest(url: string, method: http.RequestMethod, params?: string): Promise<string> {
    const httpRequest = http.createHttp();
    return httpRequest.request(
      url,
      {
        method: method,
        readTimeout: 10000, // 读取超时时间，可选
        header: {
          'Content-Type': 'application/json' // 数据提交方式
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