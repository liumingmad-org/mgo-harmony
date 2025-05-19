import Global, { MyInfo } from "../common/Global";
import HttpService from "../http/HttpService";
import { promptAction } from "@kit.ArkUI";
import TCPService from "../tcp/TCPService";
import { FirstPage, IndexController } from "./Index";

@Builder
export function SignInBuilder(pageStack: NavPathStack) {
  SignInPage({ pageStack: pageStack });
}

@Component
export default struct SignInPage {
  @Prop controller: IndexController;
  @Prop pageStack: NavPathStack;
  @State nameText: string = '';
  @State passwordText: string = '';
  @State passwordState: boolean = false;
  private inputController: TextInputController = new TextInputController();

  build() {
    Navigation(this.pageStack) {
      Column({ space: 20 }) {
        Text('登录')
          .fontSize(24)
          .fontColor(Color.Black)

        TextInput({ text: this.nameText, placeholder: 'input your word...', controller: this.inputController })
          .placeholderColor(Color.Grey)
          .placeholderFont({ size: 14, weight: 400 })
          .caretColor(Color.Blue)
          .width('95%')
          .height(40)
          .margin(20)
          .fontSize(14)
          .fontColor(Color.Black)
          .inputFilter('[a-z]', (e) => {
            console.log(JSON.stringify(e));
          })
          .onChange((value: string) => {
            this.nameText = value;
          })
        TextInput({ text: this.passwordText, placeholder: 'input your password...' })
          .width('95%')
          .height(40)
          .margin(20)
          .type(InputType.Password)
          .maxLength(9)
          .showPasswordIcon(true)
          .showPassword(this.passwordState)
          .onSecurityStateChange(((isShowPassword: boolean) => {
            // 更新密码显示状态
            console.info('isShowPassword', isShowPassword);
            this.passwordState = isShowPassword;
          }))
          .onChange((value: string) => {
            this.passwordText = value;
          })

        Row({ space: 20 }) {
          Button('登录')
            .onClick(() => {
              this.login(this.nameText, this.passwordText);
            })
          Button('注册')
            .onClick(() => {
              this.pageStack.pushPathByName('SignUp', this.nameText, (popInfo) => {
                const result = popInfo.result; // 接收子页面返回的参数
                console.log('子页面返回结果:', result);
              }, true);
            })
        }
      }
      .padding(20)
      .width('100%')
      .height('100%')
    }
  }

  login(username: string, password: string) {
    HttpService.getInstance()
      .login({
        username: username,
        password: password
      })
      .then((resp) => {
        if (resp.code != 200) {
          throw new Error(`Login failed: code=${resp.code}`);
        }
        let token = resp.data!.token;
        Global.saveToken(token);
        return TCPService.getInstance().signIn({
          token: Global.myInfo.token,
          tcpToken: Global.myInfo.tcpToken
        });
      })
      .then((resp) => {
        if (resp === null) {
          throw new Error('TCP server signIn failed');
        }
        Global.saveTCPToken(resp.token);
        return HttpService.getInstance().myInfo();
      })
      .then((response) => {
        if (response.code != 200) {
          throw new Error('get myInfo failed');
        }

        Global.saveMyInfo(response.data!);
        promptAction.showToast({
          message: '登录成功',
          alignment: Alignment.Bottom,
        });
        console.log("global login: " + Global.isLogin() + ", " + Global.isTCPLogin());
        this.controller.switchPage(FirstPage.MAIN);
      })
      .catch((err: Error) => {
        promptAction.showToast({
          message: '登录失败',
          alignment: Alignment.Bottom,
        });
        console.error('登录流程失败:', err.message);
        return false; // 所有异常情况统一返回 false
      });
    return true;
  }
}

