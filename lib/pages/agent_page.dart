import 'package:flutter/material.dart';

import 'package:tripwise/l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/ai_service.dart';
import '../services/agent_service.dart';
import '../services/auth_service.dart';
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
    this.model,
    this.actions = const <AgentAction>[],
  });

  final String text;
  final bool fromUser;
  final String? source;
  final String? model;
  final List<AgentAction> actions;
}

class AgentPage extends StatefulWidget {
  const AgentPage({super.key, this.aiService});

  @visibleForTesting
  final AiService? aiService;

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
  bool _checkingAi = true;
  AiStatus? _aiStatus;

  AiService get _ai => widget.aiService ?? AiService.instance;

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
    _checkAi();
  }

  Future<void> _checkAi() async {
    AiStatus? status;
    try {
      status = await _ai.status(bearer: AuthService.instance.accessToken);
    } catch (_) {
      status = null;
    }
    if (!mounted) return;
    setState(() {
      _aiStatus = status;
      _checkingAi = false;
    });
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

    if (_checkingAi) await _checkAi();
    if (!mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AgentReply localReply = AgentBrain(
      AppScope.of(context),
      l10n: l10n,
    ).think(message);
    final _AgentMessage reply = await _answer(message, localReply, l10n);
    if (!mounted) return;
    setState(() {
      _messages.add(reply);
      _sending = false;
    });
    _scrollToBottom();
  }

  Future<_AgentMessage> _answer(
    String prompt,
    AgentReply localReply,
    AppLocalizations l10n,
  ) async {
    final bool hasLocalAction = localReply.actions.any(
      (AgentAction action) => action.kind != AgentActionKind.createTrip,
    );
    if (localReply.source == 'localTripAnalysis' || hasLocalAction) {
      return _fromLocal(localReply);
    }

    if (_aiStatus?.configured != true) return _fromLocal(localReply);

    final bool itineraryRequest =
        localReply.source == 'localItineraryEngine' ||
        _isItineraryRequest(prompt);
    try {
      if (itineraryRequest) {
        final GeneratedItinerary itinerary = await _ai.generateItinerary(
          prompt: prompt,
          locale: l10n.localeName,
          bearer: AuthService.instance.accessToken,
        );
        return _AgentMessage(
          text: _formatItinerary(itinerary, l10n),
          fromUser: false,
          source: 'remoteModel',
          model: itinerary.model,
          actions: <AgentAction>[
            AgentAction.createGeneratedTrip(itinerary: itinerary),
          ],
        );
      }
      final AiChatResult result = await _ai.chat(
        message: prompt,
        locale: l10n.localeName,
        bearer: AuthService.instance.accessToken,
      );
      return _AgentMessage(
        text: result.reply,
        fromUser: false,
        source: 'remoteModel',
        model: result.model,
      );
    } on AiServiceException {
      return _AgentMessage(
        text: l10n.agentAiRequestFailed,
        fromUser: false,
        source: 'aiRequestFailed',
      );
    } catch (_) {
      return _AgentMessage(
        text: l10n.agentAiRequestFailed,
        fromUser: false,
        source: 'aiRequestFailed',
      );
    }
  }

  _AgentMessage _fromLocal(AgentReply reply) => _AgentMessage(
    text: reply.text,
    fromUser: false,
    source: reply.source,
    actions: reply.actions,
  );

  bool _isItineraryRequest(String prompt) => RegExp(
    r'路线|行程|规划|计划|旅游|旅行|游玩|自由行|几日游|itinerary|route|\bplan\b|travel plan|trip plan',
    caseSensitive: false,
  ).hasMatch(prompt);

  String _formatItinerary(GeneratedItinerary itinerary, AppLocalizations l10n) {
    final StringBuffer text = StringBuffer()
      ..writeln(
        l10n.agentAiItineraryIntro(itinerary.destination, itinerary.title),
      )
      ..writeln(itinerary.overview)
      ..writeln();
    for (final GeneratedItineraryDay day in itinerary.days) {
      text.writeln(
        l10n.agentPlanDay(
          day.dayIndex + 1,
          day.activities
              .map((GeneratedActivity activity) => activity.title)
              .join(' · '),
        ),
      );
    }
    text
      ..writeln()
      ..write(l10n.agentAiItineraryDisclaimer);
    return text.toString();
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
      case AgentActionKind.createGeneratedTrip:
        final GeneratedItinerary? itinerary = action.itinerary;
        if (itinerary == null) return;
        final Trip? trip = repo.createTripFromGeneratedItinerary(itinerary);
        if (trip == null) return;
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
                _sourceLabel(l10n, message.source!, message.model),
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
      case AgentActionKind.createGeneratedTrip:
        return l10n.agentActionSaveGeneratedTrip(
          action.itinerary?.destination ?? '',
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

  String _sourceLabel(AppLocalizations l10n, String source, String? model) =>
      switch (source) {
        'localAssistant' => l10n.agentSourceLocal,
        'localItineraryEngine' => l10n.agentSourceItineraryEngine,
        'localPackingEngine' => l10n.agentSourcePackingEngine,
        'destinationCatalog' => l10n.agentSourceDestinationCatalog,
        'localTripAnalysis' => l10n.agentSourceItineraryAnalysis,
        'remoteModel' => l10n.agentSourceRemoteModel(model ?? ''),
        'aiRequestFailed' => l10n.agentSourceRequestError,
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
