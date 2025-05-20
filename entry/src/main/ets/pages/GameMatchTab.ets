import Global from "../common/Global";

interface MatchItem {

}

@Component
export default struct GameMatchTab {

  @Builder
  Item() {
    Row() {
      Row() {
        Image($r('sys.media.wifi_router_fill'))
          .width(50)
          .height(50)
      }
      .width('25%')
      .justifyContent(FlexAlign.Start)

      Column() {
        Text('1分钟场')
          .fontSize(24)
          .fontColor('#182431')
          .textAlign(TextAlign.Start)
        Text('20秒3次')
          .fontSize(14)
          .fontColor('#182431')
          .textAlign(TextAlign.Start)
      }
      .width('50%')
      .justifyContent(FlexAlign.Center)

      Row() {
        Image($r('sys.media.wifi_router_fill'))
          .width(30)
          .height(30)
        Text('100人')
          .fontSize(14)
          .fontColor('#182431')
          .textAlign(TextAlign.Start)
        Image($r('sys.media.ohos_ic_public_arrow_right'))
          .width(30)
          .height(30)
      }
      .width('25%')
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .height(70)
    .alignItems(VerticalAlign.Center)
  }

  build() {
    Column() {
      this.Item()
      Divider().strokeWidth(1).color(Color.Gray).opacity(0.5)
      this.Item()
      Divider().strokeWidth(1).color(Color.Gray).opacity(0.5)
      this.Item()
      Divider().strokeWidth(1).color(Color.Gray).opacity(0.5)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Start)
  }
}