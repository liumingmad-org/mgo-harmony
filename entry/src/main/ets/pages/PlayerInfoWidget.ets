
@Component
export default struct PlayerInfoWidget {
  @Prop blackName: string;
  @Prop whiteName: string;
  @Prop blackTime: string;
  @Prop whiteTime: string;

  aboutToAppear() {
  }

  build() {
    Row() {
      Column() {
        // black
        Image($r('sys.media.wifi_router_fill'))
          .width(20)
          .height(20)
        Text(this.blackName)
          .margin({ top: 5 })
        Text(this.blackTime)
          .margin({ top: 5 })
      }
      .width('50%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      Divider()
        .vertical(true)
        .strokeWidth(1)
        .color(Color.Gray)
        .opacity(0.5)
        .margin({top: 30, bottom: 30})

      Column() {
        // white
        Image($r('sys.media.wifi_router_fill'))
          .width(20)
          .height(20)
        Text(this.whiteName)
          .margin({ top: 5 })
        Text(this.whiteTime)
          .margin({ top: 5 })
      }
      .width('50%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
  }
}