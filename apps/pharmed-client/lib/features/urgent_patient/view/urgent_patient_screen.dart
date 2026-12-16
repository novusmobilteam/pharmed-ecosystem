import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/empty_widgets/no_data_view.dart';
import '../../../widgets/hospitalization_panel/hospitalization_panel_notifier.dart';
import '../../../widgets/widgets.dart';
import '../../dashboard/dashboard.dart';
import '../notifier/urgent_patient_notifier.dart';

part 'urgent_patient_medicine_panel.dart';
part 'urgent_patient_panel.dart';
part 'urgent_patient_target_panel.dart';

// Claude Design C09 — Acil Hasta Sonlandır:
// [Acil Hastalar] | [KAYNAK · acil kayıt + alınan ilaçlar] → [HEDEF · gerçek yatış]
//                 | [bilgi notu · Kaydı sil · Eşleştir ve Sonlandır]

const _panelRadius = 16.0;

BoxDecoration _cardDecoration() => BoxDecoration(
  color: MedColors.surface,
  borderRadius: BorderRadius.circular(_panelRadius),
  border: Border.all(color: MedColors.border),
  boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
);

/// "KAYNAK · ACİL KAYIT" gibi küçük, aralıklı mono üst etiket.
Text _eyebrow(String text) => Text(
  text,
  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.2, color: MedColors.text3),
);

String _urgentCode(UrgentPatient p) => '${p.code ?? p.id ?? '—'}';

String _dayTime(DateTime? t) => t == null ? '—' : DateFormat('dd.MM · HH:mm').format(t);

class UrgentPatientScreen extends ConsumerWidget {
  const UrgentPatientScreen({super.key, required this.stationContext});

  final StationCabinsContext stationContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = stationContext.menu;
    final notifier = ref.watch(urgentPatientNotifierProvider);

    if (notifier.isError) {
      return Center(child: EmptyStateWidget(title: notifier.errorMessage));
    }
    return Column(
      spacing: 16.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScreenTitle(menu: menu),
        Expanded(
          child: Row(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 44,
                child: UrgentPatientPanel(
                  urgentPatients: notifier.urgentPatients,
                  selected: notifier.selectedUrgentPatient,
                  isLoading: notifier.isFetching,
                  onSelected: notifier.selectUrgentPatient,
                ),
              ),
              Expanded(
                flex: 138,
                child: Column(
                  spacing: 18,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: UrgentPatientDetailPanel(notifier: notifier)),
                          Padding(padding: const EdgeInsets.all(16.0), child: const _TransferArrow()),
                          Expanded(child: _TargetPanel(notifier: notifier)),
                        ],
                      ),
                    ),
                    UrgentPatientFooter(notifier: notifier),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Kaynaktan hedefe "ilaçlar aktarılır" yön göstergesi.
class _TransferArrow extends StatelessWidget {
  const _TransferArrow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 90,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(color: MedColors.blueLight, shape: BoxShape.circle),
            child: Icon(PhosphorIcons.arrowRight(), size: 24, color: MedColors.blueText),
          ),
          Text(
            context.l10n.urgentPatient_transferHint,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: MedColors.blueText,
            ),
          ),
        ],
      ),
    );
  }
}
