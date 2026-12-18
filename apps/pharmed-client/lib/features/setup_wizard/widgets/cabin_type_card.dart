part of '../view/step1_view.dart';

class CabinTypeCard extends StatelessWidget {
  const CabinTypeCard({
    super.key,
    required this.type,
    required this.isSelected,
    required this.onTap,
    required this.visual,
    required this.specs,
    required this.description,
  });

  final CabinType type;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget visual;
  final List<String> specs;
  final String description;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
        height: 420,
        decoration: BoxDecoration(
          color: isSelected ? MedColors.blueLight : MedColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                visual,
                const SizedBox(height: 16),
                Text(
                  type.label,
                  style: TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: specs.map((s) => SpecPill(label: s, highlighted: isSelected)).toList(),
                ),
              ],
            ),
            // Checkmark rozeti
            Positioned(
              top: 0,
              right: 0,
              child: AnimatedScale(
                scale: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.elasticOut,
                child: Icon(PhosphorIcons.checkCircle(), size: 32, color: MedColors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
