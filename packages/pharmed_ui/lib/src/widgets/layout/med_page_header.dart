import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedPageHeader — ekran başlığı
// [SWREQ-UI-LAYOUT-001]
//
// Claude Design rapor ekranları: solda geri düğmesi (56 px), başlık
// (Sora 30) ve açıklama (15 px); sağda ekran eylemleri (Yazdır, Dışa aktar).
// Manager yoğunluğunda: geri 34 px, başlık 20, açıklama 13.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

class MedPageHeader extends StatelessWidget {
  const MedPageHeader({super.key, required this.title, this.subtitle, this.onBack, this.actions = const []});

  final String title;
  final String? subtitle;

  /// null → geri düğmesi gizli.
  final VoidCallback? onBack;

  /// Sağdaki eylemler (genellikle ghost MedButton).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final back = compact ? 34.0 : 56.0;
    // Açıklama başlıkla aynıysa (menü verisinde sık) tekrar yazılmaz.
    final sub = (subtitle == null || subtitle!.trim().isEmpty || subtitle!.trim() == title.trim()) ? null : subtitle;
    // Sabit yükseklik yok: başlık + açıklama yazı tipine göre taşabiliyordu.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: compact ? 40 : 56),
      child: Row(
        children: [
          if (onBack != null) ...[
            Semantics(
              button: true,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onBack,
                child: Container(
                  width: back,
                  height: back,
                  decoration: BoxDecoration(
                    color: MedColors.surface,
                    borderRadius: BorderRadius.circular(compact ? 8 : 14),
                    border: Border.all(color: MedColors.border),
                  ),
                  child: Icon(PhosphorIcons.arrowLeft(), size: compact ? 16 : 24, color: MedColors.text),
                ),
              ),
            ),
            SizedBox(width: compact ? 12 : 16),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: compact ? 20 : 30,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                    height: 1.1,
                    color: MedColors.text,
                  ),
                ),
                if (sub != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 15, color: MedColors.text3),
                  ),
                ],
              ],
            ),
          ),
          for (var i = 0; i < actions.length; i++) ...[SizedBox(width: i == 0 ? 24 : 12), actions[i]],
        ],
      ),
    );
  }
}
