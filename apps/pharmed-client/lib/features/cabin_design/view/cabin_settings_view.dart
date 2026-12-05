part of 'cabin_design_dialog.dart';

class CabinSettingsView extends StatelessWidget {
  const CabinSettingsView({super.key, required this.notifier});

  final CabinDesignNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final cabin = notifier.selectedCabin;
    if (cabin == null) return const SizedBox.shrink();

    final group = notifier.selectedGroup;
    final mobileIndex = notifier.selectedMobileIndex;

    return Container(
      padding: MedSpacing.insetXl * 2,
      alignment: Alignment.topCenter,
      color: MedColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Serum seçiliyken de gösterilir: serum kabininin tek çekmecesi serum
          // olduğu için aksi halde kabin bilgileri hiç görünmüyordu (#170).
          _BasicSettingsPanel(notifier: notifier, cabin: cabin),
          // [#408, #410] Mobil kabin: çekmece sayısı + seçili çekmece düzeni.
          if (notifier.isMobile)
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MobileDrawerCountSection(notifier: notifier),
                    const SizedBox(height: MedSpacing.xl),
                    if (mobileIndex == null || mobileIndex >= notifier.mobileDrawerCount)
                      Text(
                        context.l10n.cabinDesign_noSelectionHint,
                        style: MedTextStyles.bodySm(color: MedColors.text4),
                      )
                    else
                      _MobileDrawerDetailPanel(index: mobileIndex, notifier: notifier),
                  ],
                ),
              ),
            )
          else
            switch (group) {
              null => Text(
                context.l10n.cabinDesign_noSelectionHint,
                style: MedTextStyles.bodySm(color: MedColors.text4),
              ),
              // Serum paneli kendi Expanded + scroll'unu yönetir.
              final g when g.isSerum => _SerumManualLayoutPanel(group: g, notifier: notifier),
              final g => Expanded(
                child: SingleChildScrollView(
                  child: _DrawerDetailPanel(group: g, cabin: cabin, notifier: notifier),
                ),
              ),
            },
        ],
      ),
    );
  }
}
