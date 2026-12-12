import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Banner / toast / dialog için ton → varsayılan ikon.
IconData medToneIcon(MedTone tone) => switch (tone) {
  MedTone.success => Icons.check_circle_rounded,
  MedTone.warning => Icons.warning_amber_rounded,
  MedTone.error => Icons.error_rounded,
  MedTone.info => Icons.info_rounded,
  MedTone.neutral => Icons.info_outline_rounded,
};
