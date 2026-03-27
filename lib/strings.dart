
import 'en_strings.dart';
import 'hi_strings.dart';

class AppStrings {
  static String get(String key, String langCode) {
    if (langCode == 'hi') { return hiStrings[key] ?? enStrings[key] ?? key; }
    return enStrings[key] ?? key;
  }
}
