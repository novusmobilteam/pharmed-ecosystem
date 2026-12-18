import 'package:flutter/material.dart';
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

    // C07: başlık + sayı ve "Hastalarım" anahtarı, arama, hasta satırları.
    return Container(
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
            child: Row(
              spacing: 10,
              children: [
                Flexible(
                  child: Text(
                    context.l10n.myPatients_activeHospitalizationsPanelTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                //   decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(10)),
                //   child: Text(
                //     '${notifier.filteredHospitalizations.length}',
                //     style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text2),
                //   ),
                // ),
                const Spacer(),
                if (widget.showTypeSelector) ...[
                  MedToggle(
                    value: notifier.selectedIndex == 1,
                    onChanged: (mine) {
                      notifier.selectType(HospitalizationType.values.elementAt(mine ? 1 : 0));
                      widget.onTypeChanged?.call();
                    },
                  ),
                  Text(
                    context.l10n.patientPicker_myPatientsToggleLabel,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: CabinOperationSearchField(
              onChanged: notifier.onSearchChanged,
              hintText: context.l10n.patientPicker_searchHint,
            ),
          ),
          const SizedBox(height: 12),
          if (notifier.isLoading(notifier.fetchHospitalizationsOp))
            Expanded(child: Center(child: MedLoadingIndicator()))
          else
            Expanded(
              child: notifier.filteredHospitalizations.isEmpty
                  ? const EmptyStateWidget(variant: EmptyStateVariant.noResults)
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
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
