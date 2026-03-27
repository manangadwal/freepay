import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'globals.dart';
class LangChip extends StatelessWidget {
  const LangChip({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (_, lang, __) {
        return GestureDetector(
          onTap: () async {
            final next = lang == 'en' ? 'hi' : 'en';
            langNotifier.value = next;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('freepay_lang', next);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.translate, size: 16),
              const SizedBox(width: 6),
              Text(lang == 'en' ? 'हिंदी' : 'English',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
        );
      },
    );
  }
}