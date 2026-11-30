import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../core/core.dart';
import '../notifier/refund_report_notifier.dart';

part 'table_view.dart';

/// [SWREQ-MGR-REPORT-REFUND-001] İade raporları ekranı (#305).
class RefundReportScreen extends StatelessWidget {
  const RefundReportScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          RefundReportNotifier(getStationsUseCase: context.read(), getRefundReportsUseCase: context.read())
            ..getStations(),
      child: MedResponsiveLayout(
        mobile: MedMobileLayout(),
        tablet: MedTabletLayout(),
        desktop: MedDesktopLayout(
          menu: menu,
          child: Consumer<RefundReportNotifier>(builder: (context, notifier, _) => _TableView(notifier: notifier)),
        ),
      ),
    );
  }
}
