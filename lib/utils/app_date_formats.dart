import 'package:intl/intl.dart';

/// 全局共享的日期格式化器，避免在每个卡片构建时重复创建。
class AppDateFormats {
  AppDateFormats._();

  static final DateFormat shortDate = DateFormat('MM-dd');
  static final DateFormat shortDateTime = DateFormat('MM-dd HH:mm');
  static final DateFormat fullDateTime = DateFormat('yyyy-MM-dd HH:mm');
}
