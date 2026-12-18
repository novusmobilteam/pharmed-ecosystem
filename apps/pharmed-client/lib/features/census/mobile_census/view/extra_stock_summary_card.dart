part of 'mobile_census_dialog.dart';

class _ExtraStockSummaryCard extends StatelessWidget {
  const _ExtraStockSummaryCard({required this.extraStocks, required this.onRemove});

  final List<CensusExtraStock> extraStocks;
  final ValueChanged<String> onRemove; // localId

  @override
  Widget build(BuildContext context) {
    if (extraStocks.isEmpty) return const SizedBox.shrink();

    // B06 sayım özeti: fazla stok satırları + mavi bilgi notu.
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...extraStocks.map((stock) => _ExtraStockRow(stock: stock, onRemove: () => onRemove(stock.localId))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(10)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(PhosphorIcons.info(), size: 20, color: MedColors.blue),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.census_extraStockSummaryMessage,
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      Text(
                        l10n.census_extraStockFailureNote,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExtraStockRow extends StatelessWidget {
  const _ExtraStockRow({required this.stock, required this.onRemove});

  final CensusExtraStock stock;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: MedColors.surface2, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${stock.medicine.name ?? '—'} · ${stock.quantity.formatFractional} ${stock.medicine.operationUnitLocalized(context)}',
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: onRemove,
              borderRadius: MedRadius.smAll,
              child: Padding(
                padding: const EdgeInsets.all(MedSpacing.xs),
                child: Icon(PhosphorIcons.xCircle(), size: 18, color: MedColors.text3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
