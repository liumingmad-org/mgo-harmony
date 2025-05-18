@Builder
export function SignUpBuilder(pageStack: NavPathStack) {
  SignUp({ pageStack: pageStack });
}

@Component
export default struct SignUp {
  @Prop pageStack: NavPathStack;
  @State nameText: string = '';
  @State emailText: string = '';
  @State passwordText: string = '';
  @State passwordState: boolean = false;
  controller: TextInputController = new TextInputController();

  aboutToAppear(): void {
    // const arr = this.pageStack.getParamByName('name') as object;
    // console.log('SignUp ' + arr);
    // for (let one of arr) {
    //   console.log('SignUp ' + one);
    // }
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
              console.log(this.nameText + ", " + this.passwordText + ", " + this.emailText);
              this.pageStack.pop(this.nameText, true);
            })
        }
      }
      .padding(20)
      .width('100%')
      .height('100%')
    }
    .onReady((context: NavDestinationContext) => {
      this.pageStack = context.pathStack;
      const arr = this.pageStack.getParamByName('SignUp') as object;
      console.log('SignUp ' + arr);
    })
  }
}