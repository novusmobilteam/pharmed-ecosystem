import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/format.dart';
import '../../core/sample_patient.dart';
import '../../l10n/l10n.dart';

/// Kaydet işlemi: oluşturulan hastayı (yanıt boşsa null) döndürür.
typedef SavePatient = Future<Result<Patient?>> Function(Patient patient);

/// Hasta formu: [initial] yoksa yeni kayıt, varsa düzenleme. Kaydı [save] yapar
/// (kayıtlar sekmesinde `POST` / `PUT /DemoPatient`). Kaydedilen hastayı döndürür.
class CreatePatientDialog extends StatefulWidget {
  const CreatePatientDialog({super.key, required this.save, this.initial});

  final SavePatient save;
  final Patient? initial;

  static Future<Patient?> show(BuildContext context, {required SavePatient save, Patient? initial}) =>
      showDialog<Patient>(
        context: context,
        barrierDismissible: false,
        builder: (_) => CreatePatientDialog(save: save, initial: initial),
      );

  @override
  State<CreatePatientDialog> createState() => _CreatePatientDialogState();
}

class _CreatePatientDialogState extends State<CreatePatientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _surname = TextEditingController();
  final _tcNo = TextEditingController();
  final _protocolNo = TextEditingController();
  final _weight = TextEditingController();
  final _mother = TextEditingController();
  final _father = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _description = TextEditingController();

  DateTime? _birthDate;
  Gender _gender = Gender.unknown;
  bool _busy = false;
  String? _error;

  List<TextEditingController> get _all => [
    _name,
    _surname,
    _tcNo,
    _protocolNo,
    _weight,
    _mother,
    _father,
    _phone,
    _address,
    _description,
  ];

  @override
  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    if (p != null) {
      _fill(p);
      _description.text = p.description ?? '';
    }
  }

  void _fillSample() => setState(() => _fill(SamplePatient.create()));

  void _fill(Patient p) {
    _name.text = p.name ?? '';
    _surname.text = p.surname ?? '';
    _tcNo.text = p.tcNo ?? '';
    _protocolNo.text = p.protocolNo ?? '';
    _weight.text = p.weight?.toString() ?? '';
    _mother.text = p.motherName ?? '';
    _father.text = p.fatherName ?? '';
    _phone.text = p.phone ?? '';
    _address.text = p.address ?? '';
    _birthDate = p.birthDate;
    _gender = p.gender ?? Gender.unknown;
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 30),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  String? _t(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });

    final patient = Patient(
      id: widget.initial?.id,
      name: _t(_name),
      surname: _t(_surname),
      tcNo: _t(_tcNo),
      protocolNo: _t(_protocolNo),
      weight: int.tryParse(_weight.text.trim()),
      birthDate: _birthDate,
      gender: _gender,
      motherName: _t(_mother),
      fatherName: _t(_father),
      phone: _t(_phone),
      address: _t(_address),
      description: _t(_description),
    );

    final res = await widget.save(patient);
    if (!mounted) return;
    res.when(
      ok: (created) => Navigator.of(context).pop(created ?? patient),
      error: (e) => setState(() {
        _busy = false;
        _error = e.message;
      }),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: c,
      validator: validator,
      inputFormatters: formatters,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
    );
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? context.sim.common_requiredFieldError : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final digits = [FilteringTextInputFormatter.digitsOnly];
    final s = context.sim;

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(_isEdit ? s.patientForm_editTitle : s.patientForm_newTitle)),
          if (!_isEdit)
            TextButton.icon(
            onPressed: _busy ? null : _fillSample,
            icon: const Icon(Icons.auto_fix_high, size: 18),
            label: Text(s.patientForm_fillSampleButton),
          ),
        ],
      ),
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
                Row(
                  spacing: 12,
                  children: [
                    Expanded(child: _field(_name, s.patientForm_nameLabel, validator: _required)),
                    Expanded(child: _field(_surname, s.patientForm_surnameLabel, validator: _required)),
                  ],
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: _field(
                        _tcNo,
                        s.patientForm_tcNoLabel,
                        formatters: [...digits, LengthLimitingTextInputFormatter(11)],
                        validator: (v) {
                          final tc = v?.trim() ?? '';
                          if (tc.isEmpty) return s.common_requiredFieldError;
                          return isValidTcNo(tc) ? null : s.patientForm_invalidTcNoError;
                        },
                      ),
                    ),
                    Expanded(child: _field(_protocolNo, s.patient_protocolNoLabel, formatters: digits)),
                  ],
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickBirthDate,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: s.patient_birthDateLabel,
                            border: const OutlineInputBorder(),
                            isDense: true,
                            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                          ),
                          child: Text(formatDate(_birthDate)),
                        ),
                      ),
                    ),
                    Expanded(
                      child: DropdownButtonFormField<Gender>(
                        initialValue: _gender,
                        // Tema varsayılanı titleMedium (kalın); normal punto.
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          labelText: s.patient_genderLabel,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          for (final g in Gender.values) DropdownMenuItem(value: g, child: Text(genderLabel(s, g))),
                        ],
                        onChanged: (g) => setState(() => _gender = g ?? Gender.unknown),
                      ),
                    ),
                    Expanded(child: _field(_weight, s.patientForm_weightKgLabel, formatters: digits)),
                  ],
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(child: _field(_mother, s.patient_motherNameLabel)),
                    Expanded(child: _field(_father, s.patient_fatherNameLabel)),
                    Expanded(child: _field(_phone, s.patient_phoneLabel, formatters: digits)),
                  ],
                ),
                _field(_address, s.patient_addressLabel),
                _field(_description, s.common_descriptionLabel, maxLines: 2),
                if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: Text(s.common_cancelButton)),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(s.common_saveButton),
        ),
      ],
    );
  }
}
