import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'globals.dart';
import 'lang_chip.dart';
import 'main_shell.dart';
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;
  static const _icons = [Icons.wifi_off, Icons.no_accounts, Icons.shield_outlined, Icons.auto_awesome];
  List<List<String>> get _pages => [
    [t('onboard_1_title'), t('onboard_1_body')],
    [t('onboard_2_title'), t('onboard_2_body')],
    [t('onboard_3_title'), t('onboard_3_body')],
    [t('onboard_4_title'), t('onboard_4_body')],
  ];
  void _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('freepay_onboarded', true);
    if (!mounted) return;
    Navigator.pushReplacement(context, PageRouteBuilder(
      pageBuilder: (_, __, ___) => const MainShell(),
      transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
      transitionDuration: const Duration(milliseconds: 500),
    ));
  }
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (_, __, ___) {
        final isLast = _page == _pages.length - 1;
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const LangChip(),
                if (!isLast) TextButton(onPressed: _finish, child: Text(t('skip'),
                    style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 14))),
              ],
            )),
            Expanded(child: PageView.builder(
              controller: _pc, onPageChanged: (i) => setState(() => _page = i),
              itemCount: _pages.length,
              itemBuilder: (_, i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 88, height: 88, color: Colors.black,
                      child: Icon(_icons[i], color: Colors.white, size: 44)),
                  const SizedBox(height: 40),
                  Text(_pages[i][0], textAlign: TextAlign.center, style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -1.5, height: 1.15)),
                  const SizedBox(height: 20),
                  Text(_pages[i][1], textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.6)),
                ]),
              ),
            )),
            Padding(padding: const EdgeInsets.fromLTRB(32, 0, 32, 32), child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(_pages.length, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250), width: _page == i ? 24 : 8, height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: _page == i ? Colors.black : Colors.grey.shade300),
              ))),
              const SizedBox(height: 32),
              SizedBox(width: double.infinity, height: 56, child: ElevatedButton(
                onPressed: isLast ? _finish : () => _pc.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeInOut),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(), elevation: 0),
                child: Text(isLast ? t('get_started') : t('next'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              )),
            ])),
          ])),
        );
      },
    );
  }
}