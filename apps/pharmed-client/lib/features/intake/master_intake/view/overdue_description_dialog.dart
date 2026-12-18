// [SWREQ-CLI-INTAKE-OVERDUE-001]
// Uygulama saati geçmiş ilaçlar için alım öncesi açıklama dialogu.
// Sonuç: itemId → açıklama. İptal edilirse null döner.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../notifier/overdue_description_dialog_notifier.dart';

Future<Map<int, String>?> showOverdueDescriptionDialog(
  BuildContext context, {
  required List<IntakeItem> items,
  Hospitalization? hospitalization,
}) {
  return showMedDialog<Map<int, String>>(
    context: context,
    barrierDismissible: false,
    builder: (_) => OverdueDescriptionDialog(items: items, hospitalization: hospitalization),
  );
}

class OverdueDescriptionDialog extends ConsumerStatefulWidget {
  const OverdueDescriptionDialog({super.key, required this.items, this.hospitalization});

  final List<IntakeItem> items;
  final Hospitalization? hospitalization;

  @override
  ConsumerState<OverdueDescriptionDialog> createState() => _OverdueDescriptionDialogState();
}

class _OverdueDescriptionDialogState extends ConsumerState<OverdueDescriptionDialog> {
  final _textController = TextEditingController();
  int _syncedRevision = -1;

  /// "+ Yeni gerekçe"ye basılan kart — metin alanı açık kalır.
  bool _writing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(overdueDescriptionDialogNotifierProvider).init(widget.items);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  /// Editör içeriği dışarıdan değiştiyse controller'ı senkronla.
  void _syncEditor(OverdueDescriptionDialogNotifier n) {
    if (_syncedRevision == n.editorRevision) return;
    _syncedRevision = n.editorRevision;
    final text = n.activeEntry.text;
    _textController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  // Claude Design M09 "Zamanı geçmiş ilaç alımı": tek ortak gerekçe
  // anahtarı; her ilaç için kart (ad, saat · gecikme, gerekçe çipleri,
  // "+ Yeni gerekçe"); eksik gerekçe kırmızı; İptal / Devam et.
  @override
  Widget build(BuildContext context) {
    final n = ref.watch(overdueDescriptionDialogNotifierProvider);
    _syncEditor(n);
    final l10n = context.l10n;

    Widget editor() => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          _DescriptionField(controller: _textController, onChanged: n.onTextChanged),
          Row(
            spacing: 8,
            children: [
              Expanded(child: _HintText(notifier: n)),
              if (n.canAddPreset)
                MedButton(
                  label: l10n.intake_overdue_addPreset,
                  size: MedButtonSize.sm,
                  variant: MedButtonVariant.text,
                  onPressed: () => n.addActiveTextAsPreset(
                    onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    Widget card({
      required String title,
      required DateTime? time,
      required OverdueDescriptionEntry entry,
      required bool isActive,
      required VoidCallback onFocus,
    }) {
      final showEditor = isActive && (_writing || entry.text.isNotEmpty);
      final missing = !n.isValid(entry);
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: MedColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isActive && !n.isSame ? MedColors.blue : MedColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                if (time != null) _OverdueTimePill(time: time),
              ],
            ),
            const SizedBox(height: 10),
            _ReasonChips(
              notifier: n,
              selectedId: entry.presetId,
              writing: showEditor,
              onPreset: (id) {
                onFocus();
                setState(() => _writing = false);
                n.togglePreset(id);
              },
              onNew: () {
                onFocus();
                setState(() => _writing = true);
              },
            ),
            if (showEditor) editor(),
            if (missing && !showEditor) ...[
              const SizedBox(height: 8),
              Text(
                l10n.intakeOverdue_pickReason,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.red),
              ),
            ],
          ],
        ),
      );
    }

    return MedAlertDialog(
      tone: MedTone.warning,
      icon: PhosphorIcons.clock(),
      title: l10n.intakeOverdue_title,
      message: l10n.intakeOverdue_message,
      content: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.55),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Row(
                children: [
                  MedToggle(
                    value: n.isSame,
                    onChanged: (v) {
                      setState(() => _writing = false);
                      n.setMode(v ? OverdueDescriptionMode.same : OverdueDescriptionMode.each);
                    },
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.intakeOverdue_sameToggle,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text),
                  ),
                ],
              ),
              if (n.isSame)
                card(
                  title: l10n.intakeOverdue_allMedicines('${n.items.length}'),
                  time: null,
                  entry: n.activeEntry,
                  isActive: true,
                  onFocus: () {},
                )
              else
                for (final (i, item) in n.items.indexed)
                  card(
                    title: item.medicine?.name ?? '—',
                    time: item.time,
                    entry: n.entryFor(item),
                    isActive: i == n.activeIndex,
                    onFocus: () {
                      if (i != n.activeIndex) n.focusItem(i);
                    },
                  ),
            ],
          ),
        ),
      ),
      cancelLabel: l10n.common_cancelButton,
      onCancel: () => Navigator.of(context).pop(),
      confirmLabel: l10n.intakeOverdue_continue,
      onConfirm: n.isComplete ? () => Navigator.of(context).pop(n.buildResult()) : null,
    );
  }
}

/// Gerekçe çipleri — seçili mavi; sonda "+ Yeni gerekçe".
class _ReasonChips extends StatelessWidget {
  const _ReasonChips({
    required this.notifier,
    required this.selectedId,
    required this.writing,
    required this.onPreset,
    required this.onNew,
  });

  final OverdueDescriptionDialogNotifier notifier;
  final int? selectedId;
  final bool writing;
  final ValueChanged<int> onPreset;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (notifier.isLoading(notifier.fetchPresetsOp)) {
      return const Padding(padding: EdgeInsets.all(8), child: Center(child: MedLoadingIndicator()));
    }
    if (notifier.isFailed(notifier.fetchPresetsOp)) {
      return Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(notifier.message(notifier.fetchPresetsOp) ?? '', style: MedTextStyles.bodySm(color: MedColors.red)),
          ),
          MedButton(
            label: l10n.common_retryButton,
            size: MedButtonSize.sm,
            variant: MedButtonVariant.secondary,
            onPressed: notifier.fetchPresets,
          ),
        ],
      );
    }

    Widget chip(String label, bool selected, VoidCallback onTap) => Material(
      color: selected ? MedColors.blueLight : MedColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
          ),
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? MedColors.blue : MedColors.border, width: selected ? 1.5 : 1)),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? MedColors.blue : MedColors.text,
            ),
          ),
        ),
      ),
    );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final preset in notifier.presets)
          if (preset.id case final id?) chip(preset.description ?? '', id == selectedId, () => onPreset(id)),
        chip(l10n.intakeOverdue_newReason, writing, onNew),
      ],
    );
  }
}

/// Kırmızı nokta + "10:00 · 4 sa 12 dk gecikme".
class _OverdueTimePill extends StatelessWidget {
  const _OverdueTimePill({required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final diff = DateTime.now().difference(time);
    final overdue = diff.isNegative ? Duration.zero : diff;
    String two(int v) => v.toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: MedColors.redLight, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(color: MedColors.red, shape: BoxShape.circle),
          ),
          Text(
            '${two(time.hour)}:${two(time.minute)} · '
            '${context.l10n.intake_overdue_overdueBy(overdue.inHours, overdue.inMinutes.remainder(60))}',
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.red),
          ),
        ],
      ),
    );
  }
}

class _DescriptionField extends StatelessWidget {
  const _DescriptionField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
      borderRadius: MedRadius.mdAll,
      borderSide: BorderSide(color: c, width: w),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 3,
      maxLines: 4,
      maxLength: OverdueDescriptionDialogNotifier.maxLength,
      style: MedTextStyles.bodyMd(color: MedColors.text),
      decoration: InputDecoration(
        hintText: context.l10n.intake_overdue_descriptionPlaceholder,
        hintStyle: MedTextStyles.bodyMd(color: MedColors.text4),
        counterText: '', // sayaç editörün altında ayrıca gösteriliyor
        filled: true,
        fillColor: MedColors.surface2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: border(MedColors.border),
        focusedBorder: border(MedColors.blue),
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText({required this.notifier});

  final OverdueDescriptionDialogNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const min = OverdueDescriptionDialogNotifier.minLength;

    final (text, warn) = switch (notifier.hint) {
      OverdueDescriptionHint.presetSelected => (l10n.intake_overdue_hintPresetSelected, false),
      OverdueDescriptionHint.tooShort => (l10n.intake_overdue_hintMinLength(min), true),
      OverdueDescriptionHint.alreadyPreset => (l10n.intake_overdue_hintAlreadyPreset, false),
      OverdueDescriptionHint.canSaveAsPreset => (l10n.intake_overdue_hintCanSave, false),
      OverdueDescriptionHint.idle => (l10n.intake_overdue_hintDefault(min), false),
    };

    return Text(text, style: MedTextStyles.bodySm(color: warn ? MedColors.amberText : MedColors.text3));
  }
}

