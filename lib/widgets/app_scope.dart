import 'package:flutter/widgets.dart';

import '../data/app_repository.dart';

export '../data/app_repository.dart' show AppRepository;

/// 全局仓库注入:InheritedNotifier 包装,仓库变更时依赖它的页面自动重建。
class AppScope extends InheritedNotifier<AppRepository> {
  const AppScope({
    required AppRepository repository,
    required super.child,
    super.key,
  }) : super(notifier: repository);

  static AppRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

/// 便于在无 context 的服务对象中测试数据变更通知。
@visibleForTesting
typedef RepositoryFactory = AppRepository Function();
