
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/core/privacy/privacy_cubit.dart';
import 'package:wallet_unsaac/core/privacy/privacy_state.dart';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import 'package:wallet_unsaac/features/wallet/presentation/widgets/balance_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/firebase_status_card.dart';
import 'package:wallet_unsaac/features/wallet/presentation/widgets/movement_tile.dart';

/// Colores disponibles para personalizar la aplicación.
class _SeedColorOption {
  const _SeedColorOption({
    required this.name,
    required this.color,
  });

  final String name;
  final Color color;
}

/// Pantalla principal de Wallet UNSAAC.
class WalletHomePage extends StatelessWidget {
  const WalletHomePage({
    super.key,
    required this.firebaseStatus,
  });

  final FirebaseStatus firebaseStatus;

  static const List<_SeedColorOption> _seedColors = [
    _SeedColorOption(
      name: 'Granate',
      color: Color(0xFF7A1F2B),
    ),
    _SeedColorOption(
      name: 'Azul',
      color: Color(0xFF1565C0),
    ),
    _SeedColorOption(
      name: 'Verde',
      color: Color(0xFF2E7D32),
    ),
    _SeedColorOption(
      name: 'Morado',
      color: Color(0xFF7B1FA2),
    ),
    _SeedColorOption(
      name: 'Turquesa',
      color: Color(0xFF00897B),
    ),
  ];

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$feature se habilita en la Sesión 2.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _reload(BuildContext context) {
    context.read<MovementsBloc>().add(
          const MovementsStarted(),
        );
  }

  /// Confirma y envía el evento para vaciar el historial.
  Future<void> _confirmClearMovements(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Vaciar historial'),
          content: const Text(
            '¿Estás seguro de que deseas eliminar todos los movimientos? '
            'Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Vaciar historial'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;

    if (confirmed == true) {
      context.read<MovementsBloc>().add(
            const MovementsCleared(),
          );
    }
  }

  /// Muestra las opciones de colores disponibles.
  void _showSeedColorPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: false,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Personalizar color',
                  style: Theme.of(sheetContext)
                      .textTheme
                      .titleLarge
                      ?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selecciona un color para la aplicación.',
                  style: Theme.of(sheetContext).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 18,
                  runSpacing: 20,
                  children: _seedColors.map((option) {
                    return SizedBox(
                      width: 82,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BlocSelector<ThemeCubit, ThemeState, bool>(
                            selector: (state) =>
                                state.seedColor == option.color,
                            builder: (context, selected) {
                              return InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () {
                                  context
                                      .read<ThemeCubit>()
                                      .setSeedColor(option.color);
                                  Navigator.pop(sheetContext);
                                },
                                child: Container(
                                  width: 54,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: option.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 28,
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Text(
                            option.name,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeMode = context.watch<ThemeCubit>().state.mode;

    IconData themeIcon;
    String themeTooltip;

    switch (themeMode) {
      case ThemeMode.light:
        themeIcon = Icons.light_mode_rounded;
        themeTooltip = 'Tema claro';
        break;
      case ThemeMode.dark:
        themeIcon = Icons.dark_mode_rounded;
        themeTooltip = 'Tema oscuro';
        break;
      case ThemeMode.system:
        themeIcon = Icons.settings_brightness_rounded;
        themeTooltip = 'Tema del sistema';
        break;
    }

    return BlocProvider(
      create: (_) => PrivacyCubit(),
      child: BlocBuilder<PrivacyCubit, PrivacyState>(
        builder: (context, privacyState) {
          return Scaffold(
            appBar: AppBar(
              titleSpacing: 20,
              title: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Wallet UNSAAC',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Personalizar color',
                  icon: const Icon(Icons.palette_outlined),
                  onPressed: () => _showSeedColorPicker(context),
                ),
                IconButton(
                  tooltip: themeTooltip,
                  icon: Icon(themeIcon),
                  onPressed: () {
                    context.read<ThemeCubit>().toggle();
                  },
                ),
                PopupMenuButton<String>(
                  tooltip: 'Opciones de movimientos',
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'clear') {
                      _confirmClearMovements(context);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'clear',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_sweep_outlined,
                            color: Colors.red,
                          ),
                          SizedBox(width: 12),
                          Text('Vaciar historial'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: BlocBuilder<MovementsBloc, MovementsState>(
              builder: (context, state) {
                return switch (state) {
                  MovementsInitial() || MovementsLoading() =>
                    const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('Cargando saldo...'),
                        ],
                      ),
                    ),
                  MovementsFailure(:final message) => _ErrorView(
                      message: message,
                      onRetry: () => _reload(context),
                    ),
                  MovementsReady(:final summary) => RefreshIndicator(
                      onRefresh: () async {
                        _reload(context);
                      },
                      child: _MovementsView(
                        summary: summary,
                        firebaseStatus: firebaseStatus,
                        privacyState: privacyState,
                        onTogglePrivacy: () {
                          context.read<PrivacyCubit>().toggle();
                        },
                        onComingSoon: (feature) {
                          _showComingSoon(context, feature);
                        },
                      ),
                    ),
                };
              },
            ),
          );
        },
      ),
    );
  }
}

/// Vista principal de movimientos.
class _MovementsView extends StatelessWidget {
  const _MovementsView({
    required this.summary,
    required this.firebaseStatus,
    required this.privacyState,
    required this.onTogglePrivacy,
    required this.onComingSoon,
  });

  final WalletSummary summary;
  final FirebaseStatus firebaseStatus;
  final PrivacyState privacyState;
  final VoidCallback onTogglePrivacy;
  final ValueChanged<String> onComingSoon;

  /// Crea un ingreso o egreso y envía MovementAdded.
  void _addDemoMovement(
    BuildContext context,
    MovementType type,
  ) {
    final now = DateTime.now();
    final isIncome = type == MovementType.income;

    final movement = Movement(
      id: 'tx-${now.microsecondsSinceEpoch}',
      title: isIncome
          ? 'Ingreso de demostración'
          : 'Egreso de demostración',
      category: isIncome ? 'Ingreso extra' : 'Alimentación',
      amount: 150.00,
      type: type,
      date: now,
    );

    context.read<MovementsBloc>().add(
          MovementAdded(movement),
        );
  }

  /// Envía MovementRemoved al Bloc.
  void _deleteMovement(
    BuildContext context,
    Movement movement,
  ) {
    context.read<MovementsBloc>().add(
          MovementRemoved(movement.id),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text(
          'Hola, Ronal Franklin Choquenaira Garcia',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Este es el resumen de tus finanzas en noviembre de 2026.',
          style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),

        BalanceCard(
          summary: summary,
          hideBalance: privacyState.hidden,
          onToggleVisibility: onTogglePrivacy,
        ),
        const SizedBox(height: 20),

        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () {
                  _addDemoMovement(context, MovementType.income);
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Ingreso'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _addDemoMovement(context, MovementType.expense);
                },
                icon: const Icon(Icons.remove_rounded),
                label: const Text('Egreso'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),

        Row(
          children: [
            Expanded(
              child: Text(
                'Últimos movimientos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                onComingSoon('El historial completo');
              },
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 4),

        if (summary.isEmpty)
          const _EmptyMovements()
        else
          for (final movement in summary.movements) ...[
            MovementTile(
              movement: movement,
              hideAmount: privacyState.hidden,
              onDelete: () {
                _deleteMovement(context, movement);
              },
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 12),

        FirebaseStatusCard(status: firebaseStatus),
        const SizedBox(height: 16),

        Center(
          child: Text(
            'Datos de demostración · Wallet UNSAAC 1.0.0',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Vista de error.
class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: scheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Revisa la conexión y vuelve a intentarlo.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vista cuando no existen movimientos.
class _EmptyMovements extends StatelessWidget {
  const _EmptyMovements();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            const Text(
              'Todavía no registraste movimientos.',
            ),
          ],
        ),
      ),
    );
  }
}
