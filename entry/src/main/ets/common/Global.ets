import dataPreferences from '@ohos.data.preferences';

export class MyInfo {
  id: number = -1;
  username: string = '';
  email: string = '';
  token: string = '';
  tcpToken: string = '';
}

export default class Global {
  static context: Context;
  static pref: dataPreferences.Preferences;
  static myInfo: MyInfo = new MyInfo();

  static async init(context: Context): Promise<boolean> {
    Global.context = context;
    Global.pref = await dataPreferences.getPreferences(Global.context, "user_settings");
    Global.loadMyInfo();
    return true;
  }

  static async loadMyInfo(): Promise<void> {
    Global.myInfo.id = await Global.pref.get("id", "") as number;
    Global.myInfo.username = await Global.pref.get("username", "") as string;
    Global.myInfo.email = await Global.pref.get("email", "") as string;
    Global.myInfo.token = await Global.pref.get("token", "") as string;
    Global.myInfo.tcpToken = await Global.pref.get("tcpToken", "") as string;
  }

  static async saveTCPToken(tcpToken: string): Promise<boolean> {
    await Global.pref.put("tcpToken", tcpToken);
    Global.myInfo.tcpToken = tcpToken;
    return true;
  }

  static async saveToken(token: string): Promise<boolean> {
    await Global.pref.put("token", token);
    Global.myInfo.token = token;
    return true;
  }

  static async saveMyInfo(info: MyInfo): Promise<boolean> {
    await Global.pref.put("id", info.id);
    await Global.pref.put("username", info.username);
    await Global.pref.put("email", info.email);
    return true;
  }

  static async cleanMyInfo(): Promise<boolean> {
    await Global.pref.clear();
    return true;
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
