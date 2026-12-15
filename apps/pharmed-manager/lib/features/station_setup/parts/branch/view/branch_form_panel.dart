import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/core.dart';
import '../../../../../../widgets/side_panel.dart';
import '../../../notifier/station_setup_notifier.dart';
import '../notifier/branch_form_notifier.dart';
import '../notifier/branch_notifier.dart';

class BranchFormPanel extends StatefulWidget {
  const BranchFormPanel({super.key});

  @override
  State<BranchFormPanel> createState() => _BranchFormPanelState();
}

class _BranchFormPanelState extends State<BranchFormPanel> {
  /// build dışında tutulur: her yeniden çizimde yeni anahtar formu baştan
  /// kuruyor, odak ve doğrulama mesajları kayboluyordu.
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final setupNotifier = context.watch<StationSetupNotifier>();
    final isNew = setupNotifier.selectedBranch == null;

    return ChangeNotifierProvider(
      create: (BuildContext context) => BranchFormNotifier(
        createBranchUseCase: context.read(),
        updateBranchUseCase: context.read(),
        branch: setupNotifier.selectedBranch,
      ),
      child: Consumer<BranchFormNotifier>(
        builder: (context, notifier, _) {
          return SidePanel(
            title: isNew ? context.l10n.stationSetup_branch_formTitleNew : context.l10n.stationSetup_branch_formTitleEdit,
            subtitle: isNew
                ? context.l10n.stationSetup_branch_formSubtitleNew
                : context.l10n.stationSetup_branch_formSubtitleEdit,
            isLoading: notifier.isSubmitting,
            onClose: () => setupNotifier.closePanel(),
            onSave: () async {
              if (formKey.currentState!.validate()) {
                final wasCreate = notifier.isCreate;
                await notifier.submit();

                if (context.mounted && notifier.isSuccess(notifier.submitOp)) {
                  MessageUtils.showSuccessSnackbar(
                    context,
                    wasCreate
                        ? context.l10n.stationSetup_branch_createdSuccessMessage
                        : context.l10n.stationSetup_branch_updatedSuccessMessage,
                  );
                  context.read<StationSetupNotifier>().closePanel();
                  context.read<BranchNotifier>().fetch();
                } else if (context.mounted && notifier.isFailed(notifier.submitOp)) {
                  MessageUtils.showErrorDialog(context, notifier.statusMessage);
                }
              }
            },
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppDimensions.registrationDialogSpacing,
                children: const [_NameField(), _StatusField()],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField();

  @override
  Widget build(BuildContext context) {
    return Consumer<BranchFormNotifier>(
      builder: (context, vm, _) {
        return MedTextInputField(
          label: context.l10n.stationSetup_branch_nameLabel,
          autoFocus: vm.isCreate,
          initialValue: vm.branch.name,
          validator: Validators.cannotBlankValidator,
          onChanged: vm.updateName,
        );
      },
    );
  }
}

class _StatusField extends StatelessWidget {
  const _StatusField();

  @override
  Widget build(BuildContext context) {
    return Consumer<BranchFormNotifier>(
      builder: (context, vm, _) {
        return MedDropdownInputField<Status>(
          label: context.l10n.stationSetup_common_statusLabel,
          options: Status.values,
          initialValue: vm.branch.status,
          labelBuilder: (s) => s?.label,
          validator: (value) => Validators.cannotBlankValidator(value?.label),
          onChanged: vm.updateStatus,
        );
      },
    );
  }
}
