import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Bir [Hospitalization] kaydını liste satırı olarak gösteren genel
/// amaçlı widget.
///
/// Hasta adı, avatar monogramı, servis, oda ve yatak bilgisini bir arada
/// sunar. Seçili / yükleniyor durumlarını destekler; dokunma davranışı
/// tamamen çağırana bırakılır.
///
/// ## Aksiyon Buton Kullanımı
///
/// Sağ uca üç farklı yöntemle aksiyon eklenebilir:
/// - `onAdd`      → yeşil `+` butonu (henüz eklenmemiş hasta)
/// - `onRemove`   → nötr `—` butonu (eklenmiş hastayı çıkar)
/// - `showCheckmark` → yeşil ✓ ikonu
/// - `trailing`   → tamamen özel widget
///
/// Öncelik: `trailing` > `onAdd`/`onRemove` > `showCheckmark` > `showChevron`
class PatientSelectionCard extends StatelessWidget {
  const PatientSelectionCard({
    super.key,
    required this.hospitalization,
    required this.onTap,
    this.isSelected = false,
    this.isLoading = false,
    this.trailing,
    this.showChevron = false,
    this.showCheckmark = false,
    this.onAdd,
    this.onRemove,
    this.isRedirected = false,
  });

  final Hospitalization hospitalization;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isLoading;
  final Widget? trailing;
  final bool showChevron;
  final bool showCheckmark;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final bool isRedirected;

  Widget? get _resolvedTrailing {
    // 1. Özel trailing her şeyin önünde gelir
    if (trailing != null) return trailing;

    // 2. Yüklenme spinner'ı
    if (isLoading) {
      return const MedLoadingIndicator();
    }

    // 3. + butonu (yeşil)
    if (onAdd != null) {
      return MedRectangleIconButton(
        iconData: Icons.add_rounded,
        color: MedColors.greenLight,
        iconColor: MedColors.green,
        borderColor: MedColors.green.withValues(alpha: 0.3),
        size: MedSpacing.touchTarget, // 44
        iconSize: 20,
        onPressed: onAdd,
      );
    }

    // 4. — butonu
    // NOT: Belge "kırmızı — butonu" diyor ama orijinal kod NÖTR (gri) idi
    // (color: text3, bg: surface). Mevcut davranış korundu. Kırmızı istenirse
    // color: MedColors.redLight, iconColor: MedColors.red yapılmalı.
    if (onRemove != null) {
      return MedRectangleIconButton(
        iconData: Icons.remove_rounded,
        color: MedColors.surface,
        iconColor: MedColors.text3,
        borderColor: MedColors.text3,
        size: MedSpacing.touchTarget,
        iconSize: 20,
        onPressed: onRemove,
      );
    }

    // 5. Checkmark ikonu
    if (showCheckmark) {
      return Icon(Icons.check_rounded, color: MedColors.green, size: 22);
    }

    // 6. Şevron
    if (showChevron) {
      return Icon(Icons.chevron_right_rounded, color: MedColors.text3, size: 20);
    }

    return null;
  }

  /// C07/C21 hasta satırı: baş harf rozeti · ad · "protokol · oda · yatak"
  /// (+ servis) · sağda eylem. Seçiliyken mavi zemin ve kalın mavi kenar.
  @override
  Widget build(BuildContext context) {
    final patient = hospitalization.patient;
    final bed = hospitalization.bed;
    final room = bed?.room?.name;
    final service = hospitalization.physicalService?.name;
    final name = patient?.fullName ?? '—';
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final meta = [
      patient?.protocolNo,
      if (room != null && room.isNotEmpty) context.l10n.patientCard_room(room),
      if (bed?.name case final b? when b.isNotEmpty) context.l10n.patientCard_bed(b),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final trailing = _resolvedTrailing;

    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 76),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? MedColors.surface : MedColors.blueLight,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: MedColors.blueText,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 2,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? MedColors.blueText : MedColors.text,
                        ),
                      ),
                      if (meta.isNotEmpty)
                        Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                        ),
                      if ((service != null && service.isNotEmpty) || isRedirected)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (service != null && service.isNotEmpty) _Tag(label: service, tone: MedTone.info),
                              if (isRedirected) _Tag(label: context.l10n.intake_status_redirected, tone: MedTone.success),
                            ],
                          ),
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

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.tone});

  final String label;
  final MedTone tone;

  @override
  Widget build(BuildContext context) {
    final c = MedSemanticColors.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(10)),
      child: Text(
        label,
        style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, fontWeight: FontWeight.w600, color: c.foreground),
      ),
    );
  }
}
