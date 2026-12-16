// [SWREQ-CLI-SET-001] [IEC 62304 §5.5]
// Ayarlar bölümlerinin ortak öğeleri (Claude Design C03/C04): bölüm başlığı
// (başlık · açıklama · sağda durum), küçük grup etiketi, bildirim bandı ve
// seçenek kutusu. Görünüm, Şifre, Parmak izi, Yazıcı ve Debug aynı dili
// kullanır.
// Sınıf: Class A (yalnızca gösterim)

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Bölüm başlığı: büyük başlık, altında açıklama; sağda isteğe bağlı durum.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({super.key, required this.title, this.description, this.trailing});

  final String title;
  final String? description;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (description != null)
                Text(
                  description!,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, height: 1.45, color: MedColors.text2),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 16), trailing!],
      ],
    );
  }
}

/// Küçük büyük-harf grup etiketi ("BAĞLANTI TÜRÜ").
class SettingsGroupLabel extends StatelessWidget {
  const SettingsGroupLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: MedColors.text3,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Nokta + etiketli durum hapı ("Kaydedilmedi", "Kaydedildi").
class SettingsStatusPill extends StatelessWidget {
  const SettingsStatusPill({super.key, required this.label, required this.tone});

  final String label;
  final MedTone tone;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: c.foreground, shape: BoxShape.circle),
          ),
          Text(
            label,
            style: TextStyle(fontFamily: MedFonts.sans, fontSize: 14, fontWeight: FontWeight.w600, color: c.foreground),
          ),
        ],
      ),
    );
  }
}

/// Bölüm içi bildirim bandı (başarı / hata / uyarı / bilgi). [detail]
/// ikinci satır; ör. "Form yeniden düzenlenince bu bildirim kalkar."
class SettingsNotice extends StatelessWidget {
  const SettingsNotice({super.key, required this.tone, required this.title, this.detail});

  final MedTone tone;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    final icon = switch (tone) {
      MedTone.success => PhosphorIcons.checkCircle(),
      MedTone.error => PhosphorIcons.warningCircle(),
      MedTone.warning => PhosphorIcons.warning(),
      _ => PhosphorIcons.info(),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: detail == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Icon(icon, size: 24, color: c.foreground),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                if (detail != null)
                  Text(detail!, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seçilebilir büyük kutu (dil, test kabini tipi, bağlı yazıcı): radyo
/// daire · başlık · alt satır · sağda rozet. Seçiliyken mavi zemin ve kenar.
class SettingsChoiceTile extends StatelessWidget {
  const SettingsChoiceTile({
    super.key,
    required this.title,
    required this.selected,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? MedColors.blue : MedColors.border, width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              spacing: 14,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: MedColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: selected ? MedColors.blue : MedColors.text4, width: 2),
                  ),
                  child: selected
                      ? Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(color: MedColors.blue, shape: BoxShape.circle),
                        )
                      : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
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
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
