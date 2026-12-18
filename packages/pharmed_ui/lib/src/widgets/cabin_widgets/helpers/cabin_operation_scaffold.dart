// Kabin işlem ekranlarının (atama, dolum, sayım, arıza) ortak layout iskeleti.
// Sol / Orta / Sağ panel yapısını ve boyutlarını tek noktada yönetir.
//
// KULLANIM:
//   CabinOperationScaffold(
//     leftPanel: MasterCabinOverviewPanel(...),
//     centerPanel: DrawerDetailPanel(...),
//     rightPanel: OperationPanelBase(...),
//   )
//
// Sınıf: Class B

import 'package:flutter/material.dart';

class CabinOperationScaffold extends StatelessWidget {
  const CabinOperationScaffold({
    super.key,
    required this.leftPanel,
    required this.centerPanel,
    required this.rightPanel,
    this.leftPanelWidth = _defaultLeftWidth,
    this.rightPanelWidth = _defaultRightWidth,
    this.spacing = _defaultSpacing,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget leftPanel;
  final Widget centerPanel;
  final Widget rightPanel;

  final double leftPanelWidth;
  final double rightPanelWidth;
  final double spacing;
  final EdgeInsets padding;

  static const double _defaultLeftWidth = 300;
  static const double _defaultRightWidth = 350;
  static const double _defaultSpacing = 20;

  // Claude Design B01: sol sabit, orta ve sağ esnek (orta : sağ = 5 : 6).
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: leftPanelWidth, child: leftPanel),
        SizedBox(width: spacing),
        Expanded(flex: 5, child: centerPanel),
        SizedBox(width: spacing),
        Expanded(flex: 6, child: ConstrainedBox(constraints: BoxConstraints(minWidth: rightPanelWidth), child: rightPanel)),
      ],
    );
  }
}
