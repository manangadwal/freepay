import 'package:flutter/material.dart';
import 'globals.dart';
class PayManualWidget extends StatelessWidget {
  final VoidCallback onBack;
  final Function(String) onPaySheet;
  const PayManualWidget({super.key, required this.onBack, required this.onPaySheet});
  @override
  Widget build(BuildContext context) {
    final ctrl = TextEditingController();
    final fk = GlobalKey<FormState>();
    return SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: Row(children: [
        IconButton(icon: const Icon(Icons.arrow_back), onPressed: onBack),
        Text(t('enter_details'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      ])),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Form(key: fk, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 32),
          TextFormField(
            controller: ctrl, keyboardType: TextInputType.emailAddress,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              labelText: t('upi_or_phone'), hintText: t('upi_hint'), floatingLabelBehavior: FloatingLabelBehavior.always,
              border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
              focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Colors.black, width: 2)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: Colors.grey.shade300)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            ),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return t('required_field');
              final x = v.trim();
              if (!RegExp(r'^\d{10}$').hasMatch(x) && !x.contains('@')) return t('invalid_input');
              return null;
            },
          ),
          const SizedBox(height: 32),
          SizedBox(height: 56, child: ElevatedButton(
            onPressed: () {
              if (fk.currentState!.validate()) {
                var inp = ctrl.text.trim();
                if (RegExp(r'^\d{10}$').hasMatch(inp)) { inp = '$inp@upi'; }
                onPaySheet(inp);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(), elevation: 0),
            child: Text(t('continue_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          )),
        ])),
      )),
    ]));
  }
}