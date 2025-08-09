import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../common/widgets/app_scaffold.dart';
import '../../auth/application/auth_controller.dart';

final inboxProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
    (ref) async {
  final res = await ref.read(apiClientProvider).client.get('/inbox');
  return (res.data as List).cast<Map<String, dynamic>>();
});

class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final asyncInbox = ref.watch(inboxProvider);
    return asyncInbox.when(
      data: (items) => AppScaffold(
        title: t.inbox_title,
        body: ListView.builder(
          itemCount: items.length,
          itemBuilder: (_, i) => ListTile(
            title: Text(items[i]['title'] ?? ''),
            subtitle: Text(items[i]['body'] ?? ''),
          ),
        ),
      ),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
