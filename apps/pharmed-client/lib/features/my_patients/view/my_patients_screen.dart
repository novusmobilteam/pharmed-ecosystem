import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/widgets/empty_widgets/no_data_view.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../widgets/widgets.dart';

import '../../dashboard/dashboard.dart';
import '../notifier/my_patients_notifier.dart';

// Claude Design C21 — Hastalarım: solda servis hastaları (arama, satır altında
// "Ekle"; listedekiler "Listede" rozetli), sağda kullanıcının listesi (satır
// altında "Çıkar").

BoxDecoration _panelDecoration() => BoxDecoration(
  color: MedColors.surface,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: MedColors.border),
  boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
);

class MyPatientsScreen extends ConsumerStatefulWidget {
  const MyPatientsScreen({super.key, this.cabinRouteContext});

  final CabinRouteContext? cabinRouteContext;

  @override
  ConsumerState<MyPatientsScreen> createState() => MyPatientsScreenState();
}

class MyPatientsScreenState extends ConsumerState<MyPatientsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(myPatientsNotifierProvider).init(widget.cabinRouteContext);
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(myPatientsNotifierProvider);

    if (notifier.isError) {
      return Center(child: EmptyStateWidget(variant: EmptyStateVariant.networkError));
    }

    return Column(
      spacing: 16.0,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScreenTitle(menu: widget.cabinRouteContext!.menu),
        Expanded(
          child: notifier.isInitiallyLoading
              ? const Center(child: MedLoadingIndicator())
              : Row(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 3, child: _ServicePatientsPanel(notifier: notifier)),
                    Expanded(flex: 2, child: _MyPatientsPanel(notifier: notifier)),
                  ],
                ),
        ),
      ],
    );
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({required this.title, required this.subtitle, required this.count, this.highlight = false});

  final String title;
  final String subtitle;
  final int count;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              Text(subtitle, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3)),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: BoxDecoration(
            color: highlight ? MedColors.blueLight : MedColors.surface3,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontFamily: MedFonts.mono,
              fontSize: 13,
              color: highlight ? MedColors.blueText : MedColors.text2,
            ),
          ),
        ),
      ],
    );
  }
}

class _ServicePatientsPanel extends StatelessWidget {
  const _ServicePatientsPanel({required this.notifier});

  final MyPatientsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final myIds = notifier.myPatientHospitalizationIds;
    final list = notifier.filteredHospitalizations;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            title: l10n.myPatients_servicePanelTitle,
            subtitle: l10n.myPatients_servicePanelSubtitle,
            count: notifier.hospitalizations.length,
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: MedSearchField(
              hintText: l10n.patientPicker_searchHint,
              width: 760,
              onChanged: notifier.onSearchChanged,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: list.isEmpty
                ? const EmptyStateWidget(variant: EmptyStateVariant.noResults)
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final h = list[i];
                      final id = h.id;
                      final mine = id != null && myIds.contains(id);
                      final pending = id != null && notifier.isPending(id);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          _PatientCard(
                            hospitalization: h,
                            trailing: mine ? DsStatusPill.tone(label: l10n.myPatients_inList, tone: MedTone.success) : null,
                          ),
                          if (!mine)
                            _RowAction(
                              label: l10n.myPatients_addAction,
                              icon: PhosphorIcons.plus(),
                              primary: true,
                              busy: pending,
                              onTap: () => notifier.addPatient(
                                h,
                                onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MyPatientsPanel extends StatelessWidget {
  const _MyPatientsPanel({required this.notifier});

  final MyPatientsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = notifier.myPatients.where((p) => p.hospitalization != null).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PanelHeader(
            title: l10n.myPatients_myPatientsPanelTitle,
            subtitle: l10n.myPatients_myPanelSubtitle,
            count: mine.length,
            highlight: true,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: mine.isEmpty
                ? Center(
                    child: NoDataView(
                      title: l10n.myPatients_emptyTitle,
                      subtitle: l10n.myPatients_emptyDescription,
                      iconData: PhosphorIcons.userPlus(),
                    ),
                  )
                : ListView.separated(
                    itemCount: mine.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final p = mine[i];
                      final h = p.hospitalization!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          _PatientCard(hospitalization: h),
                          _RowAction(
                            label: l10n.myPatients_removeAction,
                            icon: PhosphorIcons.minus(),
                            busy: h.id != null && notifier.isPending(h.id!),
                            onTap: () => notifier.removePatient(
                              p,
                              onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.hospitalization, this.trailing});

  final Hospitalization hospitalization;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final h = hospitalization;
    final name = h.patient?.fullName ?? '—';
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();
    final room = h.bed?.room?.name ?? h.room?.name;
    final bed = h.bed?.name;
    final meta = [
      h.patient?.protocolNo,
      if (room != null && room.isNotEmpty) l10n.patientCard_room(room),
      if (bed != null && bed.isNotEmpty) l10n.patientCard_bed(bed),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.border),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: MedColors.surface3, shape: BoxShape.circle),
            child: Text(
              initials,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: MedColors.text2,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Kartın altındaki tam genişlik eylem satırı: "+ Ekle" (mavi çerçeve) /
/// "− Çıkar" (gri zemin).
class _RowAction extends StatelessWidget {
  const _RowAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? MedColors.blueText : MedColors.text2;
    return Material(
      color: primary ? MedColors.surface : MedColors.surface2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: primary ? MedColors.blueText : MedColors.border, width: primary ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: busy ? null : onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 10,
            children: [
              busy
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                    )
                  : Icon(icon, size: 16, color: fg),
              Text(
                label,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 15, fontWeight: FontWeight.w600, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
