import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../features/dashboard/presentation/notifier/dashboard_notifier.dart';

/// Ekran başlığı: menü adı ve açıklaması, geri düğmesi, sağda ekran eylemleri.
///
/// Görünüm pharmed_ui [MedPageHeader] (Claude Design rapor ekranları). Geri
/// düğmesi ana sayfaya döner; işlem sürerken gezinme kilitliyse
/// [DashboardNotifier.navigateTo] bunu yok sayar.
class ScreenTitle extends ConsumerWidget {
  const ScreenTitle({super.key, required this.menu, this.trailing, this.actions = const [], this.showBack = true});

  final MenuItem menu;

  /// Başlık satırının en sağında gösterilen widget (ör. Yazdır butonu).
  final Widget? trailing;

  /// Birden fazla eylem için ([trailing] ile birlikte kullanılabilir).
  final List<Widget> actions;

  final bool showBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MedPageHeader(
      title: menu.name.toString(),
      subtitle: menu.description,
      onBack: showBack ? () => ref.read(dashboardNotifierProvider).navigateTo('dashboard') : null,
      actions: [...actions, if (trailing != null) trailing!],
    );
  }
}
