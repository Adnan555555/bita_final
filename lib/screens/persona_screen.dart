// lib/screens/persona_screen.dart
// ─────────────────────────────────────────────────────────────
//  Bita — Persona / Character Screen
//  Fixed: controllers only initialized once in initState (not didChangeDependencies).
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../model/model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widget/bita_button.dart';
import '../widget/bita_input.dart';
import '../widget/section_label.dart';

class PersonaScreen extends StatefulWidget {
  const PersonaScreen({super.key});

  @override
  State<PersonaScreen> createState() => _PersonaScreenState();
}

class _PersonaScreenState extends State<PersonaScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _toneCtrl;
  late TextEditingController _invokeCtrl;
  late List<String> _forbidden;
  late int _maxLen;
  late int _voice;
  final _forbiddenCtrl = TextEditingController();
  bool _initialized = false;

  static const _pitchValues = [0.8, 1.1, 1.4];
  static const _rateValues = [0.4, 0.5, 0.6];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only initialize once — prevents controllers resetting on every rebuild
    if (_initialized) return;
    _initialized = true;
    final p = context.read<AppState>().persona;
    _nameCtrl = TextEditingController(text: p.name);
    _toneCtrl = TextEditingController(text: p.tone);
    _invokeCtrl = TextEditingController(text: p.invocationWord);
    _forbidden = List<String>.from(p.forbidden);
    _maxLen = p.maxResponseLength;
    _voice = p.voiceIndex;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _toneCtrl.dispose();
    _invokeCtrl.dispose();
    _forbiddenCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lenLabels = [l.lenVeryShort, l.lenShort, l.lenMedium, l.lenLong];
    final voiceLabels = [l.voiceDeep, l.voiceMedium, l.voiceHigh];

    return Consumer<AppState>(
      builder: (context, state, _) => Scaffold(
        backgroundColor: BitaTheme.bg,
        appBar: AppBar(title: Text(l.personaTitle)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.labelConfiguration,
                style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 2.5,
                    color: BitaTheme.textMuted)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BitaTheme.cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionLabel(l.labelCharacterName),
                  BitaInput(controller: _nameCtrl, hint: 'Bita'),
                  const SizedBox(height: 12),
                  SectionLabel(l.labelToneAI),
                  BitaInput(
                      controller: _toneCtrl,
                      hint: 'místico, ceremonioso, seguro',
                      maxLines: 2),
                  const SizedBox(height: 12),
                  SectionLabel(l.labelInvocationWord),
                  BitaInput(controller: _invokeCtrl, hint: 'Bita…'),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionLabel(l.labelMaxResponseLength),
            const SizedBox(height: 7),
            Row(
              children: List.generate(
                  lenLabels.length,
                  (i) => Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _maxLen = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin:
                                const EdgeInsets.symmetric(horizontal: 3),
                            padding:
                                const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: _maxLen == i
                                  ? const Color(0xFF4A2090)
                                  : BitaTheme.bgPanel,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _maxLen == i
                                    ? BitaTheme.purple
                                    : BitaTheme.border,
                                width: _maxLen == i ? 1.2 : 0.5,
                              ),
                            ),
                            child: Text(lenLabels[i],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 7.5,
                                  letterSpacing: 0.8,
                                  color: _maxLen == i
                                      ? BitaTheme.purpleLight
                                      : BitaTheme.textMuted,
                                )),
                          ),
                        ),
                      )),
            ),
            const SizedBox(height: 18),
            SectionLabel(l.labelVoiceTTS),
            const SizedBox(height: 7),
            Row(
              children: List.generate(
                  voiceLabels.length,
                  (i) => Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _voice = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin:
                                const EdgeInsets.symmetric(horizontal: 3),
                            padding:
                                const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: _voice == i
                                  ? const Color(0xFF4A2090)
                                  : BitaTheme.bgPanel,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _voice == i
                                    ? BitaTheme.purple
                                    : BitaTheme.border,
                                width: _voice == i ? 1.2 : 0.5,
                              ),
                            ),
                            child: Text(voiceLabels[i],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1.2,
                                  color: _voice == i
                                      ? BitaTheme.purpleLight
                                      : BitaTheme.textMuted,
                                )),
                          ),
                        ),
                      )),
            ),
            const SizedBox(height: 18),
            SectionLabel(l.labelForbiddenPhrases),
            const SizedBox(height: 7),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                ..._forbidden.map((f) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: BitaTheme.forbidden.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                            color: BitaTheme.forbidden.withOpacity(0.4),
                            width: 0.5),
                      ),
                      child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(f,
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: BitaTheme.forbidden)),
                            const SizedBox(width: 7),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _forbidden.remove(f)),
                              child: const Icon(Icons.close,
                                  size: 13, color: BitaTheme.forbidden),
                            ),
                          ]),
                    )),
                GestureDetector(
                  onTap: () async {
                    await showDialog(
                      context: context,
                      builder: (_) => _AddForbiddenDialog(
                        ctrl: _forbiddenCtrl,
                        onAdd: (s) => setState(() => _forbidden.add(s)),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border:
                          Border.all(color: BitaTheme.border, width: 0.5),
                    ),
                    child: Text(l.btnAddPhrase,
                        style: const TextStyle(
                            fontSize: 11, color: BitaTheme.textMuted)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            BitaButton(
              l.btnSaveCharacter,
              loading: state.status == AppStatus.loading,
              onTap: () async {
                final updated = state.persona.copyWith(
                  name: _nameCtrl.text.trim(),
                  tone: _toneCtrl.text.trim(),
                  invocationWord: _invokeCtrl.text.trim(),
                  forbidden: _forbidden,
                  maxResponseLength: _maxLen,
                  voiceIndex: _voice,
                  pitch: _pitchValues[_voice],
                  speechRate: _rateValues[_voice],
                );
                await state.updatePersona(updated);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l.characterSaved)));
                }
              },
            ),
            const SizedBox(height: 10),
            BitaButton(
              l.btnResetDefault,
              ghost: true,
              onTap: () async {
                const defaultPersona = Persona();
                await state.updatePersona(defaultPersona);
                setState(() {
                  _nameCtrl.text = defaultPersona.name;
                  _toneCtrl.text = defaultPersona.tone;
                  _invokeCtrl.text = defaultPersona.invocationWord;
                  _forbidden = List<String>.from(defaultPersona.forbidden);
                  _maxLen = defaultPersona.maxResponseLength;
                  _voice = defaultPersona.voiceIndex;
                });
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _AddForbiddenDialog extends StatelessWidget {
  final TextEditingController ctrl;
  final ValueChanged<String> onAdd;
  const _AddForbiddenDialog({required this.ctrl, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return AlertDialog(
      backgroundColor: BitaTheme.bgPanel,
      title: Text(l.dialogAddPhrase,
          style: const TextStyle(
            fontSize: 14,
            letterSpacing: 2,
            color: BitaTheme.textPrim,
            fontWeight: FontWeight.w700,
          )),
      content: BitaInput(controller: ctrl, hint: l.dialogForbiddenHint),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.btnCancel,
              style: const TextStyle(color: BitaTheme.textMuted)),
        ),
        TextButton(
          onPressed: () {
            if (ctrl.text.isNotEmpty) {
              onAdd(ctrl.text.trim());
              ctrl.clear();
            }
            Navigator.pop(context);
          },
          child: Text(l.btnAdd,
              style: const TextStyle(
                  color: BitaTheme.purpleLight,
                  fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
