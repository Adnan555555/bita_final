// lib/screens/script_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../model/model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widget/bita_button.dart';
import '../widget/bita_divider.dart';
import '../widget/bita_input.dart';
import '../widget/bita_tag.dart';
import '../widget/routine_card.dart';
import '../widget/section_label.dart';

class ScriptScreen extends StatefulWidget {
  const ScriptScreen({super.key});

  @override
  State<ScriptScreen> createState() => _ScriptScreenState();
}

class _ScriptScreenState extends State<ScriptScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Consumer<AppState>(
      builder: (context, state, _) {
        final selected = _selectedId != null
            ? state.routines.firstWhere((r) => r.id == _selectedId,
                orElse: () => state.routines.first)
            : null;

        return Scaffold(
          backgroundColor: BitaTheme.bg,
          appBar: AppBar(
            title: Text(l.scriptTitle),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => _showAddRoutineSheet(context, state, l),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A1560),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: BitaTheme.purpleDim, width: 0.5),
                    ),
                    child: Text(l.btnNewRoutine,
                        style: const TextStyle(
                          fontSize: 10, letterSpacing: 1,
                          color: BitaTheme.purpleLight, fontWeight: FontWeight.w600,
                        )),
                  ),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l.labelRoutines,
                  style: const TextStyle(
                      fontSize: 11, letterSpacing: 2.5, color: BitaTheme.textMuted)),
              const SizedBox(height: 12),
              ...state.routines.map((r) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RoutineCard(
                      id: r.name,
                      response: r.response,
                      isExact: r.isExact,
                      active: _selectedId == r.id,
                      onTap: () => setState(
                          () => _selectedId = _selectedId == r.id ? null : r.id),
                    ),
                  )),
              if (selected != null) ...[
                const SizedBox(height: 16),
                const BitaDivider(),
                const SizedBox(height: 16),
                _RoutineDetailPanel(
                  key: ValueKey(selected.id),
                  routine: selected,
                  onSave: (updated) {
                    state.updateRoutine(updated);
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.routineSaved)));
                  },
                  onDelete: () {
                    state.deleteRoutine(selected.id);
                    setState(() => _selectedId = null);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showAddRoutineSheet(BuildContext context, AppState state, AppLocalizations l) {
    final nameCtrl = TextEditingController();
    final respCtrl = TextEditingController();
    final trigCtrl = TextEditingController();
    bool isExact = true;
    List<String> triggers = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: BitaTheme.bgPanel,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NUEVA RUTINA',
                  style: const TextStyle(
                    fontSize: 14, letterSpacing: 3,
                    color: BitaTheme.textPrim, fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 16),
              SectionLabel(l.labelRoutineName),
              BitaInput(controller: nameCtrl, hint: 'carta-elegida'),
              const SizedBox(height: 12),
              Row(children: [
                Text(l.labelType,
                    style: const TextStyle(
                        fontSize: 9, letterSpacing: 1.5, color: BitaTheme.textDim)),
                GestureDetector(
                  onTap: () => setSheetState(() => isExact = true),
                  child: BitaTag(l.labelExact,
                      color: isExact ? BitaTheme.purple : BitaTheme.purpleDim),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setSheetState(() => isExact = false),
                  child: BitaTag(l.labelFree,
                      color: !isExact ? const Color(0xFFD04080) : BitaTheme.purpleDim),
                ),
              ]),
              if (isExact) ...[
                const SizedBox(height: 12),
                SectionLabel(l.labelExactResponse),
                BitaInput(controller: respCtrl, hint: 'El as de picas'),
                const SizedBox(height: 12),
                SectionLabel(l.labelAddVariant),
                Row(children: [
                  Expanded(
                    child: BitaInput(controller: trigCtrl, hint: 'que carta ha elegido'),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (trigCtrl.text.trim().isNotEmpty) {
                        setSheetState(() {
                          triggers.add(trigCtrl.text.trim());
                          trigCtrl.clear();
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                          color: BitaTheme.purpleFaint,
                          borderRadius: BorderRadius.circular(6)),
                      child: const Icon(Icons.add, color: BitaTheme.purpleLight, size: 18),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: triggers
                      .map((t) => GestureDetector(
                            onTap: () => setSheetState(() => triggers.remove(t)),
                            child: BitaTag(t, color: BitaTheme.purpleDim),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 20),
              BitaButton(l.btnCreateRoutine, onTap: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final r = Routine.create(
                  name: nameCtrl.text.trim(),
                  triggers: triggers,
                  response: respCtrl.text.trim(),
                  isExact: isExact,
                );
                state.addRoutine(r);
                Navigator.pop(ctx);
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutineDetailPanel extends StatefulWidget {
  final Routine routine;
  final ValueChanged<Routine> onSave;
  final VoidCallback onDelete;

  const _RoutineDetailPanel({
    super.key,
    required this.routine,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<_RoutineDetailPanel> createState() => _RoutineDetailPanelState();
}

class _RoutineDetailPanelState extends State<_RoutineDetailPanel> {
  late TextEditingController _nameCtrl;
  late TextEditingController _respCtrl;
  late List<String> _triggers;
  late bool _isExact;
  final _addTrigCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.routine.name);
    _respCtrl = TextEditingController(text: widget.routine.response);
    _triggers = List<String>.from(widget.routine.triggers);
    _isExact = widget.routine.isExact;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _respCtrl.dispose();
    _addTrigCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BitaTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(l.btnEditRoutine,
                style: const TextStyle(
                    fontSize: 10, letterSpacing: 2.2, color: BitaTheme.textMuted)),
            const Spacer(),
            GestureDetector(
              onTap: widget.onDelete,
              child: const Icon(Icons.delete_outline, color: BitaTheme.forbidden, size: 18),
            ),
          ]),
          const SizedBox(height: 14),
          SectionLabel(l.labelRoutineName),
          BitaInput(controller: _nameCtrl, hint: 'carta-elegida'),
          const SizedBox(height: 12),
          if (_isExact) ...[
            SectionLabel(l.labelExactResponse),
            BitaInput(controller: _respCtrl, hint: 'El as de picas'),
            const SizedBox(height: 14),
            SectionLabel(l.labelPhrasingVariants),
            ..._triggers.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: BitaTheme.inputFill,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: BitaTheme.borderSoft, width: 0.5),
                        ),
                        child: Text(e.value,
                            style: const TextStyle(fontSize: 12, color: BitaTheme.textMuted)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => setState(() => _triggers.removeAt(e.key)),
                      child: const Icon(Icons.remove_circle_outline,
                          color: BitaTheme.forbidden, size: 20),
                    ),
                  ]),
                )),
            Row(children: [
              Expanded(
                child: BitaInput(
                    controller: _addTrigCtrl, hint: l.labelNewVariant),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  if (_addTrigCtrl.text.trim().isNotEmpty) {
                    setState(() {
                      _triggers.add(_addTrigCtrl.text.trim());
                      _addTrigCtrl.clear();
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                      color: BitaTheme.purpleFaint,
                      borderRadius: BorderRadius.circular(6)),
                  child: const Icon(Icons.add, color: BitaTheme.purpleLight, size: 18),
                ),
              ),
            ]),
          ],
          const SizedBox(height: 14),
          BitaButton(l.btnSaveRoutine, onTap: () {
            widget.onSave(widget.routine.copyWith(
              name: _nameCtrl.text.trim(),
              response: _respCtrl.text.trim(),
              triggers: _triggers,
            ));
          }),
        ],
      ),
    );
  }
}
