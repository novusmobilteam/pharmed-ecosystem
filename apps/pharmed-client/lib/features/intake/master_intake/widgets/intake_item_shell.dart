// [SWREQ-CLI-INTAKE-UI-001] [IEC 62304 §5.5]
// İlaç Alım kalem kartının ortak kabuğu (Claude Design M10): seçilince açık
// mavi zemin + mavi çerçeve; işaret kutusu, ilaç adı + bayrak rozetleri, alt
// satır (doz · doktor · saat), sağda miktar; altta tam genişlik durum şeridi
// (şahit, stok yok, yönlendirme…). Seçilemeyen kalem soluk.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class IntakeItemShell extends StatelessWidget {
  const IntakeItemShell({
    super.key,
    required this.title,
    required this.isSelected,
    required this.isEnabled,
    this.onToggle,
    this.flags = const [],
    this.subtitle,
    this.trailing,
    this.status,
    this.below,
  });

  final String title;
  final bool isSelected;

  /// false → başlık kısmı soluk, dokunma kapalı (stok yok, kilitli…).
  final bool isEnabled;
  final VoidCallback? onToggle;

  /// Başlığın yanındaki küçük rozetler ("İlk Doz Acil", "Gerektiğinde"…).
  final List<Widget> flags;
  final String? subtitle;

  /// Sağdaki miktar seçici.
  final Widget? trailing;

  /// Kartın altındaki tam genişlik durum şeridi — [IntakeStatusStrip].
  final Widget? status;

  /// Şeridin altındaki ek bölüm (muadil / diğer istasyon seçenekleri).
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final head = Row(
      spacing: 14,
      children: [
        MedCheckbox(
          value: isSelected,
          onChanged: isEnabled && onToggle != null ? (_) => onToggle!() : null,
          size: MedCheckboxSize.md,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                  ...flags,
                ],
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );

    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isEnabled ? onToggle : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Opacity(opacity: isEnabled ? 1 : 0.6, child: head),
              if (status != null) ...[const SizedBox(height: 10), status!],
              ?below,
            ],
          ),
        ),
      ),
    );
  }
}

/// Başlık yanındaki küçük renkli rozet.
class IntakeFlag extends StatelessWidget {
  const IntakeFlag({super.key, required this.label, required this.tone});

  final String label;
  final MedTone tone;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(6)),
      child: Text(
        label,
        style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, fontWeight: FontWeight.w600, color: c.foreground),
      ),
    );
  }
}

/// Kartın altındaki durum şeridi: ikon + metin, sağda isteğe bağlı eylem.
class IntakeStatusStrip extends StatelessWidget {
  const IntakeStatusStrip({super.key, required this.icon, required this.text, required this.tone, this.action});

  final IconData icon;
  final String text;

  /// neutral → gri (kilitli/yönlendirilmiş), diğerleri anlamsal renk.
  final MedTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    final bg = tone == MedTone.neutral ? MedColors.surface2 : c.background;
    final fg = tone == MedTone.neutral ? MedColors.text2 : c.foreground;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        spacing: 10,
        children: [
          Icon(icon, size: 18, color: fg),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: 14, fontWeight: FontWeight.w500, color: fg),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
