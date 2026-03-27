import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'transaction_history.dart';
import 'globals.dart';
import 'lang_chip.dart';
import 'receipt_screen.dart';
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}
class _HistoryScreenState extends State<HistoryScreen> {
  List<Transaction> _txns = [];
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
    historyRefresh.addListener(_load);
  }
  @override
  void dispose() {
    historyRefresh.removeListener(_load);
    super.dispose();
  }
  Future<void> _load() async {
    final txns = await TransactionHistory.getAll();
    if (!mounted) return;
    setState(() { _txns = txns; _loading = false; });
  }
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(valueListenable: langNotifier, builder: (_, __, ___) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0, surfaceTintColor: Colors.transparent,
          title: Text(t('history'), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, letterSpacing: -0.5)),
          actions: [
            const LangChip(), const SizedBox(width: 8),
            if (_txns.isNotEmpty) IconButton(icon: const Icon(Icons.delete_outline, size: 22),
              onPressed: () async {
                final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                  shape: const RoundedRectangleBorder(), title: Text(t('clear_history')), content: Text(t('clear_confirm')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'), style: const TextStyle(color: Colors.grey))),
                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t('clear'), style: const TextStyle(color: Colors.red))),
                  ],
                ));
                if (ok == true) { await TransactionHistory.clear(); _load(); }
              }),
          ],
        ),
        body: _loading ? const Center(child: CircularProgressIndicator(color: Colors.black))
            : _txns.isEmpty ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.receipt_long, size: 56, color: Colors.grey),
                const SizedBox(height: 16),
                Text(t('no_transactions'), style: const TextStyle(fontSize: 16, color: Colors.grey)),
              ]))
            : RefreshIndicator(color: Colors.black, onRefresh: _load,
                child: ListView.separated(padding: const EdgeInsets.all(20), itemCount: _txns.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _txnCard(_txns[i]),
                )),
      );
    });
  }
  Widget _txnCard(Transaction txn) {
    final ok = txn.status == 'success';
    final d = DateFormat('dd MMM, hh:mm a').format(txn.timestamp);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReceiptScreen(txn: txn))),
      child: Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.grey.shade50, border: Border.all(color: Colors.grey.shade200)),
        child: Row(children: [
          Container(width: 40, height: 40, color: ok ? Colors.black : Colors.red.shade50,
              child: Icon(ok ? Icons.check : Icons.close, color: ok ? Colors.white : Colors.red, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(txn.upiId, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14), overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4), Text(d, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ])),
          Text('₹${txn.amount}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: ok ? Colors.black : Colors.red)),
        ]),
      ),
    );
  }
}