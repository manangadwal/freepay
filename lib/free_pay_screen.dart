import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'ussd_service.dart';
import 'transaction_history.dart';
import 'globals.dart';
import 'confetti.dart';
import 'confetti_mixin.dart';
import 'pay_home.dart';
import 'pay_manual.dart';
import 'pay_scanner.dart';
import 'pay_overlay.dart';
import 'pay_helpers.dart';

enum PaymentInputMode { home, scanner, manual }

class FreePayScreen extends StatefulWidget {
  const FreePayScreen({super.key});
  @override
  State<FreePayScreen> createState() => _FreePayScreenState();
}

class _FreePayScreenState extends State<FreePayScreen> with ConfettiMixin {
  bool _camGranted = false;
  bool _checking = false;
  MobileScannerController? _scanCtrl;
  PaymentInputMode _mode = PaymentInputMode.home;
  bool _paying = false;
  UssdSessionStatus _status = UssdSessionStatus.idle;
  String _msg = '';
  StreamSubscription<UssdStatusUpdate>? _sub;
  String _lastUpi = '';
  String _lastAmt = '';

  @override
  void initState() {
    super.initState();
    _sub = UssdService.statusStream.listen((u) {
      if (!mounted) return;
      setState(() { _status = u.status; _msg = u.message; });
      if (u.status == UssdSessionStatus.completed) { _onDone(true, u.message); }
      if (u.status == UssdSessionStatus.error) { _onDone(false, u.message); }
    }, onError: (_) {
      if (!mounted) return;
      setState(() { _status = UssdSessionStatus.error; _msg = t('connection_lost'); _paying = false; });
    });
    _checkA11y();
  }

  Future<void> _checkA11y() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('freepay_a11y_prompted_home') ?? false)) {
      await prefs.setBool('freepay_a11y_prompted_home', true);
      if (!(await UssdService.isAccessibilityEnabled()) && mounted) showAccessDlg(context);
    }
  }

  @override
  void dispose() { _sub?.cancel(); _scanCtrl?.dispose(); super.dispose(); }

  Future<void> _onDone(bool ok, String msg) async {
    await TransactionHistory.add(Transaction(id: 'FP${DateTime.now().millisecondsSinceEpoch}',
      upiId: _lastUpi, amount: _lastAmt, status: ok ? 'success' : 'failed', message: msg, timestamp: DateTime.now()));
    historyRefresh.value++;
    if (!mounted) return;
    if (ok) boomConfetti(context);
  }

  Future<void> _reqCam() async {
    setState(() => _checking = true);
    final s = await Permission.camera.request();
    setState(() { _camGranted = s.isGranted; _checking = false; });
    if (s.isGranted) _initScan();
  }

  void _initScan() {
    _scanCtrl?.dispose();
    _scanCtrl = MobileScannerController(detectionSpeed: DetectionSpeed.normal, facing: CameraFacing.back);
    setState(() => _mode = PaymentInputMode.scanner);
  }

  void _onQr(BarcodeCapture c) {
    if (c.barcodes.isEmpty) return;
    final r = c.barcodes.first.rawValue;
    if (r == null || r.isEmpty) return;
    _scanCtrl?.stop();
    final upi = parseUpi(r);
    if (upi == null) { showSnack(context, t('invalid_qr')); _scanCtrl?.start(); return; }
    showPaySheet(context, upi, _initPay, () { if (!_paying && _mode == PaymentInputMode.scanner) _scanCtrl?.start(); });
  }

  Future<void> _initPay(String upi, String amt) async {
    final p = await Permission.phone.request();
    if (!p.isGranted) { if (mounted) showSnack(context, t('phone_perm')); return; }
    if (!(await UssdService.isAccessibilityEnabled())) { if (mounted) showAccessDlg(context); return; }
    _lastUpi = upi; _lastAmt = amt;
    setState(() { _paying = true; _status = UssdSessionStatus.inProgress; _msg = 'Dialing *99#...'; });
    try { await UssdService.initiatePayment(upiId: upi, amount: amt); }
    on UssdException catch (e) { setState(() { _paying = false; _status = UssdSessionStatus.error; _msg = e.message; }); if (mounted) showSnack(context, e.message); }
    catch (_) { setState(() { _paying = false; _status = UssdSessionStatus.error; _msg = t('unexpected_error'); }); if (mounted) showSnack(context, t('could_not_init')); }
  }

  void _dismiss() { stopConfetti(); setState(() { _paying = false; _status = UssdSessionStatus.idle; _msg = ''; _mode = PaymentInputMode.home; }); }

  void _paySheetManual(String upi) => showPaySheet(context, upi, _initPay, () {});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(valueListenable: langNotifier, builder: (_, __, ___) {
      return Scaffold(body: Stack(children: [
        if (_checking) const Center(child: CircularProgressIndicator(color: Colors.black))
        else if (_mode == PaymentInputMode.home) PayHomeWidget(camGranted: _camGranted, onInitScan: _initScan, onReqCam: _reqCam,
          onPickGalleryQr: () => pickGalleryQr(context, _paySheetManual), onGotoManual: () => setState(() => _mode = PaymentInputMode.manual))
        else if (_mode == PaymentInputMode.scanner) _camGranted ? PayScannerWidget(scanCtrl: _scanCtrl, onDetect: _onQr, onClose: () { _scanCtrl?.stop(); setState(() => _mode = PaymentInputMode.home); })
          : CamDeniedWidget(onReqCam: _reqCam, onBack: () => setState(() => _mode = PaymentInputMode.home))
        else PayManualWidget(onBack: () => setState(() => _mode = PaymentInputMode.home), onPaySheet: _paySheetManual),
        if (_paying) PayOverlayWidget(status: _status, msg: _msg, lastAmt: _lastAmt, lastUpi: _lastUpi, onDismiss: _dismiss),
        if (confetti.isNotEmpty) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: ConfettiPainter(confetti)))),
      ]));
    });
  }
}