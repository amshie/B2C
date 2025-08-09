import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../cart/application/cart_controller.dart';
import '../application/checkout_controller.dart';
import '../../../common/services/api_client.dart';
import '../../auth/application/auth_controller.dart';

class CheckoutSummaryScreen extends ConsumerStatefulWidget {
  const CheckoutSummaryScreen({super.key});
  @override
  ConsumerState<CheckoutSummaryScreen> createState() => _CheckoutSummaryScreenState();
}

class _CheckoutSummaryScreenState extends ConsumerState<CheckoutSummaryScreen> {
  bool _processing = false;
  String? _instructions;

  Future<void> _placeOrder() async {
    final cart = ref.read(cartControllerProvider);
    final checkout = ref.read(checkoutControllerProvider);
    final api = ref.read(apiClientProvider).client;
    final t = AppLocalizations.of(context)!;

    setState(() {
      _processing = true;
    });

    try {
      await api.post('/checkout/prepare', data: {
        'items': cart.items.map((i) => {'sku': i.sku, 'qty': i.qty}).toList(),
      });

      final confirm = await api.post('/checkout/confirm', data: {
        'shipping': {
          'type': 'delivery',
          'address': {
            'name': checkout.address?.name,
            'phone': checkout.address?.phone,
            'line1': checkout.address?.line1,
            'city': checkout.address?.city,
          }
        },
        'payment': {'method': checkout.method == PaymentMethod.cod ? 'cod' : 'wallet_local'}
      });

      final orderId = confirm.data['orderId']?.toString();
      final intent = confirm.data['paymentIntent'] as Map<String, dynamic>?;

      ref.read(checkoutControllerProvider.notifier).setOrder(orderId ?? '');
      if (intent != null) {
        ref.read(checkoutControllerProvider.notifier).setIntent(intent['id'].toString());
        setState(() => _instructions = intent['instructions']?.toString());
      }

      if (checkout.method == PaymentMethod.walletLocal && checkout.walletReceipt != null) {
        final form = FormData.fromMap({
          'extRef': checkout.walletExtRef ?? '',
          'receipt': await MultipartFile.fromFile(checkout.walletReceipt!.path, filename: 'receipt.jpg'),
        });
        await api.post('/payments/${intent?['id']}/confirm', data: form);
      }

      ref.read(cartControllerProvider.notifier).clear();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.order_placed)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${t.error}: $e')));
    } finally {
      if (mounted) setState(() {
        _processing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final cart = ref.watch(cartControllerProvider);
    final checkout = ref.watch(checkoutControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.summary_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.summary_items, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...cart.items.map((i) => ListTile(
                title: Text(i.name),
                trailing: Text('${i.qty} × ${i.price.toStringAsFixed(2)}'),
              )),
          const Divider(height: 32),
          Text(t.address_title, style: Theme.of(context).textTheme.titleMedium),
          Text('${checkout.address?.name}\n${checkout.address?.phone}\n${checkout.address?.line1}\n${checkout.address?.city}'),
          const Divider(height: 32),
          Text(t.payment_title, style: Theme.of(context).textTheme.titleMedium),
          Text(checkout.method == PaymentMethod.cod ? t.payment_cod : t.payment_wallet),
          if (_instructions != null) ...[
            const SizedBox(height: 8),
            Text(_instructions!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _processing ? null : _placeOrder,
            child: _processing ? const CircularProgressIndicator() : Text(t.place_order),
          )
        ],
      ),
    );
  }
}
