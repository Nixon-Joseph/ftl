import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'features/add/feed_address.dart';
import 'providers.dart';
import 'router.dart';

void main() {
  runApp(const ProviderScope(child: FtlApp()));
}

class FtlApp extends ConsumerStatefulWidget {
  const FtlApp({super.key});

  @override
  ConsumerState<FtlApp> createState() => _FtlAppState();
}

class _FtlAppState extends ConsumerState<FtlApp> {
  StreamSubscription<String>? _shares;

  @override
  void initState() {
    super.initState();
    // A link shared to FTL opens Add feed with it filled in (F1).
    _shares = ref.read(sharedTextProvider).listen((text) {
      final address = firstAddressIn(text);
      if (address != null) {
        ref.read(routerProvider).go(Routes.addWith(address));
      }
    });
  }

  @override
  void dispose() {
    _shares?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FTL',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
