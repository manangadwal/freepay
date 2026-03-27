import 'dart:async';
import 'package:flutter/services.dart';

enum UssdSessionStatus { idle, inProgress, waitingMpin, completed, error }

class UssdStatusUpdate {
  final UssdSessionStatus status;
  final String message;
  final int? step;
  UssdStatusUpdate({required this.status, required this.message, this.step});
  factory UssdStatusUpdate.fromMap(Map<dynamic, dynamic> map) {
    return UssdStatusUpdate(
      status: _parseStatus(map['status'] as String? ?? 'idle'),
      message: map['message'] as String? ?? '',
      step: map['step'] as int?,
    );
  }
  static UssdSessionStatus _parseStatus(String status) {
    switch (status) {
      case 'in_progress': return UssdSessionStatus.inProgress;
      case 'waiting_mpin': return UssdSessionStatus.waitingMpin;
      case 'completed': return UssdSessionStatus.completed;
      case 'error': return UssdSessionStatus.error;
      case 'initiated': return UssdSessionStatus.inProgress;
      default: return UssdSessionStatus.idle;
    }
  }
}

class UssdService {
  static const _methodChannel = MethodChannel('com.example.flowpay/ussd');
  static const _eventChannel = EventChannel('com.example.flowpay/ussd_status');

  static Stream<UssdStatusUpdate> get statusStream {
    return _eventChannel.receiveBroadcastStream().map((event) {
      if (event is Map) return UssdStatusUpdate.fromMap(event);
      return UssdStatusUpdate(status: UssdSessionStatus.idle, message: 'Unknown event');
    });
  }

  static Future<bool> isAccessibilityEnabled() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>('isAccessibilityEnabled');
      return result ?? false;
    } on PlatformException catch (_) { return false; }
  }

  static Future<void> openAccessibilitySettings() async {
    try { await _methodChannel.invokeMethod('openAccessibilitySettings'); } on PlatformException catch (_) {}
  }

  static Future<Map<String, dynamic>> initiatePayment({required String upiId, required String amount}) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'initiateUssdPayment', {'upiId': upiId, 'amount': amount});
      return Map<String, dynamic>.from(result ?? {});
    } on PlatformException catch (e) {
      throw UssdException(code: e.code, message: e.message ?? 'Unknown error');
    }
  }

  static Future<UssdStatusUpdate> getSessionStatus() async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>('getSessionStatus');
      if (result != null) return UssdStatusUpdate.fromMap(result);
      return UssdStatusUpdate(status: UssdSessionStatus.idle, message: '');
    } on PlatformException catch (_) {
      return UssdStatusUpdate(status: UssdSessionStatus.error, message: 'Failed to get session status');
    }
  }

  static Future<void> cancelSession() async {
    try { await _methodChannel.invokeMethod('cancelSession'); } on PlatformException catch (_) {}
  }
}

class UssdException implements Exception {
  final String code;
  final String message;
  UssdException({required this.code, required this.message});
  @override
  String toString() => 'UssdException($code): $message';
}
