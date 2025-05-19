import HttpService from "../http/HttpService";
import { promptAction } from "@kit.ArkUI";

@Builder
export function SignUpBuilder(pageStack: NavPathStack) {
  SignUpPage({ pageStack: pageStack });
}

@Component
export default struct SignUpPage {
  @Prop pageStack: NavPathStack;
  @State nameText: string = '';
  @State emailText: string = '';
  @State passwordText: string = '';
  @State passwordState: boolean = false;
  controller: TextInputController = new TextInputController();

  aboutToAppear(): void {
  }

  build() {
    NavDestination() {
      Column({ space: 20 }) {
        Text('注册')
          .fontSize(24)
          .fontColor(Color.Black)

        TextInput({ text: this.nameText, placeholder: 'input your word...', controller: this.controller })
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
        TextInput({ text: this.emailText, placeholder: 'input your word...', controller: this.controller })
          .type(InputType.Email)
          .placeholderColor(Color.Grey)
          .placeholderFont({ size: 14, weight: 400 })
          .caretColor(Color.Blue)
          .width('95%')
          .height(40)
          .margin(20)
          .fontSize(14)
          .fontColor(Color.Black)
          .onChange((value: string) => {
            this.emailText = value;
          })

        Row({ space: 20 }) {
          Button('注册')
            .onClick(() => {
              this.register(this.nameText, this.passwordText, this.emailText);
            })
        }
      }
      .padding(20)
      .width('100%')
      .height('100%')
    }
    .onReady((context: NavDestinationContext) => {
      this.pageStack = context.pathStack;
      const username = this.pageStack.getParamByName('SignUp') as object;
      this.nameText = JSON.stringify(username);
    })
  }

  register(username: string, password: string, email: string) {
    HttpService.getInstance().register(
      {
        username: username,
        password: password,
        email: email
      }
    ).then((response) => {
      if (response.code != 200) {
        throw new Error('register failed: ' + response.message);
      }
      promptAction.showToast({
        message: '注册成功',
        alignment: Alignment.Bottom,
      });
      this.pageStack.pop();
    }
    ).catch((err: Error) => {
      promptAction.showToast({
        message: '注册失败',
        alignment: Alignment.Bottom,
      });
      console.error('注册失败:', err.message);
      return false; // 所有异常情况统一返回 false
    });
  }
}