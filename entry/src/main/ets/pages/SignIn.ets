
@Builder
export function SignInBuilder(pageStack: NavPathStack) {
  SignIn({pageStack: pageStack});
}

@Component
export default struct SignIn {
  @Prop pageStack: NavPathStack;

  build() {
    Column({ space: 20 }) {
      Text('欢迎来到登录页')
        .fontSize(24)
        .fontColor(Color.Black)

      Button('返回（测试按钮）')
        .onClick(() => {
          // 不应该再能回到 Splash 了
          this.pageStack.pop(); // 无效或直接退出
        })
    }
    .padding(20)
    .width('100%')
    .height('100%')
  }
}