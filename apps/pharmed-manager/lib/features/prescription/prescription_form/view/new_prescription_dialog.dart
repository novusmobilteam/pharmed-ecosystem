// [SWREQ-MGR-RX-FORM-002] [IEC 62304 §5.5]
// Reçete oluşturma workspace dialog'u — üç-kolon layout.
// Sınıf: Class B (reçete oluşturma akışı)

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_manager/core/core.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../prescription.dart';
import '../../../../widgets/widgets.dart';
import '../notifier/prescription_template_notifier.dart';

part 'prescription_content_view.dart';
part 'prescription_history_view.dart';
part 'prescription_template_view.dart';
part 'prescription_form_view.dart';
part 'prescription_dialog_widgets.dart';

/// Reçete oluşturma dialog'unu açar. Workspace stili — geniş, padding'li,
/// dışa tıklama ile kapanmaz.
Future<void> showPrescriptionFormDialog(BuildContext context, {Hospitalization? hospitalization}) {
  final initial = hospitalization ?? context.read<PrescriptionNotifier>().selectedHospitalization;
  final creatingLoadingMessage = context.l10n.prescription_creatingLoadingMessage;
  final templateSavingLoadingMessage = context.l10n.prescription_templateSavingLoadingMessage;

  return showMedDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (ctx) => PrescriptionFormNotifier(
            useCase: ctx.read(),
            hospitalization: initial,
            authNotifier: ctx.read(),
            templateUseCase: ctx.read(),
            creatingLoadingMessage: creatingLoadingMessage,
            templateSavingLoadingMessage: templateSavingLoadingMessage,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => PrescriptionHistoryNotifier(useCase: ctx.read())..setPatient(initial?.patient?.id),
        ),

        ChangeNotifierProvider(
          create: (ctx) =>
              PrescriptionTemplatesNotifier(listUseCase: context.read(), itemsUseCase: context.read())..fetch(),
        ),
      ],
      child: const _NewPrescriptionDialog(),
    ),
  );
}

class _NewPrescriptionDialog extends StatelessWidget {
  const _NewPrescriptionDialog();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = (size.width * 0.85).clamp(1200.0, 1600.0);

    // G06: alt başlıkta seçili hastanın adı.
    final patientName = context.select<PrescriptionFormNotifier, String?>((n) => n.hospitalization?.patient?.fullName);
    return MedDialog(
      title: context.l10n.prescription_newTitle,
      subtitle: patientName == null
          ? context.l10n.prescription_newDialogSubtitle
          : '${context.l10n.prescription_newDialogSubtitle} · $patientName',
      icon: PhosphorIcons.notepad(),
      width: width,
      maxHeightFactor: 0.85,
      padded: false,
      child: const Column(
        children: [
          MetadataBar(),
          Divider(height: 1, color: MedColors.border2),
          Expanded(child: _ThreeColumnBody()),
          Divider(height: 1, color: MedColors.border2),
          Footer(),
        ],
      ),
    );
  }
}

class _ThreeColumnBody extends StatefulWidget {
  const _ThreeColumnBody();

  @override
  State<_ThreeColumnBody> createState() => _ThreeColumnBodyState();
}

class _ThreeColumnBodyState extends State<_ThreeColumnBody> {
  // G06: Şablonlar önce, Geçmiş sonra.
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final templateCount = context.select<PrescriptionTemplatesNotifier, int>((n) => n.templates.length);
    final historyCount = context.select<PrescriptionHistoryNotifier, int>((n) => n.items.length);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 320,
          child: ColoredBox(
            color: MedColors.surface2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SidePanelTabs(
                  labels: [context.l10n.prescription_tabTemplates, context.l10n.prescription_tabHistory],
                  counts: [templateCount, historyCount],
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _tab,
                    children: const [PrescriptionTemplateView(), PrescriptionHistoryView()],
                  ),
                ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1, color: MedColors.border2),
        const Expanded(child: PrescriptionContentView()),
        const VerticalDivider(width: 1, color: MedColors.border2),
        const SizedBox(width: 440, child: PrescriptionFormView()),
      ],
    );
  }
}
