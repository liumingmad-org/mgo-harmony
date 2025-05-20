
@Builder
export function RoomBuilder(pageStack: NavPathStack) {
  RoomPage({ pageStack: pageStack });
}

@Component
export default struct RoomPage {
  @Prop pageStack: NavPathStack;


  build() {
    NavDestination() {
      Text('Room Page')
    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      this.pageStack = context.pathStack;
      // const username = this.pageStack.getParamByName('SignUp') as object;
      // this.nameText = JSON.stringify(username);
    })
  }
}