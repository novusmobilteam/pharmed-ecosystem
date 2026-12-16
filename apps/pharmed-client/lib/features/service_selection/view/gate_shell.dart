// [SWREQ-CORE-AUTH-002] [IEC 62304 §5.5]
// Girişten sonra dashboard'a kadarki kapı ekranlarının (yetki kontrolü,
// servis seçimi, yetkisiz, cihaz kayıtlı değil, doğrulanamadı) ortak kabuğu
// (Claude Design C06/C18): üst bar (logo · istasyon · saat · kullanıcı menüsü)
// ve ortada içerik.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../widgets/top_bar_items.dart';

class GateShell extends StatelessWidget {
  const GateShell({super.key, required this.stationName, required this.child});

  final String? stationName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MedColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 28, 40, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(stationName: stationName),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.stationName});

  final String? stationName;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const PharmedMark(size: 40),
          const SizedBox(width: 12),
          const Text(
            'Pharmed',
            style: TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: MedColors.brand,
            ),
          ),
          if (stationName case final name? when name.isNotEmpty) ...[
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              color: MedColors.divider,
            ),
            Expanded(
              child: Text(
                name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
            ),
          ],
          const Spacer(),
          const TopBarClockPill(),
          const SizedBox(width: 12),
          const TopBarUserChip(),
        ],
      ),
    );
  }
}

/// C18 durum görünümü: büyük tonlu daire ikon, başlık, açıklama, eylemler.
class GateStatusView extends StatelessWidget {
  const GateStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.busy = false,
    this.actions = const [],
  });

  final String title;
  final String? message;
  final IconData? icon;
  final MedTone? tone;

  /// true → ikon yerine ilerleme göstergesi (yetki kontrol ediliyor).
  final bool busy;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = tone == null ? null : MedSemanticColors.of(tone!);
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              if (busy)
                const SizedBox.square(dimension: 56, child: CircularProgressIndicator(strokeWidth: 4))
              else if (icon != null)
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(color: colors?.background ?? MedColors.blueLight, shape: BoxShape.circle),
                  child: Icon(icon, size: 44, color: colors?.foreground ?? MedColors.blueText),
                ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (message != null)
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, height: 1.5, color: MedColors.text2),
                ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
