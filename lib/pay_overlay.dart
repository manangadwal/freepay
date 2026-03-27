import 'package:flutter/material.dart';
import 'globals.dart';
import 'ussd_service.dart';
import 'receipt_screen.dart';
import 'transaction_history.dart';
class PayOverlayWidget extends StatelessWidget {
  final UssdSessionStatus status;
  final String msg;
  final String lastAmt;
  final String lastUpi;
  final VoidCallback onDismiss;
  const PayOverlayWidget({super.key, required this.status, required this.msg, required this.lastAmt, required this.lastUpi, required this.onDismiss});
  @override
  Widget build(BuildContext context) {
    if (status == UssdSessionStatus.completed || status == UssdSessionStatus.error) return _result(context);
    return Container(color: Colors.white.withValues(alpha: 0.97),
      child: Center(child: status == UssdSessionStatus.waitingMpin ? _mpin() : _progress()));
  }
  Widget _mpin() {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(padding: const EdgeInsets.all(28), color: Colors.black,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.lock_outline, color: Colors.white, size: 44), const SizedBox(height: 20),
          Text(t('enter_mpin'), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          Text(t('mpin_instruction'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 14, height: 1.5)),
          const SizedBox(height: 24),
          TextButton(onPressed: onDismiss, child: Text(t('cancel_payment'), style: const TextStyle(color: Colors.white38, fontSize: 14))),
        ])));
  }
  Widget _result(BuildContext context) {
    final ok = status == UssdSessionStatus.completed;
    return Container(color: Colors.white, child: SafeArea(child: Center(
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 80, height: 80, color: ok ? Colors.black : Colors.red,
              child: Icon(ok ? Icons.check : Icons.close, color: Colors.white, size: 44)),
          const SizedBox(height: 28),
          Text('₹$lastAmt', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -2)),
          const SizedBox(height: 8),
          Text(ok ? t('payment_successful') : t('payment_failed'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ok ? Colors.black : Colors.red)),
          const SizedBox(height: 4), Text('to $lastUpi', style: const TextStyle(fontSize: 13, color: Colors.grey)),
          if (!ok && msg.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), color: Colors.red.shade50,
              child: Text(msg, style: TextStyle(fontSize: 13, color: Colors.red.shade700, height: 1.4), textAlign: TextAlign.center)),
          ],
          const SizedBox(height: 40),
          SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              final txns = await TransactionHistory.getAll();
              if (txns.isNotEmpty) { nav.push(MaterialPageRoute(builder: (_) => ReceiptScreen(txn: txns.first))); }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white, shape: const RoundedRectangleBorder(), elevation: 0),
            child: Text(t('view_receipt'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          )),
          const SizedBox(height: 12),
          TextButton(onPressed: onDismiss, child: Text(t('done'), style: const TextStyle(color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w600))),
        ])),
    )));
  }
  Widget _progress() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(width: 52, height: 52, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3)),
      const SizedBox(height: 28),
      Text(t('processing'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
      const SizedBox(height: 10), Text(msg, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.grey)),
    ]);
  }
}