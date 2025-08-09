import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../auth/application/auth_controller.dart';

final orderProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, id) async {
  final res = await ref.read(apiClientProvider).client.get('/orders/$id');
  return Map<String, dynamic>.from(res.data as Map);
});

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.refresh(orderProvider(widget.id));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final asyncOrder = ref.watch(orderProvider(widget.id));
    return asyncOrder.when(
      data: (o) => AppScaffold(
        title: 'Order ${widget.id}',
        body: RefreshIndicator(
          onRefresh: () async => ref.refresh(orderProvider(widget.id)),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('${t.order_status}: ${o['status']}'),
            ],
          ),
        ),
      ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
