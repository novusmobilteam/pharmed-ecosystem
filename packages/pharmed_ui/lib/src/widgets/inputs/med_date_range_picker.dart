import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// Tarih aralığı seçimi ve gösterimi
// [SWREQ-UI-TABLE-002]
//
// Araç çubuğundaki MedDateRangeButton'a dokununca açılan takvim (yalnızca
// takvim; dokunmatik kioskta metinle tarih girme kapalı) ve düğme metni:
//   aynı gün, bugün   → "Bugün · 8 Aralık 2026"
//   aynı ay           → "1 – 8 Aralık 2026"
//   farklı ay / yıl   → "28 Kasım – 8 Aralık 2026" / "28 Ara 2025 – 8 Oca 2026"
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

Future<DateTimeRange?> showMedDateRangePicker(
  BuildContext context, {
  DateTimeRange? initial,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final now = DateTime.now();
  final last = lastDate ?? now;
  return showDateRangePicker(
    context: context,
    firstDate: firstDate ?? DateTime(now.year - 2),
    lastDate: last,
    initialDateRange: initial == null || initial.end.isAfter(last) ? null : initial,
    initialEntryMode: DatePickerEntryMode.calendarOnly,
    barrierColor: MedColors.scrim,
    builder: (context, child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 640),
        child: ClipRRect(
          borderRadius: MedRadius.xlAll,
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(
                context,
              ).colorScheme.copyWith(primary: MedColors.blue, onPrimary: Colors.white, surface: MedColors.surface),
              datePickerTheme: DatePickerThemeData(
                backgroundColor: MedColors.surface,
                headerBackgroundColor: MedColors.blue,
                headerForegroundColor: Colors.white,
                rangeSelectionBackgroundColor: MedColors.blueLight,
                dayStyle: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15),
              ),
            ),
            child: child!,
          ),
        ),
      ),
    ),
  );
}

/// Aralığı araç çubuğu metnine çevirir. [todayLabel] "Bugün" (l10n).
String medFormatDateRange(BuildContext context, DateTimeRange range, {String? todayLabel}) {
  final locale = Localizations.localeOf(context).toString();
  final full = DateFormat('d MMMM y', locale);
  final s = range.start;
  final e = range.end;
  final now = DateTime.now();
  bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  if (sameDay(s, e)) {
    final label = full.format(s);
    return sameDay(s, now) && todayLabel != null ? '$todayLabel · $label' : label;
  }
  if (s.year == e.year && s.month == e.month) return '${s.day} – ${full.format(e)}';
  if (s.year == e.year) return '${DateFormat('d MMMM', locale).format(s)} – ${full.format(e)}';
  final short = DateFormat('d MMM y', locale);
  return '${short.format(s)} – ${short.format(e)}';
}
