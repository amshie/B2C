import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../application/checkout_controller.dart';

class CheckoutAddressScreen extends ConsumerStatefulWidget {
  const CheckoutAddressScreen({super.key});
  @override
  ConsumerState<CheckoutAddressScreen> createState() => _CheckoutAddressScreenState();
}

class _CheckoutAddressScreenState extends ConsumerState<CheckoutAddressScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _line1 = TextEditingController();
  final _city = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.address_title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: InputDecoration(labelText: t.address_name)),
          TextField(controller: _phone, decoration: InputDecoration(labelText: t.address_phone), keyboardType: TextInputType.phone),
          TextField(controller: _line1, decoration: InputDecoration(labelText: t.address_line1)),
          TextField(controller: _city, decoration: InputDecoration(labelText: t.address_city)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              ref.read(checkoutControllerProvider.notifier).setAddress(
                    ShippingAddress(name: _name.text, phone: _phone.text, line1: _line1.text, city: _city.text),
                  );
              context.push('/checkout/payment');
            },
            child: Text(t.next),
          )
        ],
      ),
    );
  }
}
