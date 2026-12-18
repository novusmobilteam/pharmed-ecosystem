// [SWREQ-UI-CAB-007]
// Mobil kabin işlemleri ekranının sol paneli.
// MobileSlotVisual listesini tıklanabilir çekmece kartları olarak gösterir.
//
// Sınıf: Class B

part of 'overview_panel.dart';

class MobileCabinOverviewPanel extends StatelessWidget {
  const MobileCabinOverviewPanel({
    super.key,
    required this.slots,
    required this.mode,
    required this.onSlotTap,
    this.selectedSlotId,
    this.title,
    this.subtitleOf,
  });

  final List<MobileSlotVisual> slots;
  final CabinOperationMode mode;
  final void Function(MobileSlotVisual slot) onSlotTap;
  final int? selectedSlotId;

  /// Kart başlığı — verilmezse "Mobil kabin".
  final String? title;

  /// Çekmece kartının alt satırı — verilmezse göz sayısı ("4 göz").
  final String? Function(MobileSlotVisual slot)? subtitleOf;

  // Claude Design B01: beyaz kart, başlık + çekmece sayısı, gri kuyu
  // içinde çekmece kartları (sol vurgu çubuğu, Ç-kodu, alt satır).
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title ?? l10n.mobileCabin_title,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          Text(
            l10n.mobileCabin_drawerCount('${slots.length}'),
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFDCE3EE),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFC9D3E2)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  // Çekmeceler kuyuyu doldurur; çok çekmecede en az 72 px.
                  final fit = slots.isEmpty
                      ? 0.0
                      : (constraints.maxHeight - gap * (slots.length - 1)) / slots.length;
                  final height = fit.clamp(72.0, 120.0);
                  return ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: slots.length,
                    separatorBuilder: (_, _) => const SizedBox(height: gap),
                    itemBuilder: (context, i) {
                      final slot = slots[i];
                      return SizedBox(
                        height: height,
                        child: _MobileSlotItem(
                          code: l10n.mobileCabin_drawerCode('${i + 1}'),
                          subtitle: subtitleOf?.call(slot) ?? l10n.mobileCabin_cellCount('${slot.totalCells}'),
                          slot: slot,
                          isSelected: slot.slotId == selectedSlotId,
                          onTap: () => onSlotTap(slot),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileSlotItem extends StatelessWidget {
  const _MobileSlotItem({
    required this.code,
    required this.subtitle,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  final String code;
  final String subtitle;
  final MobileSlotVisual slot;
  final bool isSelected;
  final VoidCallback onTap;

  bool get _hasFault => slot.workingStatus != null && slot.workingStatus != CabinWorkingStatus.working;
  bool get _isMaintenance => slot.workingStatus == CabinWorkingStatus.maintenance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final faultColor = _isMaintenance ? MedColors.amber : MedColors.red;
    final accent = isSelected ? MedColors.blue : (_hasFault ? faultColor : MedColors.text4);

    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface2,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          // Kenarlık önde çizilir: seçimde kalınlaşınca içerik kaymaz.
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? MedColors.blue : (_hasFault ? faultColor : MedColors.border),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      code,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? MedColors.blue : MedColors.text,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text2),
                    ),
                  ],
                ),
              ),
              if (_hasFault)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _isMaintenance ? MedColors.amberLight : MedColors.redLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _isMaintenance ? l10n.mobileCabin_drawerMaintenance : l10n.mobileCabin_drawerFaulty,
                    style: TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _isMaintenance ? MedColors.amberText : MedColors.red,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
