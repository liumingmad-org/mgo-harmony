import MainPage from './MainPage';
import SignInPage from './SignInPage';
import SplashPage from './SplashPage';

export class IndexController {
  switchPage: (value: FirstPage) => void = () => {};
  goToPage: (page: string, param?: Object) => void = () => {};
}

export enum FirstPage {
  SPLASH,
  MAIN,
  SIGNIN
}

@Entry
@Component
struct Index {
  @State pageStack: NavPathStack = new NavPathStack();
  @State page: FirstPage = FirstPage.SPLASH;
  private controller: IndexController = new IndexController();

  //=======================
  // 自定义组件生命周期
  //=======================
  aboutToAppear() {
    console.log('[Index] aboutToAppear - 组件即将创建');
    this.controller.switchPage = (page) => {
      this.page = page;
    }
    this.controller.goToPage = (page, param) => {
      this.pageStack.pushPathByName(page, param ?? null);
    }
  }

  aboutToDisappear() {
    console.log('[Index] aboutToDisappear - 组件即将销毁');
  }

  //=======================
  // 页面级生命周期（@Entry特有）
  //=======================
  onPageShow() {
    console.log('[Index] onPageShow - 页面已显示');
  }

  onPageHide() {
    console.log('[Index] onPageHide - 页面已隐藏');
  }

  onBackPress() {
    console.log('[Index] onBackPress - 返回键被点击');
    return false; // 返回true可拦截返回操作
  }

  //=======================
  // NavDestination生命周期（需包裹NavDestination）
  //=======================
  @Builder
  NavDestinationPage() {
    NavDestination() {
      if (this.page == FirstPage.SPLASH) {
        SplashPage({ pageStack: this.pageStack, controller: this.controller });

      } else if (this.page == FirstPage.MAIN) {
        MainPage({ pageStack: this.pageStack, controller: this.controller});

      } else if (this.page == FirstPage.SIGNIN) {
        SignInPage({ pageStack: this.pageStack, controller: this.controller});
      }
    }
    .hideTitleBar(true)
    .onWillAppear(() => {
      console.log('[NavDestination] onWillAppear - 即将进入视图');
    })
    .onShown(() => {
      console.log('[NavDestination] onShown - 已完全显示');
    })
    .onHidden(() => {
      console.log('[NavDestination] onHidden - 已隐藏');
    })
  }

  build() {
    Navigation(this.pageStack) {
      this.NavDestinationPage()
    }
    .width('100%')
    .height('100%')
    .hideTitleBar(true)
    .onAppear(() => {
      console.log('[Index] onAppear - Navigation容器挂载完成');
    })
    .onDisAppear(() => {
      console.log('[Index] onDisappear - Navigation容器卸载完成');
    })
  }
}

