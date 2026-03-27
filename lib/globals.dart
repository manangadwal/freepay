import 'package:flutter/material.dart';
import 'strings.dart';
final ValueNotifier<String> langNotifier = ValueNotifier('en');
final ValueNotifier<int> historyRefresh = ValueNotifier(0);
String t(String key) => AppStrings.get(key, langNotifier.value);