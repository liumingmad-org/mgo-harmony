
@Builder
export function SplashScreenBuilder() {
  SplashScreen();
}

@Entry
@Component
struct SplashScreen {
  build() {
    NavDestination() {
      Row() {
        Column() {
          Stack({ alignContent: Alignment.TopEnd }) {
            Image($r('app.media.welcome'))
            Text('跳过3秒')
              .margin(20)
              .fontColor(Color.White)
              .backgroundColor(Color.Transparent)
          }.width('100%').height('100%')
        }
        .width('100%')
        .height('100%')
      }
    }
  }
}