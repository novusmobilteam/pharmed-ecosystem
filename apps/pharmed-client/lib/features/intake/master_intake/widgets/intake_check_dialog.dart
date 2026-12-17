import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../notifier/master_intake_selection_notifier.dart';

class IntakeCheckDialog extends ConsumerStatefulWidget {
  const IntakeCheckDialog({super.key, required this.onQueueReady});

  final void Function(List<CabinOperationDrawerJob> jobs, List<IntakePlan> plans) onQueueReady;

  @override
  ConsumerState<IntakeCheckDialog> createState() => _IntakeCheckDialogState();
}

class _IntakeCheckDialogState extends ConsumerState<IntakeCheckDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final notifier = ref.read(masterIntakeSelectionNotifierProvider);
    await notifier.startIntake(
      onQueueReady: (jobs, plans) {
        if (!mounted) return;
        Navigator.of(context).pop();
        widget.onQueueReady(jobs, plans);
      },
      onFailed: (_) {}, // dialog açık kalır, aşağıdaki liste zaten kırmızı satırı gösteriyor
    );
  }

  // M09 CheckResultDialog: MedAlertDialog + kalem satırları. Kontrol
  // sürerken ilerleme, hata olursa "n kalem kontrolden geçmedi".
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = ref.watch(masterIntakeSelectionNotifierProvider);
    final items = notifier.selectedItems;
    final hasError = notifier.isFailed(notifier.startIntakeOp);
    final failedCount = items.where((it) => notifier.isFailed(notifier.checkItemOpFor(it.id))).length;
    final successCount = items.where((it) => notifier.isSuccess(notifier.checkItemOpFor(it.id))).length;
    final completed = failedCount + successCount;
    final canContinue = hasError && notifier.hasSuccessfulItemsToStart;

    return PopScope(
      canPop: hasError,
      child: MedAlertDialog(
        tone: hasError ? MedTone.warning : MedTone.info,
        icon: hasError ? PhosphorIcons.warning() : PhosphorIcons.listChecks(),
        title: hasError && failedCount > 0 ? l10n.intakeCheck_failedTitle('$failedCount') : l10n.intake_status_checking,
        message: hasError ? l10n.intakeCheck_failedMessage : l10n.intakeCheck_checkingMessage,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            if (!hasError)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: items.isEmpty ? 0 : completed / items.length,
                  minHeight: 6,
                  backgroundColor: MedColors.surface3,
                  color: MedColors.blue,
                ),
              ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final item = items[i];
                  final op = notifier.checkItemOpFor(item.id);
                  return _CheckRow(
                    label: item.medicine?.name ?? '',
                    isLoading: notifier.isLoading(op),
                    isSuccess: notifier.isSuccess(op),
                    isFailed: notifier.isFailed(op),
                    errorMessage: notifier.message(op),
                  );
                },
              ),
            ),
          ],
        ),
        cancelLabel: l10n.common_cancelButton,
        cancelEnabled: hasError,
        onCancel: () => Navigator.of(context).pop(),
        confirmLabel: canContinue ? l10n.intakeCheck_continueCount('$successCount') : l10n.intake_action_continue,
        onConfirm: canContinue
            ? () {
                final jobs = notifier.pendingJobs;
                final plans = notifier.pendingPlans;
                Navigator.of(context).pop();
                widget.onQueueReady(jobs, plans);
              }
            : null,
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.isLoading,
    required this.isSuccess,
    required this.isFailed,
    this.errorMessage,
  });

  final String label;
  final bool isLoading;
  final bool isSuccess;
  final bool isFailed;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (Color bg, Color fg) = isFailed
        ? (MedColors.redLight, MedColors.red)
        : isSuccess
        ? (MedColors.greenLight, MedColors.green)
        : (MedColors.surface2, MedColors.text3);
    final subtitle = isFailed
        ? errorMessage
        : isSuccess
        ? l10n.intakeCheck_itemSuccess
        : isLoading
        ? l10n.intakeCheck_itemWaiting
        : null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        spacing: 12,
        children: [
          SizedBox.square(
            dimension: 22,
            child: isLoading
                ? const Padding(padding: EdgeInsets.all(2), child: CircularProgressIndicator(strokeWidth: 2.5))
                : Icon(
                    isSuccess
                        ? PhosphorIcons.checkCircle()
                        : isFailed
                        ? PhosphorIcons.xCircle()
                        : PhosphorIcons.minusCircle(),
                    size: 22,
                    color: fg,
                  ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(subtitle, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
