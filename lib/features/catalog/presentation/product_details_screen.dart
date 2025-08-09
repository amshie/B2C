import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../data/catalog_repository.dart';
import '../domain/product.dart';
import '../../../common/services/api_client.dart';
import '../../cart/application/cart_controller.dart';
import '../../auth/application/auth_controller.dart';

final productProvider = FutureProvider.family<Product, String>((ref, id) async {
  final repo = CatalogRepository(ref.read(apiClientProvider));
  return repo.fetchProductById(id);
});

class ProductDetailsScreen extends ConsumerWidget {
  const ProductDetailsScreen({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final asyncProduct = ref.watch(productProvider(productId));

    return AppScaffold(
      title: t.catalog_title,
      body: asyncProduct.when(
        data: (p) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Hero(
                tag: 'p_${p.id}',
                child: CachedNetworkImage(imageUrl: p.imageUrl, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
            Text(p.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(p.price.toStringAsFixed(2), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Text(p.description ?? ''),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.read(cartControllerProvider.notifier).addItemFromProduct(p);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.cart_added)));
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(t.add_to_cart),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
