part of 'patient_selection_panel.dart';

class PatientSelectionFilterDialog extends StatefulWidget {
  const PatientSelectionFilterDialog({super.key, required this.fields});

  final List<FilterField> fields;

  @override
  State<PatientSelectionFilterDialog> createState() => PatientSelectionFilterDialogState();
}

class PatientSelectionFilterDialogState extends State<PatientSelectionFilterDialog> {
  late final Map<String, dynamic> _values = {for (final f in widget.fields) f.key: f.initialValue};

  // Yeni tasarım dialog kabuğu (MedAlertDialog): ikon, başlık, alanlar;
  // altta "Vazgeç" + "Kaydet".
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MedAlertDialog(
      icon: PhosphorIcons.funnel(),
      tone: MedTone.info,
      title: l10n.patientListPanel_filter_dialogTitle,
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 440),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final field in widget.fields) ...[
                if (field.label != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: MedSpacing.sm),
                    child: Text(
                      field.label!,
                      style: MedTextStyles.bodySm(color: MedColors.text2, weight: FontWeight.w600),
                    ),
                  ),
                field.buildInput(context, _values[field.key], (v) => setState(() => _values[field.key] = v)),
                const SizedBox(height: MedSpacing.lg),
              ],
            ],
          ),
        ),
      ),
      cancelLabel: l10n.common_dismissButton,
      confirmLabel: l10n.common_saveButton,
      confirmIcon: Icon(PhosphorIcons.check()),
      onConfirm: () => Navigator.of(context).pop(_values),
    );
  }
}
