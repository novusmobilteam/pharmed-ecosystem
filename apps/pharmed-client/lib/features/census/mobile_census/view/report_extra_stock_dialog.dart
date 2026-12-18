part of 'mobile_census_panel.dart';

class ReportExtraStockDialog extends ConsumerStatefulWidget {
  const ReportExtraStockDialog({super.key});

  static Future<({Medicine medicine, double quantity})?> show(BuildContext context) {
    return showDialog<({Medicine medicine, double quantity})>(
      context: context,
      builder: (_) => const ReportExtraStockDialog(),
    );
  }

  @override
  ConsumerState<ReportExtraStockDialog> createState() => _ReportExtraStockDialogState();
}

class _ReportExtraStockDialogState extends ConsumerState<ReportExtraStockDialog> {
  Medicine? _selected;
  double _quantity = 1;
  bool get _canSubmit => _selected != null && _quantity > 0;

  // Claude Design B06 "Fazla Stok Bildir": ikon, başlık, açıklama, ilaç
  // arama, fazla adet; Vazgeç + Listeye ekle.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MedAlertDialog(
      tone: MedTone.info,
      icon: PhosphorIcons.tray(),
      title: l10n.census_extraStockDialogTitle,
      message: l10n.census_extraStockDialogMessage,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          MedSelectionField<Medicine>(
            label: l10n.assignment_drugSectionLabel,
            dataSource: (skip, take, query) => ref
                .read(getMedicinesUseCaseProvider)
                .call(PagedQueryParams(skip: skip, take: take, searchQuery: query)),
            labelBuilder: (m) => m.name ?? '—',
            onSelected: (m) => setState(() => _selected = m),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                l10n.census_extraStockAmountLabel,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text2,
                ),
              ),
              SizedBox(
                width: 200,
                child: MedDoseStepper(
                  type: DoseStepperType.compact,
                  value: _quantity,
                  min: 1,
                  max: 999,
                  step: 1,
                  onChanged: (v) => setState(() => _quantity = v),
                  unit: l10n.census_extraStockQuantityLabel,
                ),
              ),
            ],
          ),
        ],
      ),
      cancelLabel: l10n.common_dismissButton,
      onCancel: () => Navigator.of(context).pop(),
      confirmLabel: l10n.census_extraStockAddToList,
      confirmIcon: Icon(PhosphorIcons.plus()),
      onConfirm: _canSubmit ? () => Navigator.of(context).pop((medicine: _selected!, quantity: _quantity)) : null,
    );
  }
}
