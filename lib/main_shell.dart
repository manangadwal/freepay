import 'package:flutter/material.dart';
import 'globals.dart';
import 'free_pay_screen.dart';
import 'history_screen.dart';
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int _tab = 0;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(valueListenable: langNotifier, builder: (_, __, ___) {
      return Scaffold(
        body: IndexedStack(index: _tab, children: const [FreePayScreen(), HistoryScreen()]),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.black12, width: 1))),
          child: BottomNavigationBar(
            currentIndex: _tab, onTap: (i) => setState(() => _tab = i),
            backgroundColor: Colors.white, selectedItemColor: Colors.black,
            unselectedItemColor: Colors.grey, type: BottomNavigationBarType.fixed, elevation: 0,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            items: [
              BottomNavigationBarItem(icon: const Icon(Icons.flash_on), label: t('pay')),
              BottomNavigationBarItem(icon: const Icon(Icons.receipt_long), label: t('history')),
            ],
          ),
        ),
      );
    });
  }
}