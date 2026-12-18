import 'package:flutter/widgets.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Veri olmadığında gösterilen boş durum (Claude Design "Bileşenler 05"
/// MedEmptyState): yuvarlak ikon kutusu, Sora başlık, ortalı açıklama,
/// isteğe bağlı eylem. [medTone] verilirse ikon kutusu o tonda boyanır.
class NoDataView extends StatelessWidget {
  const NoDataView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.iconData,
    this.medTone,
    this.action,
  });

  final String title;
  final String subtitle;
  final IconData iconData;
  final MedTone? medTone;

  /// Bir sonraki adımı öneren eylem (genellikle ikincil [MedButton]).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tone = medTone;
    final bg = tone == null ? MedColors.surface3 : MedSemanticColors.of(tone).background;
    final fg = tone == null ? MedColors.text2 : MedSemanticColors.of(tone).foreground;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: Icon(iconData, size: 28, color: fg),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, height: 1.5, color: MedColors.text2),
                ),
              ],
              if (action != null) ...[const SizedBox(height: 20), action!],
            ],
          ),
        ),
      ),
    );
  }
}
