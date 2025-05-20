import { Animator } from "@kit.ArkUI"

@Component
export default struct RotateLoading {
  @State rotateAngle: number = 0;

  build() {
    Column() {
      Column() {
        Progress({value:100, total:100, type:ProgressType.Ring})
          .width(200)
          .height(50)
          .rotate({ x: 0, y: 0, z: 1, angle: this.rotateAngle })
          .onAppear(() => {
            animateTo({
              duration: 2000,
              curve: Curve.Linear,
              delay: 500,
              iterations: -1, // 设置-1表示动画无限循环
              playMode: PlayMode.Normal,
            }, () => {
              this.rotateAngle = 360;
            })
          })
      }
    }.width('100%').height('100%')
  }
}