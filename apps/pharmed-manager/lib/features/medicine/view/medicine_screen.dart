import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../widgets/side_panel.dart';

import '../../definitions/definition_kinds.dart';
import '../../kit/view/kit_list_dialog.dart';
import 'drug_form_panel.dart';
import 'medical_consumable_form_view.dart';
import '../notifier/medicine_notifier.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
part 'table_view.dart';

class MedicineScreen extends StatelessWidget {
  const MedicineScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          MedicineNotifier(getMedicinesUseCase: context.read(), deleteMedicineUseCase: context.read())..fetch(),
      child: Consumer<MedicineNotifier>(
        builder: (context, notifier, _) {
          return MedResponsiveLayout(
            mobile: const SizedBox(),
            tablet: const SizedBox(),
            desktop: MedDesktopLayout(
              menu: menu,
              actions: [
                // Tanım dialogları (önceden tablonun altındaki düğme sırası).
                _DefinitionsMenu(notifier: notifier),
                MedButton(
                  onPressed: () async {
                    if (await showMedicalConsumableFormView(context)) notifier.fetch();
                  },
                  size: MedButtonSize.sm,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.plus(), size: 14),
                  label: context.l10n.medicine_newConsumableButton,
                ),
                MedButton(
                  onPressed: () => notifier.openPanel(),
                  size: MedButtonSize.sm,
                  prefixIcon: Icon(PhosphorIcons.plus(), size: 14, color: Colors.white),
                  label: context.l10n.medicine_newButtonLabel,
                ),
              ],
              child: SidePanelWrapper(
                isOpen: notifier.isPanelOpen,
                width: 820,
                panel: const DrugFormPanel(),
                child: TableView(notifier: notifier),
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _onDelete(BuildContext context, MedicineNotifier notifier, Medicine data) async {
  MessageUtils.showConfirmDeleteDialog(
    context: context,
    onConfirm: () async {
      await notifier.deleteMedicine(
        data,
        onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
        onSuccess: (_) => MessageUtils.showSuccessSnackbar(context, context.l10n.common_operationSuccessMessage),
      );
    },
  );
}

/// "Tanımlar" menüsü: etken madde, ilaç sınıfı/tipi, malzeme tipi,
/// farmasötik form, birim ve kit.
class _DefinitionsMenu extends StatelessWidget {
  const _DefinitionsMenu({required this.notifier});

  final MedicineNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = <(String, IconData, VoidCallback)>[
      (l10n.medicine_defineActiveIngredientButton, PhosphorIcons.flask(), () => showActiveIngredientDialog(context)),
      (l10n.medicine_defineDrugClassButton, PhosphorIcons.squaresFour(), () => showDrugClassDialog(context)),
      (l10n.medicine_defineDrugTypeButton, PhosphorIcons.tag(), () => showDrugTypeDialog(context)),
      (l10n.medicine_defineMaterialTypeButton, PhosphorIcons.package(), () => showMaterialTypeDialog(context)),
      (l10n.dosageForm_listDialogTitle, PhosphorIcons.pill(), () => showDosageFormView(context, forSelection: false)),
      (l10n.unit_dialogTitle, PhosphorIcons.ruler(), () => showUnitView(context, forSelection: false)),
      (l10n.medicine_createKitButton, PhosphorIcons.firstAidKit(), () => showKitDialog(context)),
    ];
    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(MedColors.surface),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: MedColors.border)),
        ),
      ),
      menuChildren: [
        for (final (label, icon, onTap) in items)
          MenuItemButton(
            leadingIcon: Icon(icon, size: 15, color: MedColors.text2),
            style: MenuItemButton.styleFrom(minimumSize: const Size(220, 34)),
            onPressed: onTap,
            child: Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text)),
          ),
      ],
      builder: (context, controller, _) => MedButton(
        label: l10n.medicine_definitionsMenu,
        size: MedButtonSize.sm,
        variant: MedButtonVariant.secondary,
        prefixIcon: Icon(PhosphorIcons.listBullets(), size: 14),
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
