# 行程流程、我的页面与数据便携

## Goal

让用户能够稳定完成“创建行程 -> 查看详情 -> 返回上一层”的核心流程，并把日期、同行人、个人中心和数据分享做成适合中文 HarmonyOS 使用习惯的完整功能。

## Confirmed facts

- `lib/pages/trip_edit_page.dart:142-146` 在创建后先 `pop` 再 `pushReplacement`，会破坏原有页面栈，导致返回行为异常。
- `lib/main.dart` 未设置 `locale`、`localizationsDelegates` 或 `supportedLocales`，而 `showDatePicker` 使用系统默认本地化，因此日期选择器可能显示英文。
- `lib/models/models.dart:228-318` 已有 `Trip.members` 的 JSON 序列化；`lib/data/app_repository.dart:430-439` 已有成员去重保存，但编辑页目前只有逗号文本框，没有便捷的新增/删除入口。
- `lib/data/app_repository.dart:512-523` 已有完整行程与收藏 JSON 持久化，可作为数据备份导出/导入的单一数据格式来源。
- `lib/pages/profile_page.dart:40-50` 未登录时直接渲染 `LoginView`；已有登录后设置区，但缺少独立设置页、关于和反馈入口。
- `lib/services/auth_service.dart:124-155` 当前只有账号密码登录；`ohos/entry/src/main/ets/entryability/EntryAbility.ets:20-59` 已建立 Flutter `MethodChannel` 原生桥接，但尚未接入 Account Kit。
- 本地 HarmonyOS SDK 提供 `@kit.AccountKit` 的 `HuaweiIDProvider` 与 `AuthenticationController`；该能力返回授权码，已确认由同级 `azurekiln-tripwise-server` 增加服务端兑换接口。

## Requirements

1. 创建行程后进入详情页时保留稳定的导航栈，详情页显示系统返回按钮；返回应回到进入创建流程的页面，不得直接退出应用。
2. 全局日期/系统控件使用简体中文本地化，行程编辑和详情内日期选择器的月份、星期和按钮均不得默认显示英文。
3. 同行人支持逐个新增、删除、去重和持久化；编辑已有行程时能看到已添加成员，保存后详情页即时显示。
4. 行程详情提供可直接复制分享的纯文本摘要，至少包含名称、目的地、日期、同行人和按天行程；不改变本地 JSON 备份格式。
5. 未登录的“我的”页先显示个人中心入口、登录提示和设置入口，不直接铺满登录/注册表单；点击登录入口后再展示登录页，并且登录页以“华为账号一键登录”为第一操作，普通账号登录/注册为后备路径。
6. 华为登录按钮在 HarmonyOS 上调用原生 Account Kit；在不支持/未配置/取消/网络不可用时给出明确反馈并保留普通账号登录，不伪造登录成功。
7. “我的”页提供设置入口；设置页提供关于信息、反馈入口、文本/JSON 数据导出和数据导入。导入前校验 JSON，确认后替换本地行程与收藏并刷新界面；失败不得破坏当前数据。
8. 保持现有底部导航、真实仓储数据和无预置行程行为，不引入示例账号或示例行程。

## Acceptance Criteria

- [ ] 从首页或行程页创建行程后，详情页可通过返回按钮回到来源页，再次返回不会退出应用。
- [ ] 打开任一日期选择器，界面为中文；编辑页日期仍能正确选择并保持日期约束。
- [ ] 新建/编辑行程可以添加多个同行人、移除成员并保存；重新打开编辑页数据仍在。
- [ ] 详情页导出得到可读中文文本，复制后可粘贴到分享工具，内容覆盖行程核心信息。
- [ ] 未登录进入“我的”先看到个人中心壳层；点击登录后才看到登录表单，华为一键登录位于普通账号表单之前。
- [ ] HarmonyOS 原生桥接失败时不崩溃、不假登录，用户可继续普通登录；有原生实现的真机路径可收到 Account Kit 返回结果。
- [ ] 设置页可打开关于、反馈、导出和导入；合法备份可恢复，非法或取消导入保留原数据。
- [ ] 现有 `flutter test`、`flutter analyze` 通过，并补充导航、成员和导入导出回归测试。

## Open decision

## Key decision

- 本次同时修改 Flutter 客户端、HarmonyOS 原生桥接和同级 `azurekiln-tripwise-server`。客户端只把 Account Kit 授权码传给后端；后端负责向 Huawei Account Kit 换取并校验用户身份，再签发本项目已有的 access/refresh token。原生不可用或后端失败时只提示失败并保留普通账号登录，不伪造成功。
