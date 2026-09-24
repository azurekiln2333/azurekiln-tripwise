# 设计

## 数据模型

- 在 `Expense` 增加可选 `transactionAt`、`transactionNumber`、`merchantOrderNumber` 和单张凭证 `receiptPhotoPath`。
- 在 `ExpenseAllocation` 增加 `settled`；旧 JSON 缺少状态时，付款人自己的份额视为已结清，其他份额保持未结清。
- `TripFinanceService` 继续以分为单位计算分摊；只有付款人、总额或参与成员变化导致份额金额变化时，受影响的结清状态才重置。仅编辑交易资料时保留原状态。

## 数据流

费用详情页 -> `AppRepository.updateExpense` / `setExpenseAllocationSettled` -> `Expense.toJson` -> 本地存储。`Expense.receiptPhotoPath` 保存一张凭证图片的安全相对路径；`ExpenseAllocation.settled` 保存逐成员确认状态。

图片经 `LocalMediaService.pickImages(maxCount: 1)` 复制到应用沙箱 `images` 目录，JSON 只保存安全的相对路径。每笔费用只关联一张凭证图片，详情页可替换或移除；替换后的旧图在仓库成功保存后按全局引用清理。现有 `BackupArchiveService` 会从 JSON 递归收集安全的 `images/...` 路径，因此费用凭证随 JSON 字段自动进入 ZIP 导出和恢复。仓库成功保存 JSON 后，收集所有行程地点门票照片、费用凭证及行程媒体路径，并请求存储桥清理未引用图片。费用详情页取消时也触发清理，避免刚导入的草稿附件残留。

## 界面

- 预算摘要卡展示总花费、剩余/超支、本人付款及其他人付款，并提供预算编辑按钮。
- AA 汇总按币种列出各成员尚未结清的分摊额。
- 费用列表行可进入详情页；详情页编辑基础费用、交易资料和一张可替换的凭证图片，并逐项切换 AA 份额结清状态。
- 候选同行人列表固定来源于 `Trip.members` 加“我”；当前费用只另存一个 selected 集合。取消勾选不修改同行人名单，也不从候选列表移除。

## 兼容与错误处理

- 所有新 JSON 字段均可选；缺失凭证默认为空，缺失结清状态按付款人规则初始化。
- 更改会影响某人应付金额的费用字段时，按新份额重新计算；不沿用金额不同的旧结清状态。
- 删除图片前必须检查其在全部行程中的引用。存储桥只接受 `images/<basename>`，不允许路径穿越。
- 导入 ZIP 时验证路径、图片条目与 JSON 后再恢复；非法 JSON 不替换当前仓库数据。
- 币种汇总保持分组，不在展示层将不同币种相加。

## 并行开发边界

- 数据与规则 agent 独占 `models.dart`、`app_repository.dart`、`trip_finance_service.dart`，实现上述字段、持久化接口、结清重置规则和全局图片引用。
- 预算概览 agent 独占 `trip_budget_tab.dart`，使用已约定的仓库接口实现预算汇总、预算编辑入口、费用列表入口和成员勾选修复。
- 费用详情 agent 新建并独占 `expense_detail_page.dart`，使用已约定的仓库接口及 `LocalMediaService` 实现基础资料、交易字段、单张凭证和 AA 结清状态编辑。
- 主 agent 负责冻结接口后派发、预算页接入详情页、跨层检查，以及确认 ZIP 导出/导入和图片清理共享既有服务契约。
- 并行实现期间不得让两个 agent 同时修改同一路径；API 调整先由主 agent 通知各实现方，再由主 agent 整合。
