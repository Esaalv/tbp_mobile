import 'package:intl/intl.dart';

String formatDateTime(String? value) {
  if (value == null || value.isEmpty) {
    return '-';
  }

  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    return value;
  }

  return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(parsed.toLocal());
}

String formatDateOnly(String? value) {
  if (value == null || value.isEmpty) {
    return '-';
  }

  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    return value;
  }

  return DateFormat('dd MMM yyyy', 'id_ID').format(parsed.toLocal());
}

String formatTime(String? value) {
  if (value == null || value.isEmpty) {
    return '-';
  }

  final parsed = DateTime.tryParse(value);
  if (parsed != null) {
    return DateFormat('HH:mm', 'id_ID').format(parsed.toLocal());
  }

  return value;
}