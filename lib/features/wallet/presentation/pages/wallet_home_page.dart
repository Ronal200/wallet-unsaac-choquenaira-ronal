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
import 'package:wallet_unsaac/features/wallet/presentation/widgets/edit_movement_dialog.dart';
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

  /// Muestra un SnackBar con el mensaje del fallo y la acción «Reintentar».
  void _showFailureSnackBar(BuildContext context, MovementsState state) {
    if (state is! MovementsFailure) return;

    final bloc = context.read<MovementsBloc>();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(state.message),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => bloc.add(const MovementsStarted()),
          ),
        ),
      );
  }

  /// Decide cuándo se reconstruye el contenido principal.
  ///
  /// Si solo cambió el filtro, no se reconstruye: la tarjeta de saldo no
  /// depende del filtro y de la lista se encargan los BlocSelector.
  static bool _shouldRebuildContent(
    MovementsState previous,
    MovementsState current,
  ) {
    if (previous is MovementsReady && current is MovementsReady) {
      return previous.summary != current.summary ||
          previous.isSaving != current.isSaving;
    }

    return true;
  }

  /// Contenido principal a partir de un estado listo.
  Widget _buildContent(
    BuildContext context,
    MovementsReady ready,
    PrivacyState privacyState,
  ) {
    return RefreshIndicator(
      onRefresh: () async {
        _reload(context);
      },
      child: _MovementsView(
        summary: ready.summary,
        isSaving: ready.isSaving,
        firebaseStatus: firebaseStatus,
        privacyState: privacyState,
        onTogglePrivacy: () {
          context.read<PrivacyCubit>().toggle();
        },
        onComingSoon: (feature) {
          _showComingSoon(context, feature);
        },
      ),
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
            body: BlocListener<MovementsBloc, MovementsState>(
              listenWhen: (previous, current) =>
                  current is MovementsFailure && previous != current,
              listener: _showFailureSnackBar,
              child: BlocBuilder<MovementsBloc, MovementsState>(
                buildWhen: _shouldRebuildContent,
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
                    // Sin datos previos (carga inicial): vista de error.
                    // Con datos previos (alta, baja...): la lista se mantiene.
                    MovementsFailure(:final message, :final lastReady) =>
                      lastReady == null
                          ? _ErrorView(
                              message: message,
                              onRetry: () => _reload(context),
                            )
                          : _buildContent(context, lastReady, privacyState),
                    MovementsReady ready =>
                      _buildContent(context, ready, privacyState),
                  };
                },
              ),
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
    required this.isSaving,
    required this.firebaseStatus,
    required this.privacyState,
    required this.onTogglePrivacy,
    required this.onComingSoon,
  });

  final WalletSummary summary;
  final bool isSaving;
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

  /// Abre el formulario y, si hay cambios, envía MovementUpdated al Bloc.
  Future<void> _editMovement(
    BuildContext context,
    Movement movement,
  ) async {
    final edited = await EditMovementDialog.show(context, movement);

    if (!context.mounted) return;
    if (edited == null || edited == movement) return;

    context.read<MovementsBloc>().add(
          MovementUpdated(edited),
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
        const SizedBox(height: 16),

        // Indicador de guardado: la lista sigue visible debajo.
        if (isSaving) ...[
          const LinearProgressIndicator(
            semanticsLabel: 'Guardando movimiento',
          ),
          const SizedBox(height: 6),
          Text(
            'Guardando…',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),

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

        // Filtro y lista: solo ellos se reconstruyen al cambiar el filtro.
        const _FilterBar(),
        const SizedBox(height: 12),

        _MovementList(
          hideAmount: privacyState.hidden,
          onEdit: (movement) {
            _editMovement(context, movement);
          },
          onDelete: (movement) {
            _deleteMovement(context, movement);
          },
        ),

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

/// Selector de filtro por tipo (todos, ingresos, egresos).
///
/// BlocSelector reconstruye solo este widget cuando cambia el filtro.
class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MovementsBloc, MovementsState, MovementFilter>(
      selector: (state) => state.lastKnownReady?.filter ?? MovementFilter.all,
      builder: (context, filter) {
        return SizedBox(
          width: double.infinity,
          child: SegmentedButton<MovementFilter>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: MovementFilter.all,
                label: Text('Todos'),
              ),
              ButtonSegment(
                value: MovementFilter.income,
                label: Text('Ingresos'),
              ),
              ButtonSegment(
                value: MovementFilter.expense,
                label: Text('Egresos'),
              ),
            ],
            selected: {filter},
            onSelectionChanged: (selection) {
              context.read<MovementsBloc>().add(
                    MovementsFilterChanged(selection.first),
                  );
            },
          ),
        );
      },
    );
  }
}

/// Lista de movimientos visibles según el filtro activo.
///
/// Selecciona el estado listo sin isSaving: así solo se reconstruye cuando
/// cambia el resumen o el filtro, no cuando parpadea el indicador de guardado.
class _MovementList extends StatelessWidget {
  const _MovementList({
    required this.hideAmount,
    required this.onEdit,
    required this.onDelete,
  });

  final bool hideAmount;
  final ValueChanged<Movement> onEdit;
  final ValueChanged<Movement> onDelete;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MovementsBloc, MovementsState, MovementsReady?>(
      selector: (state) => state.lastKnownReady?.copyWith(isSaving: false),
      builder: (context, ready) {
        if (ready == null || ready.summary.isEmpty) {
          return const _EmptyMovements();
        }

        final movements = ready.visibleMovements;

        if (movements.isEmpty) {
          return const _EmptyMovements(
            message: 'No hay movimientos para este filtro.',
          );
        }

        return Column(
          children: [
            for (final movement in movements) ...[
              MovementTile(
                movement: movement,
                hideAmount: hideAmount,
                onEdit: () {
                  onEdit(movement);
                },
                onDelete: () {
                  onDelete(movement);
                },
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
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
  const _EmptyMovements({
    this.message = 'Todavía no registraste movimientos.',
  });

  final String message;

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
            Text(message),
          ],
        ),
      ),
    );
  }
}
