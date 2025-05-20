import Global from "../common/Global";

interface MatchItem {

}

@Component
export default struct GameMatchTab {

  @Builder
  Item() {
    Text('item1')
      .fontSize(36)
      .fontColor('#182431')
      .fontWeight(500)
      .opacity(0.4)
      .margin({ top: 30, bottom: 56.5 })
  }


  build() {
    Column() {
      this.Item();
    }.width('100%')
  }
}