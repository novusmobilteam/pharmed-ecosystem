// [SWREQ-SETUP-UI-016] [IEC 62304 §5.
// Setup Wizard ana ekranı.
// Sol panel: 5 adımlı sidebar. Sağ panel: aktif adım widget'ı.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/setup/app_setup_notifier.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/top_bar_items.dart';
import '../../auth/auth.dart';
import '../notifier/setup_wizard_notifier.dart';
import '../state/setup_wizard_state.dart';
import 'installation_restore_view.dart';
import 'step1_view.dart';
import 'step2_view.dart';
import 'step3_view.dart';
import 'step4_view.dart';
import 'step5_view.dart';

part '../widgets/sidebar_view.dart';

class SetupWizardScreen extends ConsumerWidget {
  const SetupWizardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uiState = ref.watch(setupWizardNotifierProvider);

    return Scaffold(
      backgroundColor: MedColors.bg,
      body: Column(
        children: [
          Expanded(
            child: switch (uiState) {
              WizardCheckingInstallation() => const InstallationCheckingView(),
              WizardInstallationFound(:final installation, :final isRestoring) => InstallationFoundView(
                installation: installation,
                isRestoring: isRestoring,
              ),
              WizardInstallationCheckError(:final message) => InstallationCheckErrorView(message: message),
              WizardActive() => WizardActiveView(state: uiState),
              WizardSaving() => const _WizardSavingView(),
              WizardSaved(:final cabinId, :final cabinName) => WizardSuccessView(
                cabinId: cabinId,
                cabinName: cabinName,
              ),
              WizardSaveError(:final message) => WizardErrorView(message: message),
            },
          ),
        ],
      ),
    );
  }
}

class WizardActiveView extends ConsumerWidget {
  const WizardActiveView({super.key, required this.state});

  final WizardActive state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(setupWizardNotifierProvider.notifier);

    // Claude Design C11: üst bar (logo · saat), solda adımlar kartı, sağda
    // aktif adım kartı.
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 28, 40, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _WizardTopBar(),
          const SizedBox(height: 24),
          // Tam ekran değil: kartlar ortada, sınırlı genişlik ve yükseklikte.
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180, maxHeight: 780),
                child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 340,
                  child: _WizardCard(
                    child: StepSidebarView(currentStep: state.currentStep, completedSteps: state.completedSteps),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(child: _WizardCard(child: _buildStep(context, state: state, notifier: notifier))),
              ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, {required WizardActive state, required SetupWizardNotifier notifier}) {
    switch (state.currentStep) {
      case 1:
        return Step1View();
      case 2:
        return Step2View();
      case 3:
        return Step3View();
      case 4:
        return Step4View();
      case 5:
        return Step5View();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _WizardTopBar extends StatelessWidget {
  const _WizardTopBar();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 56,
      child: Row(
        children: [
          PharmedMark(size: 40),
          SizedBox(width: 12),
          Text(
            'Pharmed',
            style: TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: MedColors.brand,
            ),
          ),
          Spacer(),
          TopBarClockPill(),
        ],
      ),
    );
  }
}

/// C11 kartı: beyaz, 20 px köşe, ince kenarlık.
class _WizardCard extends StatelessWidget {
  const _WizardCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: MedColors.surface, borderRadius: BorderRadius.circular(20)),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: MedColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

// MARK: Kaydediliyor
class _WizardSavingView extends StatelessWidget {
  const _WizardSavingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MedLoadingIndicator(),
          SizedBox(height: 16),
          Text(
            context.l10n.wizard_savingMessage,
            style: TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
          ),
        ],
      ),
    );
  }
}

// MARK: Kurulum başarılı
class WizardSuccessView extends ConsumerStatefulWidget {
  const WizardSuccessView({super.key, required this.cabinId, required this.cabinName});
  final int cabinId;
  final String cabinName;

  @override
  ConsumerState<WizardSuccessView> createState() => WizardSuccessViewState();
}

class WizardSuccessViewState extends ConsumerState<WizardSuccessView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: ScaleTransition(
            scale: _scale,
            child: Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                color: MedColors.surface,
                border: Border.all(color: MedColors.border),
                borderRadius: BorderRadius.circular(20),
                boxShadow: MedShadows.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: MedColors.greenLight, borderRadius: BorderRadius.circular(20)),
                    child: Icon(PhosphorIcons.checkCircle(), size: 36, color: MedColors.green),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.l10n.wizard_successTitle,
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.wizard_successMessage(widget.cabinName),
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.wizard_successReloginPrompt,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      context.l10n.wizard_successCabinId(widget.cabinId),
                      style: const TextStyle(
                        fontFamily: MedFonts.mono,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: MedColors.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  MedButton(
                    label: context.l10n.wizard_successLoginButton,
                    size: MedButtonSize.lg,
                    prefixIcon: Icon(PhosphorIcons.signIn()),
                    onPressed: () async {
                      ref.read(authNotifierProvider.notifier).logout();
                      ref.read(appSetupStatusProvider.notifier).markComplete();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// MARK: Kurulum hatalı
class WizardErrorView extends ConsumerWidget {
  const WizardErrorView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(setupWizardNotifierProvider.notifier);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Container(
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: MedColors.surface,
              border: Border.all(color: MedColors.border),
              borderRadius: BorderRadius.circular(20),
              boxShadow: MedShadows.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(color: MedColors.redLight, borderRadius: BorderRadius.circular(18)),
                  child: Icon(PhosphorIcons.warningCircle(), size: 32, color: MedColors.red),
                ),
                const SizedBox(height: 16),
                Text(
                  context.l10n.wizard_errorTitle,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                  textAlign: TextAlign.center,
                ),
                if (notifier.macAddress != null) Text(notifier.macAddress!, style: MedTextStyles.monoSm()),
                const SizedBox(height: 24),
                MedButton(
                  label: context.l10n.wizard_retryButton,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.arrowsClockwise()),
                  onPressed: notifier.retryFromError,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
