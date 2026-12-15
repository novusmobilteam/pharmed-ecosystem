// [SWREQ-MGR-MED-001]
// İlaç ekranından açılan tanım dialogları (G15): Etken Madde, Farmasötik Form,
// İlaç Sınıfı, İlaç Tipi, Birim, Malzeme Tipi — hepsi tek DefinitionDialog.
// Sınıf: Class B

import 'package:flutter/material.dart' hide MaterialType;
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/core.dart';
import '../../widgets/definition_dialog.dart';

Future<ActiveIngredient?> showActiveIngredientDialog(BuildContext context, {bool forSelection = false}) {
  final l10n = context.l10n;
  return showDefinitionDialog<ActiveIngredient>(
    context,
    forSelection: forSelection,
    adapter: DefinitionAdapter(
      title: l10n.activeIngredient_dialogTitle,
      selectTitle: l10n.activeIngredient_dialogSelectTitle,
      icon: PhosphorIcons.flask(),
      fetch: context.read<GetActiveIngredientsUseCase>().call,
      create: context.read<CreateActiveIngredientUseCase>().call,
      update: context.read<UpdateActiveIngredientUseCase>().call,
      delete: context.read<DeleteActiveIngredientUseCase>().call,
      idOf: (e) => e.id,
      nameOf: (e) => e.name ?? '-',
      isActiveOf: (e) => e.isActive,
      build: (base, name, active) =>
          (base ?? ActiveIngredient(isActive: true)).copyWith(name: name, isActive: active),
    ),
  );
}

Future<DosageForm?> showDosageFormView(BuildContext context, {bool forSelection = true}) {
  final l10n = context.l10n;
  return showDefinitionDialog<DosageForm>(
    context,
    forSelection: forSelection,
    adapter: DefinitionAdapter(
      title: l10n.dosageForm_listDialogTitle,
      selectTitle: l10n.dosageForm_listDialogTitle,
      icon: PhosphorIcons.pill(),
      fetch: context.read<GetDosageFormsUseCase>().call,
      create: context.read<CreateDosageFormUseCase>().call,
      update: context.read<UpdateDosageFormUseCase>().call,
      delete: context.read<DeleteDosageFormUseCase>().call,
      idOf: (e) => e.id,
      nameOf: (e) => e.name ?? '-',
      isActiveOf: (e) => e.isActive,
      build: (base, name, active) => (base ?? DosageForm(isActive: true)).copyWith(name: name, isActive: active),
    ),
  );
}

Future<DrugClass?> showDrugClassDialog(BuildContext context, {bool forSelection = false}) {
  final l10n = context.l10n;
  return showDefinitionDialog<DrugClass>(
    context,
    forSelection: forSelection,
    adapter: DefinitionAdapter(
      title: l10n.drugClass_dialogTitle,
      selectTitle: l10n.drugClass_dialogSelectTitle,
      icon: PhosphorIcons.squaresFour(),
      fetch: context.read<GetDrugClassUseCase>().call,
      create: context.read<CreateDrugClassUseCase>().call,
      update: context.read<UpdateDrugClassUseCase>().call,
      delete: context.read<DeleteDrugClassUseCase>().call,
      idOf: (e) => e.id,
      nameOf: (e) => e.name ?? '-',
      isActiveOf: (e) => e.isActive,
      build: (base, name, active) => (base ?? DrugClass(isActive: true)).copyWith(name: name, isActive: active),
    ),
  );
}

Future<DrugType?> showDrugTypeDialog(BuildContext context, {bool forSelection = false}) {
  final l10n = context.l10n;
  return showDefinitionDialog<DrugType>(
    context,
    forSelection: forSelection,
    adapter: DefinitionAdapter(
      title: l10n.drugType_dialogTitle,
      selectTitle: l10n.drugType_dialogSelectTitle,
      icon: PhosphorIcons.tag(),
      fetch: context.read<GetDrugTypesUseCase>().call,
      create: context.read<CreateDrugTypeUseCase>().call,
      update: context.read<UpdateDrugTypeUseCase>().call,
      delete: context.read<DeleteDrugTypeUseCase>().call,
      idOf: (e) => e.id,
      nameOf: (e) => e.name ?? '-',
      isActiveOf: (e) => e.isActive,
      build: (base, name, active) => (base ?? DrugType(isActive: true)).copyWith(name: name, isActive: active),
    ),
  );
}

Future<Unit?> showUnitView(BuildContext context, {bool forSelection = true}) {
  final l10n = context.l10n;
  return showDefinitionDialog<Unit>(
    context,
    forSelection: forSelection,
    adapter: DefinitionAdapter(
      title: l10n.unit_dialogTitle,
      selectTitle: l10n.unit_dialogTitle,
      icon: PhosphorIcons.ruler(),
      fetch: context.read<GetUnitsUseCase>().call,
      create: context.read<CreateUnitUseCase>().call,
      update: context.read<UpdateUnitUseCase>().call,
      delete: context.read<DeleteUnitUseCase>().call,
      idOf: (e) => e.id,
      nameOf: (e) => e.name ?? '-',
      // Durumu boş gelen birim aktif sayılır (önceki listede de seçilebiliyordu).
      isActiveOf: (e) => e.status != Status.passive,
      build: (base, name, active) =>
          (base ?? Unit()).copyWith(name: name, status: active ? Status.active : Status.passive),
    ),
  );
}

Future<MaterialType?> showMaterialTypeDialog(BuildContext context, {bool forSelection = false}) {
  final l10n = context.l10n;
  return showDefinitionDialog<MaterialType>(
    context,
    forSelection: forSelection,
    adapter: DefinitionAdapter(
      title: l10n.materialType_dialogTitle,
      selectTitle: l10n.materialType_dialogSelectTitle,
      icon: PhosphorIcons.package(),
      fetch: context.read<GetMaterialTypesUseCase>().call,
      create: context.read<CreateMaterialTypeUseCase>().call,
      update: context.read<UpdateMaterialTypeUseCase>().call,
      delete: context.read<DeleteMaterialTypeUseCase>().call,
      idOf: (e) => e.id,
      nameOf: (e) => e.name ?? '-',
      isActiveOf: (e) => e.isActive,
      build: (base, name, active) => (base ?? MaterialType(isActive: true)).copyWith(name: name, isActive: active),
    ),
  );
}
