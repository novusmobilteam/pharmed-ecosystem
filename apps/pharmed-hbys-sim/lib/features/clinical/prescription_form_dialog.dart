import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../core/clinical_sources.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'clinical_notifier.dart';

/// Mock reçete formu — manager'daki reçete formuyla aynı kurallar: doktor
/// zorunlu; her kalemde ilaç, doz (> 0), istem tipi ve en az bir uygulama saati
/// (en fazla 6). Kayıt normal akıştaki gibi iki adımdır (başlık → kalemler).
class PrescriptionFormDialog extends ConsumerStatefulWidget {
  const PrescriptionFormDialog({super.key, required this.clinical, required this.hospitalization});

  final ClinicalNotifier clinical;
  final Hospitalization hospitalization;

  static Future<Prescription?> show(BuildContext context, ClinicalNotifier clinical, Hospitalization h) =>
      showDialog<Prescription>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PrescriptionFormDialog(clinical: clinical, hospitalization: h),
      );

  @override
  ConsumerState<PrescriptionFormDialog> createState() => _PrescriptionFormDialogState();
}

class _Draft {
  _Draft(this.key, this.item);

  final int key;
  PrescriptionItem item;
}

class _PrescriptionFormDialogState extends ConsumerState<PrescriptionFormDialog> {
  static const _maxTimes = 6;

  User? _doctor;
  final List<_Draft> _items = [];
  int _nextKey = 0;
  bool _submitted = false;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _doctor = widget.hospitalization.doctor;
    _addItem();
  }

  void _addItem() => setState(() {
    _items.add(_Draft(_nextKey++, const PrescriptionItem(requestType: RequestType.normal, dosePiece: 1)));
  });

  void _update(_Draft d, PrescriptionItem Function(PrescriptionItem) f) => setState(() => d.item = f(d.item));

  bool _valid(PrescriptionItem i) =>
      i.medicine != null && (i.dosePiece ?? 0) > 0 && i.requestType != null && (i.times?.isNotEmpty ?? false);

  bool get _canSave => _doctor != null && _items.isNotEmpty && _items.every((d) => _valid(d.item));

  Future<void> _addTime(_Draft d) async {
    final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
    if (t == null) return;
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    _update(d, (i) {
      final list = [...?i.times];
      if (list.any((x) => x.hour == dt.hour && x.minute == dt.minute)) return i;
      list
        ..add(dt)
        ..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));
      return i.copyWith(times: list);
    });
  }

  void _removeTime(_Draft d, DateTime t) => _update(d, (i) {
    final list = [...?i.times]..remove(t);
    // copyWith null'ı yok sayar; boş liste "saat yok" demektir.
    return i.copyWith(times: list);
  });

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (!_canSave) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final h = widget.hospitalization;
    final prescription = Prescription(
      code: 100000000 + Random().nextInt(900000000),
      hospitalizationId: h.id,
      hospitalization: h,
      prescriptionDate: DateTime.now(),
    );
    final items = _items
        .map((d) => d.item.copyWith(doctor: _doctor, doctorId: _doctor?.id, medicineId: d.item.medicine?.id))
        .toList();
    final res = await widget.clinical.createPrescription(prescription, items);
    if (!mounted) return;
    res.when(
      ok: (p) => Navigator.of(context).pop(p ?? prescription),
      error: (e) => setState(() {
        _busy = false;
        _error = e.message;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final h = widget.hospitalization;
    final s = context.sim;

    return AlertDialog(
      title: Text(s.clinical_writePrescriptionButton),
      content: SizedBox(
        width: 820,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(
                s.prescriptionForm_header(
                  widget.clinical.patient.fullName,
                  h.code ?? '-',
                  h.physicalService?.name ?? '-',
                  formatDate(h.admissionDate),
                ),
                style: theme.textTheme.titleSmall,
              ),
              MedSelectionField<User>(
                label: s.admission_doctorLabel,
                initialValue: _doctor,
                labelBuilder: (u) => u.fullName,
                dataSource: (skip, take, search) => GetDoctorsUseCase(ref.read(userRepositoryProvider))(
                  GetDoctorsParams(search: search, skip: skip, take: take),
                ),
                onSelected: (u) => setState(() => _doctor = u),
              ),
              if (_submitted && _doctor == null)
                Text(s.prescriptionForm_doctorRequiredError, style: TextStyle(color: theme.colorScheme.error)),
              for (var i = 0; i < _items.length; i++) _itemCard(context, i, _items[i]),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _addItem,
                  icon: const Icon(Icons.add),
                  label: Text(s.prescriptionForm_addItemButton),
                ),
              ),
              if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(s.common_cancelButton)),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(s.prescriptionForm_saveButton),
        ),
      ],
    );
  }

  Widget _itemCard(BuildContext context, int index, _Draft d) {
    final theme = Theme.of(context);
    final item = d.item;
    final times = item.times ?? const <DateTime>[];
    final showErrors = _submitted && !_valid(item);
    final s = context.sim;

    return Card(
      key: ValueKey(d.key),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text('${index + 1}.', style: theme.textTheme.titleSmall),
                ),
                Expanded(
                  flex: 5,
                  child: MedSelectionField<Medicine>(
                    label: s.prescriptionForm_medicineLabel,
                    initialValue: item.medicine,
                    labelBuilder: (m) => m.name ?? '-',
                    dataSource: (skip, take, search) => GetMedicinesUseCase(ref.read(medicineRepositoryProvider))(
                      PagedQueryParams(skip: skip, take: take, searchQuery: search),
                    ),
                    onSelected: (m) => _update(d, (i) => i.copyWith(medicine: m, medicineId: m?.id)),
                  ),
                ),
                SizedBox(
                  width: 150,
                  child: TextFormField(
                    initialValue: item.dosePiece == null ? '' : formatAmount(item.dosePiece),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: InputDecoration(
                      labelText: s.prescriptionForm_doseLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                      suffixText: item.medicine?.prescriptionUnitLocalized(context),
                    ),
                    onChanged: (v) => _update(d, (i) => i.copyWith(dosePiece: double.tryParse(v.replaceAll(',', '.')) ?? 0)),
                  ),
                ),
                SizedBox(
                  width: 130,
                  child: DropdownButtonFormField<RequestType>(
                    initialValue: item.requestType ?? RequestType.normal,
                    // Tema varsayılanı titleMedium (kalın); normal punto.
                    style: theme.textTheme.bodyMedium,
                    decoration: InputDecoration(
                      labelText: s.prescriptionForm_requestTypeLabel,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: [
                      DropdownMenuItem(value: RequestType.normal, child: Text(s.enumCore_requestTypeNormal)),
                      DropdownMenuItem(value: RequestType.emergency, child: Text(s.enumCore_requestTypeEmergency)),
                    ],
                    onChanged: (v) => _update(d, (i) => i.copyWith(requestType: v)),
                  ),
                ),
                IconButton(
                  tooltip: s.prescriptionForm_removeItemTooltip,
                  onPressed: _busy || _items.length == 1 ? null : () => setState(() => _items.remove(d)),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(s.prescriptionForm_timesLabel(times.length, _maxTimes), style: theme.textTheme.bodySmall),
                for (final t in times)
                  InputChip(
                    label: Text('${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'),
                    onDeleted: () => _removeTime(d, t),
                  ),
                if (times.length < _maxTimes)
                  ActionChip(avatar: const Icon(Icons.add, size: 16), label: Text(s.prescriptionForm_addTimeChip), onPressed: () => _addTime(d)),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: Text(s.prescription_firstDoseEmergencyFlag),
                  selected: item.firstDoseEmergency ?? false,
                  onSelected: (v) => _update(d, (i) => i.copyWith(firstDoseEmergency: v)),
                ),
                FilterChip(
                  label: Text(s.prescription_askDoctorFlag),
                  selected: item.askDoctor ?? false,
                  onSelected: (v) => _update(d, (i) => i.copyWith(askDoctor: v)),
                ),
                FilterChip(
                  label: Text(s.prescription_whenNeededFlag),
                  selected: item.inCaseOfNecessity ?? false,
                  onSelected: (v) => _update(d, (i) => i.copyWith(inCaseOfNecessity: v)),
                ),
              ],
            ),
            TextFormField(
              initialValue: item.description,
              decoration: InputDecoration(labelText: s.common_descriptionLabel, border: const OutlineInputBorder(), isDense: true),
              onChanged: (v) => _update(d, (i) => i.copyWith(description: v)),
            ),
            if (showErrors)
              Text(
                s.prescriptionForm_itemInvalidError,
                style: TextStyle(color: theme.colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
