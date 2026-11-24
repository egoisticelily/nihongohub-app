import 'package:intl/intl.dart';

/// Date/time formatting helpers.
///
/// Views display device-local time; the API stores UTC.
abstract final class DateTimeUtils {
  static final DateFormat _localDateTime = DateFormat('yyyy-MM-dd HH:mm');

  static String formatLocalDateTime(DateTime value) {
    return _localDateTime.format(value.toLocal());
  }
}
