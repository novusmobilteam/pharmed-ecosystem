import 'package:flutter/material.dart';

import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../../../widgets/widgets.dart';
import '../prescription.dart';
part 'table_view.dart';

// [SWREQ-MGR-RX-003] [IEC 62304 §5.5]
// Reçete listesi ekranı.
// Panel tipi PrescriptionPanelType'a göre form veya detay panelini açar.
// Sınıf: Class B

class PrescriptionScreen extends StatelessWidget {
  const PrescriptionScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => PrescriptionNotifier(
            getActiveHospitalizationsUseCase: context.read(),
            getHospitalizationsUseCase: context.read(),
          )..fetch(),
        ),
        ChangeNotifierProvider(
          create: (context) => PrescriptionDetailNotifier(
            submitUseCase: context.read(),
            historyUseCase: context.read(),
            assignRfidTagUseCase: context.read(),
            deleteRfidTagUseCase: context.read(),
            checkAndApproveUseCase: context.read(),
          ),
        ),
      ],
      child: Consumer<PrescriptionNotifier>(
        builder: (context, notifier, _) {
          return MedResponsiveLayout(
            mobile: const MedMobileLayout(),
            tablet: const MedTabletLayout(),
            desktop: MedDesktopLayout(
              menu: menu,
              actions: [
                // Hastasız yeni reçete (hasta dialogda seçilir); seçili hasta
                // için olan düğme detay başlığında.
                MedButton(
                  label: context.l10n.prescription_newTitle,
                  size: MedButtonSize.sm,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.plus(), size: 14),
                  onPressed: () => showPrescriptionFormDialog(context),
                ),
              ],
              // G08: solda yatış listesi, sağda seçili yatışın reçeteleri.
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 360, child: HospitalizationList(notifier: notifier)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: notifier.selectedHospitalization == null
                        ? Container(
                            decoration: BoxDecoration(
                              color: MedColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: MedColors.border),
                            ),
                            child: EmptyStateWidget(
                              icon: PhosphorIcons.prescription(),
                              variant: EmptyStateVariant.custom,
                              title: context.l10n.prescription_selectPatientTitle,
                              description: context.l10n.prescription_selectPatientHint,
                            ),
                          )
                        : PrescriptionDetailPanel(
                            key: ValueKey(notifier.selectedHospitalization?.id ?? 'detail'),
                            embedded: true,
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
