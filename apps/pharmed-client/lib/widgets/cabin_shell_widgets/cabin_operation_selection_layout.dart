import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../screen_title.dart';

class CabinOperationSelectionLayout extends StatelessWidget {
  const CabinOperationSelectionLayout({
    super.key,
    required this.left,
    required this.right,
    this.leftWidth = 320,
    this.footer,
    this.isLoading = false,
    this.flex,
    this.menu,
    this.menuTrailing,
  });

  /// Verilirse üstte ekran başlığı (geri + başlık + açıklama) gösterilir —
  /// M01'de başlık panellerin üstündedir, sağ panelin içinde değil.
  final MenuItem? menu;
  final Widget? menuTrailing;

  final double leftWidth;
  final Widget left;
  final Widget right;
  final Widget? footer;
  final bool isLoading;
  final int? flex;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: MedLoadingIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (menu != null) ...[ScreenTitle(menu: menu!, trailing: menuTrailing), const SizedBox(height: 20)],
        Expanded(
          child: Row(
            spacing: 20.0,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: flex ?? 3, child: left),
              Expanded(flex: 5, child: right),
            ],
          ),
        ),

        if (footer != null) _PanelFooter(child: footer!),
      ],
    );
  }
}

class _PanelFooter extends StatelessWidget {
  const _PanelFooter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1, thickness: 1, color: MedColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: MedSpacing.xl, vertical: MedSpacing.xl),
            child: child,
          ),
        ],
      ),
    );
  }
}
