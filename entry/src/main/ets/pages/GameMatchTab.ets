import Global from "../common/Global";

@Component
export default struct GameMatchTab {
  build() {
    Column() {
      Text('Tab2')
        .fontSize(36)
        .fontColor('#182431')
        .fontWeight(500)
        .opacity(0.4)
        .margin({ top: 30, bottom: 56.5 })
      Divider()
        .strokeWidth(0.5)
        .color('#182431')
        .opacity(0.05)
    }.width('100%')
  }
}