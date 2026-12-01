import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';

import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

import 'package:wallet_unsaac/features/wallet/presentation/cubits/balance_cubit.dart';

import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Raíz de la aplicación.
class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.initialThemeMode,
    required this.themePreferences,
    required this.firebaseStatus,
    this.repository,
  });

  final ThemeMode initialThemeMode;
  final ThemePreferences themePreferences;
  final FirebaseStatus firebaseStatus;

  /// Repositorio opcional. Permite inyectar un doble (por ejemplo, uno que
  /// falla) en las pruebas sin Firebase ni red. Si es null, se usa el
  /// repositorio en memoria.
  final WalletRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) => repository ?? InMemoryWalletRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          // Bloc encargado de los movimientos.
          BlocProvider<MovementsBloc>(
            lazy: false,
            create: (context) => MovementsBloc(
              repository: context.read<WalletRepository>(),
            )..add(const MovementsStarted()),
          ),

          // Cubit encargado del tema.
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(
              initialMode: initialThemeMode,
              preferences: themePreferences,
            ),
          ),

          // Cubit anterior del saldo.
          BlocProvider<BalanceCubit>(
            create: (context) => BalanceCubit(
              context.read<WalletRepository>(),
            )..load(),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Wallet UNSAAC',
              debugShowCheckedModeBanner: false,

              theme: AppTheme.light(
                seedColor: themeState.seedColor,
              ),

              darkTheme: AppTheme.dark(
                seedColor: themeState.seedColor,
              ),

              themeMode: themeState.mode,

              home: WalletHomePage(
                firebaseStatus: firebaseStatus,
              ),
            );
          },
        ),
      ),
    );
  }
}
