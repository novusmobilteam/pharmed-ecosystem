import 'package:flutter/widgets.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Sol panelde (hasta listesi, dolum listesi vb.) henüz seçim yapılmadığında
/// sağ panelde gösterilen boş durum (Claude Design C22 "Hasta seçin"):
/// büyük yuvarlak ikon, Sora başlık, ortalı açıklama.
class EmptySelectionView extends StatelessWidget {
  const EmptySelectionView({super.key, required this.title, required this.description, this.icon});

  final String title;
  final String description;

  /// Daire içindeki ikon. Varsayılan: hasta (user).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: MedColors.surface3, shape: BoxShape.circle),
                child: Icon(icon ?? PhosphorIcons.user(), size: 44, color: MedColors.text2),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, height: 1.5, color: MedColors.text2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
