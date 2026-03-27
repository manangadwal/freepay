import 'package:flutter/material.dart';
import 'globals.dart';
import 'lang_chip.dart';

class PayHomeWidget extends StatelessWidget {
  final bool camGranted;
  final VoidCallback onInitScan;
  final VoidCallback onReqCam;
  final VoidCallback onPickGalleryQr;
  final VoidCallback onGotoManual;
  const PayHomeWidget(
      {super.key,
      required this.camGranted,
      required this.onInitScan,
      required this.onReqCam,
      required this.onPickGalleryQr,
      required this.onGotoManual});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: SingleChildScrollView(
            child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Row(children: [
            Icon(Icons.flash_on, size: 28),
            SizedBox(width: 6),
            Text('FreePay',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1)),
          ]),
          const LangChip(),
        ]),
        const SizedBox(height: 48),
        Text(t('send_money'),
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5)),
        const SizedBox(height: 20),
        _tile(Icons.qr_code_scanner, t('scan_qr'), t('scan_qr_sub'), () {
          if (camGranted) {
            onInitScan();
          } else {
            onReqCam();
          }
        }),
        const SizedBox(height: 12),
        _tile(Icons.image, t('pick_from_gallery'), t('pick_from_gallery_sub'),
            onPickGalleryQr),
        const SizedBox(height: 12),
        _tile(
            Icons.alternate_email, t('upi_id'), t('upi_id_sub'), onGotoManual),
        const SizedBox(height: 24),
        Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(t('internet_free'),
                style: const TextStyle(
                    fontSize: 12, color: Colors.grey, height: 1.5))),
      ]),
    )));
  }

  Widget _tile(IconData ic, String label, String sub, VoidCallback onTap) {
    return InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              color: Colors.white),
          child: Row(children: [
            Container(
                width: 44,
                height: 44,
                color: Colors.grey.shade100,
                child: Icon(ic, size: 22, color: Colors.black)),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ])),
            const Icon(Icons.arrow_forward, size: 18),
          ]),
        ));
  }
}
