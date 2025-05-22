import { MgoClientState, TCPClientListener } from '../tcp/MgoClient';
import TCPService from '../tcp/TCPService';
import GameMatchTab from './GameMatchTab';
import { IndexController } from './Index';
import ProfileTab from './ProfileTab';
import RoomListTab from './RoomListTab';
import TitleBar from './TitleBar';

@Component
export default struct MainPage {
  @Prop controller: IndexController;
  @Prop pageStack: NavPathStack;

  @State tcpConnectStateColor: string = '#ff0000';

  @State fontColor: string = '#182431';
  @State selectedFontColor: string = '#007DFF';
  @State currentIndex: number = 0;
  @State selectedIndex: number = 0;

  private tabController: TabsController = new TabsController();
  private tabName: string[] = ['Room', 'Game', 'Profile'];
  private tcpListener?: TCPClientListener;

  updateTcpConnectStateColor(state: MgoClientState) {
    if (state == MgoClientState.CONNECTED) {
      this.tcpConnectStateColor = '#66aa11';
    } else if (state == MgoClientState.CONNECTING) {
      this.tcpConnectStateColor = '#aaaa11';
    } else {
      this.tcpConnectStateColor = '#939393';
    }
  }

  aboutToAppear() {
    this.updateTcpConnectStateColor(TCPService.getInstance().getConnectState());
    this.tcpListener = {
      onConnectStateChanged: (state) => {
        this.updateTcpConnectStateColor(state);
        console.log('mgotest tcp state:' + state);
      }
    };
    TCPService.getInstance().addTCPClientListener(this.tcpListener);
  }

  aboutToDisappear() {
    TCPService.getInstance().removeTCPClientListener(this.tcpListener);
  }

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
      TitleBar({
        controller: this.controller,
        tcpConnectStateColor: this.tcpConnectStateColor
      })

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