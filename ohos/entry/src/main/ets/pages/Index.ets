
import common from '@ohos.app.ability.common';
import { FlutterPage } from '@ohos/flutter_ohos'
import { ButtonType, FunctionComponent, FunctionController } from '@kit.AgentFrameworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AGENT_DEFAULT_QUERY, AGENT_ENTRY_QUERY_KEY, AGENT_ENTRY_VISIBLE_KEY, AGENT_ID } from '../agent/AgentConfig';
import { StartupSplash } from '../startup/StartupSplash';

const HILOG_DOMAIN = 0x0001;
const TAG = 'TripwiseAgent';

let storage = LocalStorage.getShared()
const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS'

@Entry(storage)
@Component
struct Index {
  private context = getContext(this) as common.UIAbilityContext
  @LocalStorageLink('viewId') viewId: string = "";
  @StorageLink(AGENT_ENTRY_VISIBLE_KEY) agentEntryVisible: boolean = false;
  @StorageLink(AGENT_ENTRY_QUERY_KEY) agentEntryQuery: string = '';
  private agentController: FunctionController = new FunctionController();

  private onAgentDialogOpened = (): void => {
    hilog.info(HILOG_DOMAIN, TAG, 'agent dialog opened');
  }

  private onAgentDialogClosed = (): void => {
    hilog.info(HILOG_DOMAIN, TAG, 'agent dialog closed');
  }

  aboutToAppear(): void {
    this.agentController.on('agentDialogOpened', this.onAgentDialogOpened);
    this.agentController.on('agentDialogClosed', this.onAgentDialogClosed);
  }

  aboutToDisappear(): void {
    this.agentController.off('agentDialogOpened', this.onAgentDialogOpened);
    this.agentController.off('agentDialogClosed', this.onAgentDialogClosed);
  }

  @Builder
  startupSplash() {
    StartupSplash()
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        FlutterPage({ viewId: this.viewId, splashScreenView: this.startupSplash })
      }
      .width('100%')
      .height('100%')

      // 小艺智能体入口悬浮在 Flutter 页面上方；options 仅在实例化时生效，
      // 每次通过 if 重新挂载以应用最新的 queryText。
      if (AGENT_ID.length > 0 && this.agentEntryVisible) {
        Column() {
          FunctionComponent({
            agentId: AGENT_ID,
            controller: this.agentController,
            onError: (err: BusinessError) => {
              hilog.error(HILOG_DOMAIN, TAG,
                'agent entry error: %{public}d %{public}s', err.code, err.message);
            },
            options: {
              queryText: this.agentEntryQuery.length > 0 ? this.agentEntryQuery : AGENT_DEFAULT_QUERY,
              buttonType: ButtonType.CIRCLE,
            },
          })
        }
        .margin({ right: 20, bottom: 120 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.start_window_background'))
  }

  onBackPress(): boolean {
    this.context.eventHub.emit(EVENT_BACK_PRESS)
    return true
  }
}
