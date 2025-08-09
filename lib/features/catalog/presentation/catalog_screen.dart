import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../data/catalog_repository.dart';
import '../domain/product.dart';
import '../../auth/application/auth_controller.dart';

final catalogRepoProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.read(apiClientProvider));
});

final productsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final repo = ref.watch(catalogRepoProvider);
  return repo.fetchProducts();
});

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final asyncProducts = ref.watch(productsProvider);

    return AppScaffold(
      title: t.catalog_title,
      actions: [
        IconButton(
          onPressed: () => context.push('/cart'),
          icon: const Icon(Icons.shopping_cart),
        ),
        IconButton(
          onPressed: () => context.push('/login'),
          icon: const Icon(Icons.person),
        )
      ],
      body: asyncProducts.when(
        data: (items) => items.isEmpty
            ? Center(child: Text(t.catalog_empty))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final p = items[i];
                  return ListTile(
                    leading: CircleAvatar(backgroundImage: NetworkImage(p.imageUrl)),
                    title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${p.price.toStringAsFixed(2)}'),
                    onTap: () => context.push('/product/${p.id}'),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
