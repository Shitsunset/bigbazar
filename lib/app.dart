import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/presentation/providers/auth_state_provider.dart';
import 'routing/app_router.dart';

class BigBazarApp extends ConsumerStatefulWidget {
  const BigBazarApp({super.key});

  @override
  ConsumerState<BigBazarApp> createState() => _BigBazarAppState();
}

class _BigBazarAppState extends ConsumerState<BigBazarApp> {
  @override
  void initState() {
    super.initState();
    // Восстановление сессии в фоне после первого кадра — не блокирует показ UI.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ref.read(authStateProvider.notifier).getMe().catchError((_, __) {}),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'BigBazar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
