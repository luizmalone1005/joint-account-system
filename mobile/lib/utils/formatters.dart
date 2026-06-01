import 'package:intl/intl.dart';

String formatAmount(dynamic amount) {
  if (amount == null) return 'GHS 0.00';
  final n = amount is num ? amount.toDouble() : double.tryParse(amount.toString()) ?? 0.0;
  return NumberFormat.currency(locale: 'en_GH', symbol: 'GHS ', decimalDigits: 2).format(n);
}

String formatDate(String? dateStr) {
  if (dateStr == null) return '—';
  try {
    final dt = DateTime.parse(dateStr).toLocal();
    return DateFormat('dd MMM yyyy, h:mm a').format(dt);
  } catch (_) { return dateStr; }
}

String formatDateShort(String? dateStr) {
  if (dateStr == null) return '—';
  try {
    final dt = DateTime.parse(dateStr).toLocal();
    return DateFormat('dd MMM yyyy').format(dt);
  } catch (_) { return dateStr ?? '—'; }
}
