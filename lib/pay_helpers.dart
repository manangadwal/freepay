import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'globals.dart';
import 'ussd_service.dart';

void showSnack(BuildContext context, String m) {
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m, style: const TextStyle(color: Colors.white)),
    backgroundColor: Colors.black, behavior: SnackBarBehavior.floating, shape: const RoundedRectangleBorder(), margin: const EdgeInsets.all(16)));
}

String? parseUpi(String r) {
  try {
    final u = Uri.parse(r);
    if (u.scheme.toLowerCase() != 'upi') return null;
    final pa = u.queryParameters['pa'];
    return (pa != null && pa.isNotEmpty) ? pa : null;
  } catch (_) { return null; }
}

Future<void> pickGalleryQr(BuildContext context, Function(String) onPaySheet) async {
  final picker = ImagePicker();
  final img = await picker.pickImage(source: ImageSource.gallery);
  if (img == null) return;
  final controller = MobileScannerController();
  try {
    final result = await controller.analyzeImage(img.path);
    if (result != null && result.barcodes.isNotEmpty) {
      final raw = result.barcodes.first.rawValue;
      if (raw != null) {
        final upi = parseUpi(raw);
        if (upi != null) { onPaySheet(upi); return; }
      }
    }
    if (context.mounted) { showSnack(context, t('no_qr_found')); }
  } catch (_) {
    if (context.mounted) { showSnack(context, t('no_qr_found')); }
  } finally { controller.dispose(); }
}

void showAccessDlg(BuildContext context) {
  showDialog(context: context, barrierDismissible: false, builder: (ctx) => AlertDialog(
    shape: const RoundedRectangleBorder(), title: Text(t('enable_service'), style: const TextStyle(fontWeight: FontWeight.w900)),
    content: Text(t('accessibility_body')),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text(t('cancel'), style: const TextStyle(color: Colors.grey))),
      ElevatedButton(
        onPressed: () { Navigator.pop(ctx); UssdService.openAccessibilitySettings(); },
        style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const RoundedRectangleBorder()),
        child: Text(t('open_settings')),
      ),
    ],
  ));
}

void showPaySheet(BuildContext context, String upi, Function(String, String) onInitPay, VoidCallback onResumeScan) {
  final ac = TextEditingController();
  final fk = GlobalKey<FormState>();
  showModalBottomSheet(
    context: context, isScrollControlled: true, backgroundColor: Colors.white, shape: const RoundedRectangleBorder(),
    builder: (ctx) => Padding(padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: SingleChildScrollView(child: Padding(padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Form(key: fk, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: Container(width: 48, height: 4, margin: const EdgeInsets.only(bottom: 24), color: Colors.grey.shade300)),
          Text(t('payment'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -1)),
          const SizedBox(height: 24),
          Container(padding: const EdgeInsets.all(16), color: Colors.grey.shade50, child: Row(children: [
            Container(width: 40, height: 40, color: Colors.black, child: const Icon(Icons.person, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('to'), style: TextStyle(fontSize: 10, color: Colors.grey.shade500, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2), Text(upi, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ])),
          ])),
          const SizedBox(height: 20),
          TextFormField(
            controller: ac, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            decoration: const InputDecoration(
              hintText: '0', hintStyle: TextStyle(color: Colors.grey, fontSize: 32, fontWeight: FontWeight.w900),
              prefixText: '₹ ', prefixStyle: TextStyle(fontSize: 32, fontWeight: FontWeight.w900), border: InputBorder.none,
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return t('enter_amount');
              final a = int.tryParse(v);
              if (a == null || a < 1 || a > 10000) return '₹1 – ₹10,000';
              return null;
            },
          ),
          Container(height: 1, color: Colors.grey.shade200), const SizedBox(height: 32),
          SizedBox(height: 56, child: ElevatedButton(
            onPressed: () { if (fk.currentState!.validate()) { Navigator.pop(ctx); onInitPay(upi, ac.text.trim()); } },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const RoundedRectangleBorder(), elevation: 0),
            child: Text(t('pay_now'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 12), Text(t('pay_info'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ])),
      )),
    ),
  ).whenComplete(onResumeScan);
}
