// lib/features/cabin/presentation/widgets/fault_panel.dart
//
// [SWREQ-UI-CAB-006]
// Arıza bildirimi sağ panel içeriği.
//
// [OperationPanelBase] iskeletine yerleştirilir.
// Göz seçilmeden önce placeholder gösterir.
// Göz seçilince:
//   - Aktif arıza yoksa → yeni kayıt modu
//       Segmented button (Arıza / Bakım)
//       Açıklama alanı
//       "Arıza Bildir" butonu
//   - Aktif arıza varsa → sonlandır modu
//       Aktif kayıt bilgisi (amber banner)
//       Açıklama alanı (opsiyonel not)
//       "Kaydı Sonlandır" butonu
//   - Her iki modda da arıza geçmişi listelenir
//
// Sınıf: Class B

part of 'fault_view.dart';

class FaultPanel extends StatelessWidget {
  const FaultPanel({
    super.key,
    required this.isSaving,
    required this.descriptionController,
    required this.onStatusChanged,
    required this.onSubmit,
    this.panelState,
    this.header,
  });

  /// Seçili çekmeceyi gösteren başlık (B10: "Ç4  Çekmece 4 · 2 göz").
  final Widget? header;

  final bool isSaving;
  final FaultPanelState? panelState;
  final TextEditingController descriptionController;
  final ValueChanged<int> onStatusChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    if (isSaving) return const _SavingContent();
    final s = panelState;
    if (s == null) return const _PlaceholderContent();
    return _CellSelectedContent(
      header: header,
      state: s,
      descriptionController: descriptionController,
      onStatusChanged: onStatusChanged,
      onSubmit: onSubmit,
    );
  }
}

class _PlaceholderContent extends StatelessWidget {
  const _PlaceholderContent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: MedColors.surface3,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MedColors.border, width: 1.5),
            ),
            child: Icon(Icons.touch_app_rounded, size: 22, color: MedColors.text4),
          ),
          const SizedBox(height: 12),
          Text(
            context.l10n.common_selectCellTitle,
            style: MedTextStyles.bodySm(color: MedColors.text3, weight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.fault_selectCellPlaceholder,
            style: MedTextStyles.bodySm(color: MedColors.text4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SavingContent extends StatelessWidget {
  const _SavingContent();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

// Claude Design B10 / M15: aktif kayıt bandı ya da yeni kayıt türü,
// açıklama, geçmiş; yeni kayıtta altta "Kayıt Oluştur". Bant, tür seçici ve
// geçmiş master arıza ekranıyla ortak (aynı library'nin parçaları).
class _CellSelectedContent extends StatelessWidget {
  const _CellSelectedContent({
    required this.state,
    required this.descriptionController,
    required this.onStatusChanged,
    required this.onSubmit,
    this.header,
  });

  final FaultPanelState state;
  final TextEditingController descriptionController;
  final ValueChanged<int> onStatusChanged;
  final VoidCallback onSubmit;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              if (header != null) ...[header!, const SizedBox(height: 16)],
              if (!s.isNewRecord) ...[
                _ActiveRecordBanner(fault: s.activeFault!, onClose: s.canSubmit ? onSubmit : null),
                const SizedBox(height: 16),
              ] else ...[
                _eyebrow(l10n.fault_newRecordEyebrow),
                const SizedBox(height: 8),
                _RecordTypeSelector(selectedStatus: s.selectedStatus, onChanged: onStatusChanged),
                const SizedBox(height: 16),
              ],
              Text(
                l10n.fault_descriptionSectionLabel,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                minLines: 3,
                maxLines: 4,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text),
                decoration: InputDecoration(
                  hintText: l10n.fault_descriptionHint,
                  hintStyle: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text4),
                  filled: true,
                  fillColor: MedColors.surface2,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MedColors.border, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MedColors.border, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MedColors.blue, width: 1.5),
                  ),
                ),
              ),
              if (s.faultHistory.isNotEmpty) ...[
                const SizedBox(height: 20),
                _eyebrow(l10n.fault_historyEyebrow),
                const SizedBox(height: 8),
                _History(history: s.faultHistory),
              ],
            ],
          ),
        ),
        if (s.isNewRecord) ...[
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: MedButton(
              label: l10n.fault_createRecordButton,
              size: MedButtonSize.lg,
              variant: s.selectedStatus == CabinWorkingStatus.maintenance
                  ? MedButtonVariant.primary
                  : MedButtonVariant.danger,
              onPressed: s.canSubmit ? onSubmit : null,
            ),
          ),
        ],
      ],
    );
  }
}

