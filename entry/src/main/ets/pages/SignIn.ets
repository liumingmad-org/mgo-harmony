@Builder
export function SignInBuilder(pageStack: NavPathStack) {
  SignIn({ pageStack: pageStack });
}

@Component
export default struct SignIn {
  @Prop pageStack: NavPathStack;
  @State nameText: string = '';
  @State passwordText: string = '';
  @State passwordState: boolean = false;
  controller: TextInputController = new TextInputController();

  build() {
    Navigation(this.pageStack) {
      Column({ space: 20 }) {
        Text('登录')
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

        Row({ space: 20 }) {
          Button('登录')
            .onClick(() => {
              console.log(this.nameText + ", " + this.passwordText);
            })
          Button('注册')
            .onClick(() => {
              // this.pageStack.pushDestination({name: 'SignUp'});
              // this.pageStack.pushDestinationByName('SignUp', this.nameText, true);
              // this.pageStack.pushPathByName('SignUp', 'nani', true);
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
}