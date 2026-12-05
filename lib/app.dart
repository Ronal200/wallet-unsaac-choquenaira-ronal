
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';

import 'package:wallet_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/auth_gate.dart';

import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/cubits/balance_cubit.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

/// Raíz de la aplicación.
///
/// Inyecta las dependencias y selecciona Firebase o el modo local
/// según el estado de configuración de Firebase.
class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.initialThemeMode,
    required this.themePreferences,
    required this.firebaseStatus,
    this.repository,
    this.authRepository,
  });

  final ThemeMode initialThemeMode;
  final ThemePreferences themePreferences;
  final FirebaseStatus firebaseStatus;

  final WalletRepository? repository;
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) => repository ?? InMemoryWalletRepository(),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              authRepository ??
              (firebaseStatus.isReady
                  ? FirebaseAuthRepository()
                  : InMemoryAuthRepository()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            lazy: false,
            create: (context) => AuthBloc(
              repository: context.read<AuthRepository>(),
            )..add(const AuthStarted()),
          ),

          BlocProvider<MovementsBloc>(
            lazy: false,
            create: (context) => MovementsBloc(
              repository: context.read<WalletRepository>(),
            )..add(const MovementsStarted()),
          ),

          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(
              initialMode: initialThemeMode,
              preferences: themePreferences,
            ),
          ),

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

              home: AuthGate(
                firebaseStatus: firebaseStatus,
              ),
            );
          },
        ),
      ),
    );
  }
}
