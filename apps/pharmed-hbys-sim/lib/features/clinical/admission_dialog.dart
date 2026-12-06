import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'admission_form_notifier.dart';

/// Seçili kayıt için demo yatış açar ya da [hospitalization] verilirse onu
/// düzenler (servis / oda / yatak değişikliği). Kaydedilen yatışı döndürür.
/// [updater] verilirse düzenleme ona kaydedilir (PharMed sekmesi), yoksa simülatöre.
class AdmissionDialog extends ConsumerStatefulWidget {
  const AdmissionDialog({
    super.key,
    required this.patient,
    this.hospitalization,
    this.inPharmed = false,
    this.updater,
    this.info,
  });

  final Patient patient;

  /// Düzenlemenin kaydedileceği yer; null → simülatör.
  final Future<Result<void>> Function(Hospitalization)? updater;

  /// Bilgi satırı; null → varsayılan (yeni yatış / simülatörde düzenleme).
  final String? info;

  /// Düzenlenen yatış; null → yeni yatış.
  final Hospitalization? hospitalization;

  /// Düzenlenen yatış PharMed'e aktarılmış mı (bilgi metni için).
  final bool inPharmed;

  static Future<Hospitalization?> show(
    BuildContext context,
    Patient patient, {
    Hospitalization? hospitalization,
    bool inPharmed = false,
    Future<Result<void>> Function(Hospitalization)? updater,
    String? info,
  }) => showDialog<Hospitalization>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AdmissionDialog(
      patient: patient,
      hospitalization: hospitalization,
      inPharmed: inPharmed,
      updater: updater,
      info: info,
    ),
  );

  @override
  ConsumerState<AdmissionDialog> createState() => _AdmissionDialogState();
}

class _AdmissionDialogState extends ConsumerState<AdmissionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final AdmissionFormNotifier _n;

  @override
  void initState() {
    super.initState();
    _n = AdmissionFormNotifier(
      patient: widget.patient,
      serviceRepository: ref.read(serviceRepositoryProvider),
      demoRepository: ref.read(demoClinicalRepositoryProvider),
      existing: widget.hospitalization,
      updater: widget.updater,
    );
    if (_n.isEdit) {
      // Build sırasında bildirim yapılmasın diye ilk kareden sonra.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _n.restoreSelection();
      });
    }
  }

  /// Düzenlemede servis/doktor nesnesi yalnızca id ile gelebilir; ad tanımlardan.
  String _serviceLabel(HospitalService s) => s.name ?? ref.read(referenceNamesProvider).service(s);

  String _doctorLabel(User u) => u.fullName.trim().isNotEmpty ? u.fullName : ref.read(referenceNamesProvider).doctor(u);

  @override
  void dispose() {
    _n.dispose();
    super.dispose();
  }

  Future<Result<ApiResponse<List<HospitalService>>?>> _services(int skip, int take, String? search) =>
      GetServicesUseCase(ref.read(serviceRepositoryProvider))(PagedQueryParams(searchQuery: search, skip: skip, take: take));

  Future<Result<ApiResponse<List<T>>?>> _local<T>(List<T> items, String Function(T) name, String? search) async {
    final q = search?.trim().toLowerCase() ?? '';
    final list = q.isEmpty ? items : items.where((e) => name(e).toLowerCase().contains(q)).toList();
    return Result.ok(ApiResponse(data: list, totalCount: list.length));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _n.admissionDate,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 30)),
    );
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_n.admissionDate));
    _n.setAdmissionDate(DateTime(d.year, d.month, d.day, t?.hour ?? 0, t?.minute ?? 0));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final hosp = await _n.submit();
    if (hosp != null && mounted) Navigator.of(context).pop(hosp);
  }

  String? _required(Object? v) => v == null ? context.sim.common_requiredFieldError : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.sim;
    return ListenableBuilder(
      listenable: _n,
      builder: (context, _) {
        return AlertDialog(
          title: Text(_n.isEdit ? s.admissionEdit_title : s.clinical_admitButton),
          content: SizedBox(
            width: 640,
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Text(
                      '${widget.patient.fullName} · TC ${orDash(widget.patient.tcNo)}'
                      '${_n.isEdit ? ' · ${s.common_hospitalizationTitle(widget.hospitalization!.code ?? '-')}' : ''}',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      widget.info ??
                          (!_n.isEdit
                              ? s.admission_info
                              : (widget.inPharmed ? s.admissionEdit_infoInPharmed : s.admissionEdit_info)),
                      style: theme.textTheme.bodySmall,
                    ),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: MedSelectionField<HospitalService>(
                            label: s.admission_physicalServiceLabel,
                            initialValue: _n.physicalService,
                            labelBuilder: _serviceLabel,
                            validator: _required,
                            dataSource: _services,
                            onSelected: _n.selectPhysicalService,
                          ),
                        ),
                        Expanded(
                          child: MedSelectionField<HospitalService>(
                            key: ValueKey('inpatient_${_n.inpatientService?.id}'),
                            label: s.admission_inpatientServiceLabel,
                            initialValue: _n.inpatientService,
                            labelBuilder: _serviceLabel,
                            validator: _required,
                            dataSource: _services,
                            onSelected: _n.selectInpatientService,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: MedSelectionField<Room>(
                            key: ValueKey('room_${_n.physicalService?.id}_${_n.rooms.length}'),
                            label: _n.loadingRooms ? s.admission_roomLoadingLabel : s.admission_roomLabel,
                            enabled: _n.physicalService != null && !_n.loadingRooms,
                            initialValue: _n.room,
                            labelBuilder: (r) => r.name ?? '-',
                            validator: _required,
                            dataSource: (_, _, search) => _local<Room>(_n.rooms, (r) => r.name ?? '', search),
                            onSelected: _n.selectRoom,
                          ),
                        ),
                        Expanded(
                          child: MedSelectionField<Bed>(
                            key: ValueKey('bed_${_n.room?.id}_${_n.beds.length}'),
                            label: _n.loadingBeds ? s.admission_bedLoadingLabel : s.admission_bedLabel,
                            enabled: _n.room != null && !_n.loadingBeds,
                            initialValue: _n.bed,
                            labelBuilder: (b) => b.name ?? '-',
                            validator: _required,
                            dataSource: (_, _, search) => _local<Bed>(_n.beds, (b) => b.name ?? '', search),
                            onSelected: _n.selectBed,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: MedSelectionField<User>(
                            label: s.admission_doctorLabel,
                            initialValue: _n.doctor,
                            labelBuilder: _doctorLabel,
                            validator: _required,
                            dataSource: (skip, take, search) => GetDoctorsUseCase(ref.read(userRepositoryProvider))(
                              GetDoctorsParams(search: search, skip: skip, take: take),
                            ),
                            onSelected: _n.selectDoctor,
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: s.admission_dateLabel,
                                border: const OutlineInputBorder(),
                                isDense: true,
                                suffixIcon: const Icon(Icons.event_outlined, size: 18),
                              ),
                              child: Text(formatDateTime(_n.admissionDate)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    TextFormField(
                      initialValue: _n.description,
                      onChanged: (v) => _n.description = v,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: s.common_descriptionLabel,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    CheckboxListTile(
                      value: _n.isBaby,
                      onChanged: (_) => _n.toggleBaby(),
                      title: Text(s.admission_babyCheckbox),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                    ),
                    if (_n.error != null) Text(_n.error!, style: TextStyle(color: theme.colorScheme.error)),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: _n.submitting ? null : () => Navigator.of(context).pop(),
              child: Text(s.common_cancelButton),
            ),
            FilledButton.icon(
              onPressed: _n.submitting ? null : _submit,
              icon: _n.submitting
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(_n.isEdit ? Icons.save_outlined : Icons.local_hotel_outlined),
              label: Text(_n.isEdit ? s.common_saveButton : s.clinical_admitButton),
            ),
          ],
        );
      },
    );
  }
}
