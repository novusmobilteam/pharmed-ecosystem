part of '../view/setup_wizard_screen.dart';

class _StepDef {
  const _StepDef({required this.step, required this.title, required this.desc});
  final int step;
  final String title;
  final String desc;
}

// Step definitions are built at runtime inside StepSidebarView.build to support l10n.

class StepSidebarView extends StatelessWidget {
  const StepSidebarView({super.key, required this.currentStep, required this.completedSteps});

  final int currentStep;
  final Set<int> completedSteps;

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepDef(step: 1, title: context.l10n.wizard_step1SidebarTitle, desc: context.l10n.wizard_step1SidebarDesc),
      _StepDef(step: 2, title: context.l10n.wizard_step2SidebarTitle, desc: context.l10n.wizard_step2SidebarDesc),
      _StepDef(step: 3, title: context.l10n.wizard_step3SidebarTitle, desc: context.l10n.wizard_step3SidebarDesc),
      _StepDef(step: 4, title: context.l10n.wizard_step4SidebarTitle, desc: context.l10n.wizard_step4SidebarDesc),
      _StepDef(step: 5, title: context.l10n.wizard_step5SidebarTitle, desc: context.l10n.wizard_step5SidebarDesc),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.wizard_sidebarTitle,
            style: const TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.wizard_sidebarSubtitle,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 12),
          for (final def in steps) ...[
            _StepItem(def: def, isActive: def.step == currentStep, isDone: completedSteps.contains(def.step)),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.def, required this.isActive, required this.isDone});

  final _StepDef def;
  final bool isActive;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final circleColor = isDone ? MedColors.green : (isActive ? MedColors.blue : MedColors.surface3);
    final circleChild = isDone
        ? Icon(PhosphorIcons.check(PhosphorIconsStyle.bold), size: 16, color: Colors.white)
        : Text(
            '${def.step}',
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isActive ? Colors.white : MedColors.text2,
            ),
          );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isActive ? MedColors.blueLight : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 14,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: circleChild,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  def.title,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: isActive || isDone ? MedColors.text : MedColors.text2,
                  ),
                ),
                Text(def.desc, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
