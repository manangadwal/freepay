import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Transaction {
  final String id;
  final String upiId;
  final String amount;
  final String status; // 'success' or 'failed'
  final String message;
  final DateTime timestamp;

  Transaction({
    required this.id,
    required this.upiId,
    required this.amount,
    required this.status,
    required this.message,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'upiId': upiId,
        'amount': amount,
        'status': status,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        upiId: json['upiId'] as String,
        amount: json['amount'] as String,
        status: json['status'] as String,
        message: json['message'] as String? ?? '',
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}

class TransactionHistory {
  static const _key = 'freepay_transactions';

  static Future<List<Transaction>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    return raw.map((e) {
      final map = jsonDecode(e) as Map<String, dynamic>;
      return Transaction.fromJson(map);
    }).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  static Future<void> add(Transaction txn) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.add(jsonEncode(txn.toJson()));
    await prefs.setStringList(_key, raw);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
