import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/services/agent_service.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (MethodCall call) async => null,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
  });

  test('agent explains local trip risk and offers executable preparation action', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final trip = repo.createTrip(
      title: 'Agent测试',
      destination: '杭州',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 2),
    );
    repo.addActivity(trip.id, 0, '西湖', '10:00');
    repo.addActivity(trip.id, 0, '灵隐寺', '10:30');

    final AgentReply reply = AgentBrain(repo).think('检查我的行程冲突');
    expect(reply.text, contains('时间冲突'));
    expect(
      reply.actions.any(
        (AgentAction action) => action.kind == AgentActionKind.openTrip,
      ),
      isTrue,
    );

    final AgentReply preparation = AgentBrain(repo).think('帮我做出发准备');
    expect(
      preparation.actions.any(
        (AgentAction action) =>
            action.kind == AgentActionKind.generatePreparation,
      ),
      isTrue,
    );
  });

  test('agent offers a comfortable pace action from local trip data', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final trip = repo.createTrip(
      title: '节奏Agent',
      destination: '苏州',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 2),
    );
    for (int index = 0; index < 6; index++) {
      repo.addActivity(trip.id, 0, '活动$index', null);
    }
    final AgentReply reply = AgentBrain(repo).think('给我的行程舒适一点');
    expect(
      reply.actions.any(
        (AgentAction action) =>
            action.kind == AgentActionKind.applyPace && action.comfortable,
      ),
      isTrue,
    );
  });
}
