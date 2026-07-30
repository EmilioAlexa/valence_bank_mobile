import 'package:intl/intl.dart';

extension DateTimeFormatting on DateTime {
  String toLocalDateLabel() => DateFormat.yMMMd().format(toLocal());

  String toLocalTimeLabel() => DateFormat.jm().format(toLocal());

  String toLocalDateTimeLabel() {
    final local = toLocal();
    return '${DateFormat.yMMMd().format(local)} - ${DateFormat.jm().format(local)}';
  }
}
