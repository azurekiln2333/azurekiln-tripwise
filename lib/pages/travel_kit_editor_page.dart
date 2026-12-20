import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/travel_growth.dart';
import '../widgets/app_scope.dart';

class TravelKitEditorPage extends StatefulWidget {
  const TravelKitEditorPage({this.kit, this.sourceTripId, super.key});

  final TravelKit? kit;
  final String? sourceTripId;

  @override
  State<TravelKitEditorPage> createState() => _TravelKitEditorPageState();
}

class _TravelKitEditorPageState extends State<TravelKitEditorPage> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  bool _initialized = false;
  String _name = '';
  String _todos = '';
  String _packing = '';
  String _lesson = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final String? tripId = widget.sourceTripId;
    final TravelKit? draft =
        widget.kit ??
        (tripId == null ? null : AppScope.of(context).kitDraftFromTrip(tripId));
    if (draft == null) return;
    _name = draft.name;
    _todos = draft.todos.join('\n');
    _packing = draft.packing.join('\n');
    _lesson = draft.lesson;
  }

  List<String> _lines(String text) => text
      .split('\n')
      .map((String line) => line.trim())
      .where((String line) => line.isNotEmpty)
      .toList();

  void _save() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!_form.currentState!.validate()) return;
    if (_lines(_todos).isEmpty && _lines(_packing).isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.passportKitNeedsItems)));
      return;
    }
    final TravelKit? saved = AppScope.of(context).saveTravelKit(
      id: widget.kit?.id,
      name: _name,
      todos: _lines(_todos),
      packing: _lines(_packing),
      lesson: _lesson,
      sourceTripId: widget.sourceTripId ?? widget.kit?.sourceTripId,
    );
    if (saved == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.passportKitSaveFailed)));
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.kit == null ? l10n.passportCreateKit : l10n.passportEditKit,
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(l10n.passportKitEditorHint),
            if (widget.sourceTripId != null) ...[
              const SizedBox(height: 8),
              Text(l10n.passportReflectionEditorHint),
            ],
            const SizedBox(height: 20),
            TextFormField(
              key: const ValueKey<String>('kit-name'),
              initialValue: _name,
              decoration: InputDecoration(labelText: l10n.passportKitName),
              textInputAction: TextInputAction.next,
              onChanged: (String value) => _name = value,
              validator: (String? value) =>
                  value == null || value.trim().isEmpty
                  ? l10n.passportKitNameRequired
                  : null,
            ),
            const SizedBox(height: 18),
            TextFormField(
              key: const ValueKey<String>('kit-todos'),
              initialValue: _todos,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: l10n.passportKitTodos,
                helperText: l10n.passportKitOnePerLine,
              ),
              onChanged: (String value) => _todos = value,
            ),
            const SizedBox(height: 18),
            TextFormField(
              key: const ValueKey<String>('kit-packing'),
              initialValue: _packing,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(
                labelText: l10n.passportKitPacking,
                helperText: l10n.passportKitOnePerLine,
              ),
              onChanged: (String value) => _packing = value,
            ),
            const SizedBox(height: 18),
            TextFormField(
              key: const ValueKey<String>('kit-lesson'),
              initialValue: _lesson,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(labelText: l10n.passportKitLesson),
              onChanged: (String value) => _lesson = value,
              validator: (String? value) =>
                  widget.sourceTripId != null &&
                      (value == null || value.trim().isEmpty)
                  ? l10n.passportKitLessonRequired
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey<String>('kit-save'),
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(l10n.commonSave),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
