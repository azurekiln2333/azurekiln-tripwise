import 'package:flutter/material.dart';

import 'package:tripwise/l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/agent_service.dart';
import '../widgets/app_scope.dart';
import 'trip_detail_page.dart';

String _packingTemplateLabel(AppLocalizations l10n, String? template) =>
    switch (template) {
      '海岛' => l10n.agentPackingTemplateIsland,
      '城市漫步' => l10n.agentPackingTemplateCityWalk,
      '徒步' => l10n.agentPackingTemplateHiking,
      '冬季' => l10n.agentPackingTemplateWinter,
      _ => l10n.agentPackingTemplateGeneral,
    };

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
  final List<_AgentMessage> _messages = <_AgentMessage>[];
  bool _welcomeAdded = false;
  String? _welcomeLocaleName;
  bool _sending = false;
  bool _nativeAvailable = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!_welcomeAdded) {
      _messages.add(_AgentMessage(text: l10n.agentWelcome, fromUser: false));
      _welcomeAdded = true;
    } else if (_messages.length == 1 && _welcomeLocaleName != l10n.localeName) {
      _messages[0] = _AgentMessage(text: l10n.agentWelcome, fromUser: false);
    }
    _welcomeLocaleName = l10n.localeName;
  }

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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool launched = await AgentService.instance.launchAgent(
      prompt: l10n.agentDefaultPrompt,
    );
    if (!mounted) return;
    if (!launched) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.agentNativeUnavailable)));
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
    if (!mounted) return;
    final AgentReply reply = AgentBrain(
      AppScope.of(context),
      l10n: AppLocalizations.of(context),
    ).think(message);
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
            content: Text(
              l10n.agentPackingGenerated(
                _packingTemplateLabel(l10n, action.template),
              ),
            ),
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.agentPreparationGenerated)));
        break;
      case AgentActionKind.applyPace:
        repo.applyPaceMode(action.tripId!, comfortable: action.comfortable);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              action.comfortable
                  ? l10n.agentPaceComfortable
                  : l10n.agentPaceCompact,
            ),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            Icon(Icons.auto_awesome, size: 22, color: colors.primary),
            const SizedBox(width: 8),
            Text(l10n.agentPageTitle),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.agentLaunchXiaoyiTooltip,
            onPressed: _launchNativeAgent,
            icon: const Icon(Icons.open_in_new),
          ),
          IconButton(
            tooltip: l10n.agentClearConversationTooltip,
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
                        ? l10n.agentNativeConnected
                        : l10n.agentLocalMode,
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
                      decoration: InputDecoration(
                        hintText: l10n.agentInputHint,
                        prefixIcon: Icon(Icons.chat_bubble_outline),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: l10n.agentSendMessage,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                label: Text(_actionLabel(context, l10n, action)),
                style: FilledButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
            if (!message.fromUser && message.source != null) ...[
              const SizedBox(height: 7),
              Text(
                _sourceLabel(l10n, message.source!),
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

  String _actionLabel(
    BuildContext context,
    AppLocalizations l10n,
    AgentAction action,
  ) {
    final AppRepository repo = AppScope.of(context);
    switch (action.kind) {
      case AgentActionKind.createTrip:
        final Destination? destination = repo.destinationById(
          action.destinationId ?? '',
        );
        if (destination == null) return l10n.agentActionCreateTrip;
        if (action.days == null) {
          return l10n.agentActionCreateTripForSeason(destination.name);
        }
        return l10n.agentActionCreateTripForDays(
          destination.name,
          action.days!,
          action.compact
              ? l10n.agentActionComfortablePace
              : l10n.agentActionCompactPace,
        );
      case AgentActionKind.addPacking:
        final Trip? trip = action.tripId == null
            ? null
            : repo.tripById(action.tripId!);
        return l10n.agentActionFillPacking(
          _packingTemplateLabel(l10n, action.template),
          trip?.title ?? '',
        );
      case AgentActionKind.openTrip:
        return l10n.agentActionOpenTrip;
      case AgentActionKind.generatePreparation:
        return l10n.agentActionGeneratePreparation;
      case AgentActionKind.applyPace:
        return action.comfortable
            ? l10n.agentActionApplyComfortablePace
            : l10n.agentActionApplyCompactPace;
    }
  }

  String _sourceLabel(AppLocalizations l10n, String source) => switch (source) {
    'localAssistant' => l10n.agentSourceLocal,
    'localItineraryEngine' => l10n.agentSourceItineraryEngine,
    'localPackingEngine' => l10n.agentSourcePackingEngine,
    'destinationCatalog' => l10n.agentSourceDestinationCatalog,
    'localTripAnalysis' => l10n.agentSourceItineraryAnalysis,
    _ => source,
  };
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> localizedPrompts = <String>[
      l10n.agentPromptKyoto,
      l10n.agentPromptDaliPacking,
      l10n.agentPromptIcelandSeason,
      l10n.agentPromptAutumnDestinations,
    ];
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: localizedPrompts.length,
        separatorBuilder: (_, int index) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) => ActionChip(
          avatar: Icon(
            Icons.arrow_outward,
            size: 15,
            color: Theme.of(context).colorScheme.primary,
          ),
          label: Text(localizedPrompts[index]),
          onPressed: () => onSelected(localizedPrompts[index]),
        ),
      ),
    );
  }
}
