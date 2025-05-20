import GameMatchTab from './GameMatchTab';
import { IndexController } from './Index';
import ProfileTab from './ProfileTab';
import RoomListTab from './RoomListTab';
import TitleBar from './TitleBar';

@Component
export default struct MainPage {
  @Prop controller: IndexController;
  @Prop pageStack: NavPathStack;
  @State fontColor: string = '#182431';
  @State selectedFontColor: string = '#007DFF';
  @State currentIndex: number = 0;
  @State selectedIndex: number = 0;
  private tabController: TabsController = new TabsController();
  private tabName: string[] = ['Room', 'Game', 'Profile'];

  @Builder
  tabBuilder(index: number) {
    Column() {
      Text(this.tabName[index])
        .fontColor(this.selectedIndex === index ? this.selectedFontColor : this.fontColor)
        .fontSize(14)
        .fontWeight(500)
        .lineHeight(14)
    }
    .width('100%')
  }

  build() {
    Flex({ direction: FlexDirection.Column }) {
      // title bar
      TitleBar({ controller: this.controller })

      // tabs
      Column() {
        Tabs({ barPosition: BarPosition.End, controller: this.tabController }) {
          TabContent() {
            RoomListTab({ controller: this.controller })
          }.tabBar(this.tabBuilder(0))

          TabContent() {
            GameMatchTab({ controller: this.controller })
          }.tabBar(this.tabBuilder(1))

          TabContent() {
            ProfileTab()
          }.tabBar(this.tabBuilder(2))

        }
        .vertical(false)
        .barHeight(56)
        .onChange((index: number) => {
          // currentIndex控制TabContent显示页签
          this.currentIndex = index;
          this.selectedIndex = index;
        })
        .onAnimationStart((index: number, targetIndex: number, event: TabsAnimationEvent) => {
          if (index === targetIndex) {
            return;
          }
          // selectedIndex控制自定义TabBar内Image和Text颜色切换
          this.selectedIndex = targetIndex;
        })
        .backgroundColor('#F1F3F5')
      }
      .width('100%')
      .height('90%')
    }
  }
}