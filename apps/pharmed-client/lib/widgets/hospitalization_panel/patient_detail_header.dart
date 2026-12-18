// [SWREQ-CLI-RX-001] [IEC 62304 §5.5]
// Hasta bilgi ekranlarının (İstem İncele, Uygulanmamış Reçeteler, Günlük İş
// Listesi) sağ içerik başlığı (Claude Design C07): baş harf rozeti, hasta adı
// ve "protokol · oda · yatak · servis · doktor" satırı.
// Sınıf: Class A (yalnızca gösterim)

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class PatientDetailHeader extends StatelessWidget {
  const PatientDetailHeader({
    super.key,
    required this.hospitalization,
    this.margin = const EdgeInsets.fromLTRB(22, 20, 22, 6),
  });

  final Hospitalization? hospitalization;

  /// Kartın panel kenarlarına uzaklığı; panel kendi iç boşluğunu veriyorsa zero.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final h = hospitalization;
    final name = h?.patient?.fullName ?? '—';
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final room = h?.bed?.room?.name;
    final bed = h?.bed?.name;
    final meta = [
      h?.patient?.protocolNo,
      if (room != null && room.isNotEmpty) context.l10n.patientCard_room(room),
      if (bed != null && bed.isNotEmpty) context.l10n.patientCard_bed(bed),
      h?.physicalService?.name,
      if (h?.doctor?.name != null) h!.doctor!.fullName,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    // C07: açık gri yüzeyli, yuvarlak köşeli hasta kartı.
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MedColors.border2),
      ),
      child: Row(
        spacing: 14,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: MedColors.blueLight, shape: BoxShape.circle),
            child: Text(
              initials,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: MedColors.blueText,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
