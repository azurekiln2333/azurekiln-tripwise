import { STARTUP_PROGRESS_KEY } from './StartupProgress';

@Component
export struct StartupSplash {
  @StorageLink(STARTUP_PROGRESS_KEY) progress: number = 0;

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Image($r('app.media.icon'))
        .width(96)
        .height(96)
        .objectFit(ImageFit.Contain)

      Column() {
        Blank()
        Progress({ value: this.progress * 100, total: 100, type: ProgressType.Linear })
          .width('100%')
          .constraintSize({ maxWidth: 420 })
          .color('#2563EB')
          .style({ strokeWidth: 4, enableSmoothEffect: true, enableScanEffect: true })
      }
      .width('100%')
      .height('100%')
      .padding({ left: 32, right: 32, bottom: 48 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.start_window_background'))
    .transition(TransitionEffect.asymmetric(
      TransitionEffect.IDENTITY,
      TransitionEffect.OPACITY.animation({ duration: 280, curve: Curve.EaseOut }),
    ))
  }
}
