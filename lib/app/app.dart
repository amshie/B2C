import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';
import 'theme.dart';
import '../common/services/push_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../common/services/api_client.dart';
import '../features/auth/application/auth_controller.dart';

final localeProvider = StateProvider<Locale?>((_) => null);

final pushServiceProvider = Provider<PushService>((ref) => PushService(ref.read(apiClientProvider)));

class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Handle foreground notification
    });

    ref.read(pushServiceProvider).init();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Beauty',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    );
  }
}
