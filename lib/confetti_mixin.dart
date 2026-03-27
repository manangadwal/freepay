import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'confetti.dart';

mixin ConfettiMixin<T extends StatefulWidget> on State<T> {
  List<Particle> confetti = [];
  Timer? confettiTimer;

  void boomConfetti(BuildContext context) {
    final rng = Random();
    final w = MediaQuery.of(context).size.width;
    confetti = List.generate(80, (_) => Particle(
      x: rng.nextDouble() * w, y: -rng.nextDouble() * 200 - 20,
      vx: (rng.nextDouble() - 0.5) * 4, vy: rng.nextDouble() * 4 + 3,
      rotation: rng.nextDouble() * 3.14, rotationSpeed: (rng.nextDouble() - 0.5) * 0.2,
      size: rng.nextDouble() * 8 + 4,
      color: [Colors.black, Colors.grey.shade700, Colors.grey.shade400, Colors.white, Colors.grey.shade200][rng.nextInt(5)],
    ));
    confettiTimer?.cancel();
    confettiTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted) { confettiTimer?.cancel(); return; }
      final h = MediaQuery.of(context).size.height;
      setState(() {
        for (final p in confetti) { p.x += p.vx; p.y += p.vy; p.vy += 0.1; p.rotation += p.rotationSpeed; }
        confetti.removeWhere((p) => p.y > h + 50);
      });
      if (confetti.isEmpty) { confettiTimer?.cancel(); }
    });
  }

  void stopConfetti() {
    confettiTimer?.cancel();
    confetti.clear();
  }

  @override
  void dispose() {
    confettiTimer?.cancel();
    super.dispose();
  }
}
