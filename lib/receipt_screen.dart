import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'transaction_history.dart';
import 'globals.dart';
class ReceiptScreen extends StatelessWidget {
  final Transaction txn;
  const ReceiptScreen({super.key, required this.txn});
  static final GlobalKey _repaintKey = GlobalKey();
  Future<void> _share(BuildContext context) async {
    try {
      final boundary = _repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/freepay_receipt_${txn.id}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)], text: 'FreePay Receipt — ₹${txn.amount} to ${txn.upiId}',
      ));
    } catch (_) {
      if (context.mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not share receipt'))); }
    }
  }
  @override
  Widget build(BuildContext context) {
    final ok = txn.status == 'success';
    final dateStr = DateFormat('dd MMM yyyy, hh:mm a').format(txn.timestamp);
    return ValueListenableBuilder<String>(valueListenable: langNotifier, builder: (_, __, ___) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0, surfaceTintColor: Colors.transparent,
          leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          title: Text(t('receipt'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
          actions: [IconButton(icon: const Icon(Icons.share), onPressed: () => _share(context))],
        ),
        body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(24),
          child: Column(children: [
            RepaintBoundary(key: _repaintKey, child: Container(color: Colors.white, padding: const EdgeInsets.all(24),
              child: Column(children: [
                Container(width: 72, height: 72, color: ok ? Colors.black : Colors.red,
                    child: Icon(ok ? Icons.check : Icons.close, color: Colors.white, size: 40)),
                const SizedBox(height: 24),
                Text('₹${txn.amount}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2)),
                const SizedBox(height: 8),
                Text(ok ? t('payment_successful') : t('payment_failed'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ok ? Colors.black : Colors.red)),
                const SizedBox(height: 32),
                Container(width: double.infinity, padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), color: Colors.grey.shade50),
                  child: Column(children: [
                    _row(t('to'), txn.upiId), const Divider(height: 24),
                    _row(t('date'), dateStr), const Divider(height: 24),
                    _row(t('amount'), '₹${txn.amount}'), const Divider(height: 24),
                    _row(t('status'), ok ? t('success') : t('failed')), const Divider(height: 24),
                    _row(t('txn_id'), txn.id),
                    if (txn.message.isNotEmpty && !ok) ...[const Divider(height: 24), _row(t('reason'), txn.message)],
                  ]),
                ),
                const SizedBox(height: 16),
                Text('FreePay — Offline Payments', style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
              ]),
            )),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: SizedBox(height: 52, child: OutlinedButton.icon(onPressed: () => _share(context),
                icon: const Icon(Icons.share, size: 18), label: Text(t('share_receipt')),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.black, shape: const RoundedRectangleBorder(), side: const BorderSide(color: Colors.black))))),
              const SizedBox(width: 12),
              Expanded(child: SizedBox(height: 52, child: ElevatedButton(onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const RoundedRectangleBorder(), elevation: 0),
                child: Text(t('done'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))))),
            ]),
          ]),
        )),
      );
    });
  }
  Widget _row(String label, String value) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 80, child: Text(label, style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w500))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black), textAlign: TextAlign.right)),
    ]);
  }
}