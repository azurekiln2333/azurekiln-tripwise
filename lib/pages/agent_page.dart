import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/agent_service.dart';
import '../widgets/app_scope.dart';
import 'trip_detail_page.dart';

class _AgentMessage {
  const _AgentMessage({
    required this.text,
    required this.fromUser,
    this.source,
    this.actions = const <AgentAction>[],
  });

  final String text;
  final bool fromUser;
  final String? source;
  final List<AgentAction> actions;
}

class AgentPage extends StatefulWidget {
  const AgentPage({super.key});

  @override
  State<AgentPage> createState() => _AgentPageState();
}

class _AgentPageState extends State<AgentPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_AgentMessage> _messages = <_AgentMessage>[
    const _AgentMessage(
      text:
          '你好,我是行程有谱智能体。告诉我目的地、天数或你的偏好,'
          '我来帮你安排;生成后可一键存入“我的行程”。',
      fromUser: false,
    ),
  ];
  bool _sending = false;
  bool _nativeAvailable = false;

  late final AgentBrain _brain = AgentBrain(AppScope.of(context));

  @override
  void initState() {
    super.initState();
    _checkAdapter();
  }

  Future<void> _checkAdapter() async {
    final bool available = await AgentService.instance
        .isNativeAdapterAvailable();
    if (mounted) setState(() => _nativeAvailable = available);
  }

  Future<void> _launchNativeAgent() async {
    final bool launched = await AgentService.instance.launchAgent(
      prompt: '请帮我规划一次旅行',
    );
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('当前平台暂未配置小艺原生 Agent 适配')));
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final String message = (preset ?? _inputController.text).trim();
    if (message.isEmpty || _sending) return;
    _inputController.clear();
    setState(() {
      _messages.add(_AgentMessage(text: message, fromUser: true));
      _sending = true;
    });
    _scrollToBottom();

    await Future<void>.delayed(const Duration(milliseconds: 320));
    final AgentReply reply = _brain.think(message);
    if (!mounted) return;
    setState(() {
      _messages.add(
        _AgentMessage(
          text: reply.text,
          fromUser: false,
          source: reply.source,
          actions: reply.actions,
        ),
      );
      _sending = false;
    });
    _scrollToBottom();
  }

  Future<void> _runAction(AgentAction action) async {
    final AppRepository repo = AppScope.of(context);
    switch (action.kind) {
      case AgentActionKind.createTrip:
        final Destination? dest = repo.destinationById(action.destinationId!);
        if (dest == null) return;
        final Trip trip = repo.createTripFromDestination(
          dest,
          days: action.days,
          compact: action.compact,
        );
        if (!mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: trip.id),
          ),
        );
        break;
      case AgentActionKind.addPacking:
        repo.fillPackingFromTemplate(action.tripId!, action.template);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已按“${action.template ?? '通用'}”生成行李清单,可在行程详情里查看'),
          ),
        );
        break;
      case AgentActionKind.openTrip:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: action.tripId!),
          ),
        );
        break;
      case AgentActionKind.generatePreparation:
        repo.addDefaultMilestones(action.tripId!);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已生成出发准备清单,可在行程详情的准备页签查看')),
        );
        break;
      case AgentActionKind.applyPace:
        repo.applyPaceMode(action.tripId!, comfortable: action.comfortable);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(action.comfortable ? '已调整为舒适节奏' : '已调整为紧凑节奏'),
          ),
        );
        break;
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            Icon(Icons.auto_awesome, size: 22, color: colors.primary),
            const SizedBox(width: 8),
            const Text('旅行智能体'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '拉起小艺',
            onPressed: _launchNativeAgent,
            icon: const Icon(Icons.open_in_new),
          ),
          IconButton(
            tooltip: '清空对话',
            onPressed: _messages.length <= 1
                ? null
                : () => setState(
                    () => _messages.removeRange(1, _messages.length),
                  ),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: colors.surfaceContainerLow,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 11),
            child: Row(
              children: [
                Icon(
                  _nativeAvailable ? Icons.check_circle : Icons.info_outline,
                  size: 17,
                  color: _nativeAvailable
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    _nativeAvailable
                        ? '已连接小艺原生智能体能力'
                        : '本地智能体模式 · 可一键拉起小艺原生 Agent',
                    style: text.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (BuildContext context, int index) {
                if (index == _messages.length) {
                  return const _TypingIndicator();
                }
                return _MessageBubble(
                  message: _messages[index],
                  onAction: _runAction,
                );
              },
            ),
          ),
          _PromptChips(onSelected: _send),
          Material(
            color: colors.surface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (String value) => _send(),
                      decoration: const InputDecoration(
                        hintText: '说说你的旅行想法',
                        prefixIcon: Icon(Icons.chat_bubble_outline),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: '发送消息',
                    onPressed: _sending ? null : () => _send(),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.onAction});

  final _AgentMessage message;
  final ValueChanged<AgentAction> onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Color bubbleColor = message.fromUser
        ? colors.primary
        : colors.surfaceContainerHighest;
    final Color foreground = message.fromUser
        ? colors.onPrimary
        : colors.onSurface;
    return Align(
      alignment: message.fromUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 340),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: text.bodyMedium?.copyWith(color: foreground),
            ),
            for (final AgentAction action in message.actions) ...[
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                onPressed: () => onAction(action),
                icon: const Icon(Icons.auto_awesome, size: 16),
                label: Text(action.label),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
            if (!message.fromUser && message.source != null) ...[
              const SizedBox(height: 7),
              Text(
                message.source!,
                style: text.labelSmall?.copyWith(
                  color: foreground.withValues(alpha: .62),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: SizedBox(
          width: 28,
          child: LinearProgressIndicator(
            minHeight: 3,
            borderRadius: BorderRadius.circular(2),
            color: colors.primary,
            backgroundColor: colors.surfaceContainerHigh,
          ),
        ),
      ),
    );
  }
}

class _PromptChips extends StatelessWidget {
  const _PromptChips({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    const List<String> prompts = <String>[
      '规划京都4天',
      '大理5天要带什么',
      '几月去冰岛好',
      '推荐适合秋天的地方',
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: prompts.length,
        separatorBuilder: (_, int index) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) => ActionChip(
          avatar: Icon(
            Icons.arrow_outward,
            size: 15,
            color: Theme.of(context).colorScheme.primary,
          ),
          label: Text(prompts[index]),
          onPressed: () => onSelected(prompts[index]),
        ),
      ),
    );
  }
}
