import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'globals.dart';
class PayScannerWidget extends StatelessWidget {
  final MobileScannerController? scanCtrl;
  final Function(BarcodeCapture) onDetect;
  final VoidCallback onClose;
  const PayScannerWidget({super.key, required this.scanCtrl, required this.onDetect, required this.onClose});
  @override
  Widget build(BuildContext context) {
    if (scanCtrl == null) return Container();
    return Stack(children: [
      MobileScanner(controller: scanCtrl!, onDetect: onDetect,
        errorBuilder: (_, __, ___) => const Center(child: Text('Camera error', style: TextStyle(color: Colors.white)))),
      LayoutBuilder(builder: (_, c) {
        final s = (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight) * 0.7;
        return Stack(children: [
          Container(color: Colors.black.withValues(alpha: 0.65)),
          Center(child: ClipRect(child: SizedBox(width: s, height: s,
            child: ColorFiltered(colorFilter: const ColorFilter.mode(Colors.transparent, BlendMode.clear),
              child: Container(color: Colors.black))))),
          Center(child: Container(width: s, height: s, decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 2)))),
        ]);
      }),
      Positioned(top: 0, left: 0, right: 0, child: SafeArea(child: Padding(
        padding: const EdgeInsets.all(16), child: Row(children: [
          Container(color: Colors.white, child: IconButton(icon: const Icon(Icons.close, size: 22), onPressed: onClose)),
        ]),
      ))),
      Positioned(bottom: 48, left: 0, right: 0, child: Text(t('point_qr'), textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600))),
    ]);
  }
}
class CamDeniedWidget extends StatelessWidget {
  final VoidCallback onReqCam;
  final VoidCallback onBack;
  const CamDeniedWidget({super.key, required this.onReqCam, required this.onBack});
  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.camera_alt_outlined, size: 56), const SizedBox(height: 20),
        Text(t('camera_required'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8), Text(t('camera_body'), style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 40),
        SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
          onPressed: onReqCam, style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const RoundedRectangleBorder(), elevation: 0),
          child: Text(t('retry'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        )),
        const SizedBox(height: 12),
        TextButton(onPressed: onBack, child: Text(t('back'), style: const TextStyle(color: Colors.black))),
      ]),
    ));
  }
}