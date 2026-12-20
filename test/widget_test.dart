import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/main.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/services/auth_service.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/petal_places_map_panel.dart';
import 'package:tripwise/widgets/petal_map_view.dart';

void main() {
  setUp(() {
    // 测试环境没有原生实现,给通道挂 mock,避免调用挂起。
    final TestWidgetsFlutterBinding binding =
        TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.localesTestValue = <Locale>[
      const Locale('zh', 'CN'),
    ];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (MethodCall call) async => null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/agent'),
          (MethodCall call) async => false,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/map/service'),
          (MethodCall call) async => <String, Object>{'places': <Object>[]},
        );
    AuthService.instance.reset();
    // 测试环境跳过云端探测,直接使用本机账号路径。
    AuthService.forceLocalBackend = true;
  });

  tearDown(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearLocalesTestValue();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('tripwise/agent'), null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/map/service'),
          null,
        );
  });

  testWidgets('home has no fake identity and no seeded trip', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripwiseApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.textContaining('林然'), findsNothing);
    expect(find.textContaining('京都春日漫游'), findsNothing);
    expect(find.text('旅行智能体'), findsNothing);
    expect(find.text('智能生成行程'), findsNothing);
  });

  testWidgets('navigation switches between sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripwiseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('发现'));
    await tester.pumpAndSettle();

    expect(find.byType(PetalPlacesMapPanel), findsOneWidget);
    expect(find.byType(PetalMapView), findsOneWidget);
  });

  testWidgets('agent plans a trip and offers to create it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripwiseApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('行程').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AI 生成行程'));
    await tester.pumpAndSettle();
    // R5: the generation screen is titled 智能生成行程, not 旅行智能体.
    expect(find.text('智能生成行程'), findsWidgets);
    expect(find.text('旅行智能体'), findsNothing);
    // R6: no top status strip and no Xiaoyi launch action on this page.
    expect(find.byIcon(Icons.open_in_new), findsNothing);
    expect(find.text('正在检查模型服务'), findsNothing);

    await tester.enterText(find.byType(TextField), '规划大理3天');
    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(find.textContaining('第1天'), findsOneWidget);
    expect(find.textContaining('生成大理3日行程'), findsOneWidget);
    await tester.tap(find.textContaining('生成大理3日行程'));
    await tester.pumpAndSettle();
    expect(find.text('大理3日游'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('大理3日游'), findsOneWidget);
  });

  testWidgets('trip edit page opens with destination autocomplete', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripwiseApp());
    await tester.pumpAndSettle();

    // “新建行程”位于首页下方,需先滚动到可见区域(懒加载列表)。
    // IndexedStack 里四个 Tab 各有一个 Scrollable,这里明确拖动首页那个。
    await tester.dragUntilVisible(
      find.text('新建行程'),
      find.byType(CustomScrollView).first,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('新建行程').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('出发日期'), findsOneWidget);
    expect(find.text('返回日期'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), '京都');
    await tester.pump();
    expect(find.text('京都'), findsWidgets);
  });

  testWidgets(
    'daily route editor keeps stops compact and exposes transport fields',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Trip trip = repo.createTrip(
        title: '交通路线测试',
        destination: '上海',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 1),
      );
      repo.addActivity(trip.id, 0, '学校', null, type: ActivityType.location);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: AppScope(
            repository: repo,
            child: DailyRouteEditPage(tripId: trip.id, dayIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('添加地点'), findsOneWidget);

      await tester.tap(find.text('添加交通'));
      await tester.pumpAndSettle();
      expect(find.text('行程区间'), findsOneWidget);
      expect(find.text('起点'), findsOneWidget);
      expect(find.text('终点'), findsOneWidget);
      expect(find.text('车次 / 线路 / 车牌（可选）'), findsOneWidget);
      expect(find.text('出发时间'), findsOneWidget);
      expect(find.text('到达时间'), findsOneWidget);
      await tester.tap(find.byTooltip('选择已添加的地点').first);
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<String>), findsWidgets);
    },
  );

  testWidgets('profile requires login then shows personal page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TripwiseApp());
    await tester.pumpAndSettle();

    // 未登录:先显示个人中心入口,不直接铺开登录注册表单。
    await tester.tap(find.text('我的'));
    await tester.pumpAndSettle();
    expect(find.text('登录后管理你的旅程'), findsOneWidget);
    expect(find.text('账号'), findsNothing);
    expect(find.text('退出登录'), findsNothing);

    await tester.tap(find.text('登录后管理你的旅程'));
    await tester.pumpAndSettle();
    expect(find.text('账号'), findsOneWidget);

    // 注册并自动登录。
    await tester.tap(find.text('注册'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '13800138000');
    await tester.enterText(find.byType(TextField).at(1), '小游');
    await tester.enterText(find.byType(TextField).at(2), '123456');
    await tester.enterText(find.byType(TextField).at(3), '123456');
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('authSubmit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('authSubmit')));
    await tester.pumpAndSettle();

    expect(find.text('小游'), findsWidgets);
    expect(find.text('138****00'), findsOneWidget);

    // “退出登录”在个人页 ListView 底部,懒加载需滚动到可见再点。
    await tester.dragUntilVisible(
      find.text('退出登录'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(find.text('退出登录'), findsOneWidget);
    await tester.tap(find.text('退出登录'));
    await tester.pumpAndSettle();

    // 确认弹窗里也有“退出”按钮,点确认。
    await tester.tap(find.widgetWithText(FilledButton, '退出登录'));
    await tester.pumpAndSettle();
    expect(find.text('登录后管理你的旅程'), findsOneWidget);
    expect(find.text('账号'), findsNothing);
    expect(find.text('小游'), findsNothing);
  });
}
