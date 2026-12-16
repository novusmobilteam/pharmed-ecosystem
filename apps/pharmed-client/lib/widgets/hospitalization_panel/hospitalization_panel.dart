import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../cabin_shell_widgets/cabin_shell_widgets.dart';
import 'hospitalization_panel_notifier.dart';

class HospitalizationPanel extends ConsumerStatefulWidget {
  const HospitalizationPanel({
    super.key,
    required this.cellBuilder,
    this.onTypeChanged,
    this.isMobileCabin = false,
    this.showTypeSelector = true,
  });

  final Widget Function(Hospitalization item) cellBuilder;
  final VoidCallback? onTypeChanged;
  final bool isMobileCabin;
  final bool showTypeSelector;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => HospitalizationPanelState();
}

class HospitalizationPanelState extends ConsumerState<HospitalizationPanel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(hospitalizationNotifierProvider)
          .init(isMobileCabin: widget.isMobileCabin, showTypeSelector: widget.showTypeSelector);
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(hospitalizationNotifierProvider);

    // C07: başlık + sayı, arama, Tümü / Hastalarım segmenti, hasta satırları.
    return Container(
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.myPatients_activeHospitalizationsPanelTitle,
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    '${notifier.filteredHospitalizations.length}',
                    style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text2),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: CabinOperationSearchField(
              onChanged: notifier.onSearchChanged,
              hintText: context.l10n.patientPicker_searchHint,
            ),
          ),
          if (widget.showTypeSelector)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: MedSegmentedButton(
                selectedIndex: notifier.selectedIndex,
                onChanged: (index) {
                  notifier.selectType(HospitalizationType.values.elementAt(index));
                  widget.onTypeChanged?.call();
                },
                labels: [context.l10n.enumCore_patientFilterAll, context.l10n.patientPicker_myPatientsToggleLabel],
              ),
            ),
          const SizedBox(height: 10),
          if (notifier.isLoading(notifier.fetchHospitalizationsOp))
            Expanded(child: Center(child: MedLoadingIndicator()))
          else
            Expanded(
              child: notifier.filteredHospitalizations.isEmpty
                  ? const EmptyStateWidget(variant: EmptyStateVariant.noResults)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: ListView.separated(
                        itemCount: notifier.filteredHospitalizations.length,
                        separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.sm),
                        itemBuilder: (context, index) {
                          final h = notifier.filteredHospitalizations[index];
                          return widget.cellBuilder(h);
                        },
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}
