import 'package:intl/intl.dart';

abstract final class Formatters {
  static String meetingDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }

  static String participantCount(int count) {
    if (count == 1) return '1 participant';
    return '$count participants';
  }

  static String fileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  static String meetingCode(String code) {
    if (code.length <= 3) return code;
    final buffer = StringBuffer();
    for (var i = 0; i < code.length; i++) {
      if (i > 0 && i % 3 == 0) buffer.write('-');
      buffer.write(code[i]);
    }
    return buffer.toString();
  }

  static String numberCompact(int number) {
    if (number < 1000) return number.toString();
    return NumberFormat.compact().format(number);
  }

  static String percentage(double value) {
    return '${(value * 100).toStringAsFixed(0)}%';
  }
}
