import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../application/checkout_controller.dart';

class CheckoutPaymentScreen extends ConsumerStatefulWidget {
  const CheckoutPaymentScreen({super.key});
  @override
  ConsumerState<CheckoutPaymentScreen> createState() => _CheckoutPaymentScreenState();
}

class _CheckoutPaymentScreenState extends ConsumerState<CheckoutPaymentScreen> {
  PaymentMethod _method = PaymentMethod.cod;
  final _extRef = TextEditingController();
  File? _receipt;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.payment_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.cod,
            groupValue: _method,
            title: Text(t.payment_cod),
            onChanged: (v) => setState(() => _method = v!),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.walletLocal,
            groupValue: _method,
            title: Text(t.payment_wallet),
            onChanged: (v) => setState(() => _method = v!),
          ),
          if (_method == PaymentMethod.walletLocal) ...[
            const SizedBox(height: 12),
            TextField(controller: _extRef, decoration: InputDecoration(labelText: t.payment_wallet_ref)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(_receipt == null ? t.payment_wallet_receipt_placeholder : t.payment_wallet_receipt_selected)),
                OutlinedButton(
                  onPressed: () async {
                    final p = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (p != null) setState(() => _receipt = File(p.path));
                  },
                  child: Text(t.choose_file),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              ref.read(checkoutControllerProvider.notifier).setPaymentMethod(_method);
              if (_method == PaymentMethod.walletLocal) {
                ref.read(checkoutControllerProvider.notifier).setWalletData(
                      extRef: _extRef.text,
                      receipt: _receipt,
                    );
              }
              context.push('/checkout/summary');
            },
            child: Text(t.next),
          ),
        ],
      ),
    );
  }
}
