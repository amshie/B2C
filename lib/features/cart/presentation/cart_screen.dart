import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../application/cart_controller.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final cart = ref.watch(cartControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(t.cart_title)),
      body: cart.items.isEmpty
          ? Center(child: Text(t.cart_empty))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cart.items.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, i) {
                final it = cart.items[i];
                return Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(imageUrl: it.imageUrl, width: 64, height: 64, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(it.name, maxLines: 2, overflow: TextOverflow.ellipsis)),
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => ref.read(cartControllerProvider.notifier).updateQty(it.sku, it.qty - 1),
                    ),
                    Text('${it.qty}'),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => ref.read(cartControllerProvider.notifier).updateQty(it.sku, it.qty + 1),
                    ),
                    const SizedBox(width: 8),
                    Text(it.lineTotal.toStringAsFixed(2)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref.read(cartControllerProvider.notifier).remove(it.sku),
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: Text('${t.cart_subtotal}: ${cart.subtotal.toStringAsFixed(2)}')),
                    FilledButton(
                      onPressed: () => context.push('/checkout/address'),
                      child: Text(t.checkout),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
