part of 'drug_activity_screen.dart';

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({super.key, required this.item, required this.onClose});

  final PrescriptionItemMovement item;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rx = item.prescriptionItem;
    final patient = rx?.prescription?.hospitalization?.patient?.fullName;
    final meta = _patientMeta(item);

    return MedDetailPanel(
      badge: MedTableCell.badge(item.type.label(context), tone: item.type.tone),
      title: rx?.medicine?.name ?? '—',
      subtitle: [if (patient != null) patient, if (meta != null) meta].join(' · '),
      onClose: onClose,
      children: [
        Column(
          children: [
            MedDetailRow(label: l10n.drugActivity_detail_date, value: item.createdAt.formattedDateTime, mono: true),
            MedDetailRow(label: l10n.drugActivity_detail_dose, value: _dose(item)),
            MedDetailRow(label: l10n.drugActivity_detail_orderTime, value: rx?.time.formattedTime, mono: true),
            MedDetailRow(label: l10n.drugActivity_detail_doctor, value: rx?.doctor?.fullName),
            MedDetailRow(label: l10n.drugActivity_detail_service, value: rx?.inpatientService?.name),
            MedDetailRow(label: l10n.drugActivity_detail_performedBy, value: item.actorName),
            if (item.returnRequestUserName != null)
              MedDetailRow(label: l10n.drugActivity_detail_returnRequestedBy, value: item.returnRequestUserName),
            if (item.returnApprovalUserName != null)
              MedDetailRow(label: l10n.drugActivity_detail_returnApprovedBy, value: item.returnApprovalUserName),
          ],
        ),
      ],
    );
  }
}
