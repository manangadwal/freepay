import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'globals.dart';
import 'splash_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GoogleFonts.pendingFonts([
    GoogleFonts.spaceGrotesk(),
    GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700),
    GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900),
  ]);
  final prefs = await SharedPreferences.getInstance();
  langNotifier.value = prefs.getString('freepay_lang') ?? 'en';
  runApp(const FreePayApp());
}
class FreePayApp extends StatelessWidget {
  const FreePayApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: langNotifier,
      builder: (_, __, ___) {
        return MaterialApp(
          title: 'FreePay',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: const ColorScheme.light(
              primary: Colors.black, onPrimary: Colors.white,
              surface: Colors.white, onSurface: Colors.black,
            ),
            textTheme: GoogleFonts.spaceGroteskTextTheme(),
            useMaterial3: true,
            scaffoldBackgroundColor: Colors.white,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}