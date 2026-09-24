# 执行计划

1. 主 agent 冻结数据接口：`Expense.receiptPhotoPath`、`ExpenseAllocation.settled`、费用更新/逐人结清仓库操作，以及按币种分组的预算汇总结果。
2. 并行实现互不重叠的工作流：数据 agent 修改 `models.dart`、`app_repository.dart`、`trip_finance_service.dart`；预算页 agent 修改 `trip_budget_tab.dart`；详情页 agent 新建 `expense_detail_page.dart`。预算页和详情页只调用冻结后的仓库接口。
3. 主 agent 将详情页接入费用行，整合各工作流，并检查费用凭证是否进入仓库全局图片引用集合；复核现有 `LocalMediaService` 单图选择和 `BackupArchiveService` ZIP 往返，无需重复实现已有通用能力。
4. 运行 Dart 格式化、`flutter analyze`、Trellis 任务校验和 `git diff --check`；按当前工作指示不运行测试。

## 验收重点

- 旧费用导入后金额、付款人、分摊金额和币种不变。
- 候选成员在取消选择后仍可重新选择。
- 修改费用基础字段和每人结清状态后，页面重开保持一致。
- 每笔费用只保存一张凭证；替换或移除后，仍被其他数据引用的文件保留，无引用的文件清理。
- 移除仍被门票或其他费用引用的图片时不删磁盘文件；最后一个引用移除后才清理。
- ZIP 导入恢复照片引用，非法 JSON 不覆盖已存在行程。
