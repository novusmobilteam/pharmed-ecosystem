// [SWREQ-UI-CABINEXEC-001]
// Kabin işlem ekranlarının (dolum listesi, dolum, sayım) sağ panel iskeleti:
// üstte ilaç başlığı, ortada işleme özgü gövde, altta sabit footer.
// Ekrana göre değişen her şey parametreyle gelir; iskelet ve butonlar sabit.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Header, body ve footer'ı standart aralıkla dizer.
class CabinExecutionPanel extends StatelessWidget {
  const CabinExecutionPanel({super.key, required this.header, required this.body, required this.footer});

  final CabinExecutionHeader header;
  final Widget body;
  final CabinExecutionFooter footer;

  @override
  Widget build(BuildContext context) {
    // M04: tek beyaz kart — başlık, gövde, ayraç + alt çubuk.
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 16),
          Expanded(child: CabinExecutionBody(child: body)),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 16),
          footer,
        ],
      ),
    );
  }
}

/// Başlıkta gösterilecek tek bir etiket/değer çifti.
class CabinExecutionInfoValue {
  const CabinExecutionInfoValue({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;

  /// Verilirse değer bu renkte ve bold çizilir (örn. dolum durumu rengi).
  final Color? valueColor;
}

class CabinExecutionHeader extends StatelessWidget {
  const CabinExecutionHeader({super.key, this.medicine, this.values = const [], this.trailing, this.code});

  final Medicine? medicine;

  /// Göz kodu ("Ç2 · G1") — mavi rozet olarak adın solunda.
  final String? code;

  /// İşleme özgü bilgiler — dolumda hedef/doldurulan, sayımda mevcut miktar vb.
  /// Boş liste geçilebilir (örn. miktarı gösterilmeyen sayım tipleri).
  final List<CabinExecutionInfoValue> values;

  /// En sağda opsiyonel ek (örn. durum badge'i).
  final Widget? trailing;

  // M04: [Ç2 · B1] İlaç adı, altında bilgi kutucukları.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 14,
          children: [
            if (code != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  code!,
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 16, color: Colors.white),
                ),
              ),
            if (medicine != null)
              Expanded(
                child: Text(
                  medicine!.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
              ),
            ?trailing,
          ],
        ),
        if (values.isNotEmpty || medicine != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (medicine != null)
                _InfoValueView(
                  value: CabinExecutionInfoValue(label: context.l10n.cabinExecution_unitLabel, value: medicine!.pieceUnitLabel),
                ),
              for (final v in values) _InfoValueView(value: v),
            ],
          ),
        ],
      ],
    );
  }
}

class _InfoValueView extends StatelessWidget {
  const _InfoValueView({required this.value});

  final CabinExecutionInfoValue value;

  @override
  Widget build(BuildContext context) {
    final color = value.valueColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(value.label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2)),
          Text(
            value.value,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color ?? MedColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gövde — içerik (birim doz tablosu, kübik kart) ekrandan gelir. Çerçeveyi
/// panel kartı verir (M04).
class CabinExecutionBody extends StatelessWidget {
  const CabinExecutionBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(width: double.infinity, child: child);
}

class CabinExecutionFooter extends StatelessWidget {
  const CabinExecutionFooter({
    super.key,
    required this.currentDrawer,
    required this.totalDrawers,
    this.onStop,
    this.onConfirm,
    this.isSaving = false,
  });

  /// Kaçıncı çekmecede olunduğu (1'den başlar) ve toplam çekmece sayısı.
  final int currentDrawer;
  final int totalDrawers;

  /// Onay dialog'undan SONRA çağrılır. null → durdurma pasif.
  final Future<void> Function()? onStop;

  /// null → onay pasif (çekmece açık değil, geçersiz giriş vb.).
  final VoidCallback? onConfirm;

  final bool isSaving;

  bool get _isLastDrawer => currentDrawer >= totalDrawers;

  // M04: solda "Çekmece x/y" + ilerleme çubuğu, sağda Durdur ve Tamamla.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = totalDrawers == 0 ? 0.0 : ((currentDrawer - 1) / totalDrawers).clamp(0.0, 1.0);
    return Row(
      spacing: 12.0,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                l10n.cabinExecution_queueProgress(currentDrawer, totalDrawers),
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Stack(
                  children: [
                    Container(height: 8, color: MedColors.surface3),
                    FractionallySizedBox(
                      widthFactor: (progress + (totalDrawers == 0 ? 0 : 1 / totalDrawers)).clamp(0.0, 1.0),
                      child: Container(height: 8, color: MedColors.blue.withValues(alpha: 0.45)),
                    ),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(height: 8, color: MedColors.green),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        MedButton(
          label: l10n.cabinExecution_stopButton,
          variant: MedButtonVariant.secondary,
          size: MedButtonSize.lg,
          prefixIcon: Icon(PhosphorIcons.stopCircle(), color: MedColors.red),
          onPressed: onStop == null || isSaving ? null : () => _confirmStop(context),
        ),
        MedButton(
          label: _isLastDrawer ? l10n.cabinExecution_saveAndFinishButton : l10n.cabinExecution_saveAndNextButton,
          prefixIcon: Icon(PhosphorIcons.check()),
          size: MedButtonSize.lg,
          isLoading: isSaving,
          onPressed: isSaving ? null : onConfirm,
        ),
      ],
    );
  }

  Future<void> _confirmStop(BuildContext context) async {
    MessageUtils.showConfirmDialog(
      context: context,
      onConfirm: () => onStop?.call(),
      action: ConfirmAction.delete,
      customTitle: context.l10n.cabinExecution_stopConfirmTitle,
      customMessage: context.l10n.cabinExecution_stopConfirmMessage,
      iconData: PhosphorIcons.stopCircle(),
      tone: MedTone.error,
      confirmIcon: PhosphorIcons.stopCircle(),
      confirmButtonText: context.l10n.cabinExecution_stopButton,
    );
  }
}
