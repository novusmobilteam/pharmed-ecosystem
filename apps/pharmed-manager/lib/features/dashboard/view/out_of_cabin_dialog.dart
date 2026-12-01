import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../notifier/out_of_cabin_alert_notifier.dart';

// [SWREQ-MGR-DASH-004] [IEC 62304 §5.5]
// Kabin dışı malzemeler listesi (#315) — app bar uyarı butonundan açılır.
// Sınıf: Class B

/// Liste diyaloğu — açılırken veri tazelenir; istasyon adı her satırda.
Future<void> showOutOfCabinDialog(BuildContext context) {
  final notifier = context.read<OutOfCabinAlertNotifier>();
  notifier.load();
  return showMedDialog<void>(
    context: context,
    builder: (_) => ChangeNotifierProvider.value(value: notifier, child: const _OutOfCabinDialog()),
  );
}

class _OutOfCabinDialog extends StatelessWidget {
  const _OutOfCabinDialog();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<OutOfCabinAlertNotifier>();
    final items = [...notifier.items]
      ..sort((a, b) {
        final byStation = (a.stationName ?? '').compareTo(b.stationName ?? '');
        if (byStation != 0) return byStation;
        return (b.orderDate ?? DateTime(0)).compareTo(a.orderDate ?? DateTime(0));
      });

    return MedDialog(
      title: context.l10n.dashboard_orderedNotLoadedAlertDialogTitle,
      subtitle: context.l10n.dashboard_orderedNotLoadedAlertDialogSubtitle,
      icon: PhosphorIcons.package(),
      width: 820,
      child: notifier.isLoading && items.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator.adaptive()),
            )
          : items.isEmpty
          ? EmptyStateWidget(
              icon: PhosphorIcons.checkCircle(),
              title: context.l10n.dashboard_orderedNotLoadedAlertEmptyTitle,
            )
          : ListView.separated(
              shrinkWrap: true,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.md),
              itemBuilder: (context, i) => _OutOfCabinRow(item: items[i]),
            ),
    );
  }
}

class _OutOfCabinRow extends StatelessWidget {
  const _OutOfCabinRow({required this.item});

  final OrderedNotLoadedMaterial item;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (item.patientFullName != null) item.patientFullName!,
      if (item.protocolNo != null) item.protocolNo!,
      if (item.quantity != null) item.medicine?.backendQuantityLabel(item.quantity) ?? item.quantity.formatFractional,
      if (item.orderDate != null) item.orderDate!.formattedDateTime,
    ];

    return Container(
      padding: MedSpacing.insetLg,
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: MedRadius.mdAll,
        border: Border.all(color: MedColors.border2),
      ),
      child: Row(
        spacing: MedSpacing.lg,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: MedSpacing.xs,
              children: [
                Text(
                  item.materialName ?? item.medicine?.name ?? '—',
                  style: MedTextStyles.titleSm(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (details.isNotEmpty)
                  Text(
                    details.join('  ·  '),
                    style: MedTextStyles.bodySm(color: MedColors.text3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          if (item.serviceName != null)
            MedChip(
              label: item.serviceName!,
              style: MedChipStyle.warning,
              shape: MedChipShape.pill,
              size: MedChipSize.sm,
              showBorder: false,
              mono: false,
            ),
          if (item.stationName != null)
            MedChip(
              label: item.stationName!,
              icon: PhosphorIcons.buildings(),
              style: MedChipStyle.info,
              shape: MedChipShape.pill,
              size: MedChipSize.sm,
              showBorder: false,
              mono: false,
            ),
        ],
      ),
    );
  }
}
