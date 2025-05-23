import dataPreferences from '@ohos.data.preferences';
import { BoardController } from '../pages/RoomPage';
import { JWTParser } from './JWTParser';

export class MyInfo {
  id: number = -1;
  username: string = '';
  email: string = '';
  level: number = 0;
  token: string = '';
  tcpToken: string = '';
}

export default class Global {
  static context: Context;
  static pref: dataPreferences.Preferences;
  static myInfo: MyInfo = new MyInfo();

  static init(context: Context) {
    Global.context = context;
    Global.pref = dataPreferences.getPreferencesSync(Global.context, {name: "user_settings"});
    Global.loadMyInfo();
    console.log('global ' + Global.myInfo.username);
    return true;
  }

  static loadMyInfo() {
    Global.myInfo.id = Global.pref.getSync("id", "") as number;
    Global.myInfo.username = Global.pref.getSync("username", "") as string;
    Global.myInfo.email = Global.pref.getSync("email", "") as string;

    // 如果 token 过期，则直接删掉
    let httpToken = Global.pref.getSync("token", "") as string;
    Global.myInfo.token = Global.isTokenExp(httpToken) ? '' : httpToken;

    let tcpToken = Global.pref.getSync("tcpToken", "") as string;
    Global.myInfo.tcpToken = Global.isTokenExp(tcpToken) ? '' : tcpToken;
  }

  static isTokenExp(token: string): boolean {
    let res = JWTParser.parse(token);
    if (res === null) {
      return true;
    }

    let exp = (res.payload.exp ?? 0) * 1000;
    let now = Date.now();
    return exp < now;
  }

  static saveTCPToken(tcpToken: string) {
    Global.pref.putSync("tcpToken", tcpToken);
    Global.pref.flushSync();
    Global.myInfo.tcpToken = tcpToken;
  }

  static saveToken(token: string) {
    Global.pref.putSync("token", token);
    Global.pref.flushSync();
    Global.myInfo.token = token;
  }

  static saveMyInfo(info: MyInfo) {
    Global.pref.putSync("id", info.id);
    Global.pref.putSync("username", info.username);
    Global.pref.putSync("email", info.email);
    Global.pref.flushSync();
    Global.loadMyInfo();
  }

  static cleanMyInfo() {
    Global.pref.clearSync();
  }

  static isLogin(): boolean {
    return Global.myInfo.token.length > 0;
  }

  static isTCPLogin(): boolean {
    return Global.myInfo.tcpToken.length > 0;
  }

  public static getHost(): string {
    return "192.168.1.27";
  }

}
