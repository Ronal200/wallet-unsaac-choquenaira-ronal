
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';

import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';

import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Semilla determinista: dos movimientos con fechas fijas.

final Movement _income = Movement(
  id: 'tx-001',
  title: 'Sueldo de prácticas',
  category: 'Trabajo',
  amount: 1200.00,
  type: MovementType.income,
  date: DateTime(2026, 11, 2),
);

final Movement _expense = Movement(
  id: 'tx-002',
  title: 'Pasajes al campus',
  category: 'Transporte',
  amount: 48.00,
  type: MovementType.expense,
  date: DateTime(2026, 11, 6),
);

final List<Movement> _seed = [
  _income,
  _expense,
];

/// Movimiento utilizado para probar el alta.

final Movement _newMovement = Movement(
  id: 'tx-003',
  title: 'Almuerzo en el comedor',
  category: 'Alimentación',
  amount: 7.50,
  type: MovementType.expense,
  date: DateTime(2026, 11, 7),
);

/// Construye un MovementsBloc con repositorio en memoria.

MovementsBloc _buildBloc() {
  return MovementsBloc(
    repository: InMemoryWalletRepository(
      latency: Duration.zero,
      movements: _seed,
    ),
  );
}

void main() {
  group('MovementsBloc', () {
    // 1. Estado inicial.

    blocTest<MovementsBloc, MovementsState>(
      'inicia en MovementsInitial',
      build: _buildBloc,
      verify: (bloc) {
        expect(
          bloc.state,
          isA<MovementsInitial>(),
        );
      },
    );

    // 2. Carga inicial.

    blocTest<MovementsBloc, MovementsState>(
      'emite [cargando, listo] al iniciar',
      build: _buildBloc,
      act: (bloc) => bloc.add(const MovementsStarted()),
      expect: () => [
        const MovementsLoading(),
        MovementsReady(
          WalletSummary(movements: _seed),
        ),
      ],
    );

    // 3. Agregar movimiento.

    blocTest<MovementsBloc, MovementsState>(
      'emite el resumen con el movimiento nuevo al agregar',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(
            movements: [..._seed, _newMovement],
          ),
        ),
      ],
    );

    // 4. Eliminar movimiento.

    blocTest<MovementsBloc, MovementsState>(
      'emite el resumen sin el movimiento al eliminar',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-001'),
      ),
      expect: () => [
        MovementsReady(
          WalletSummary(
            movements: [_expense],
          ),
        ),
      ],
    );

    // 5. Eliminar un movimiento inexistente.

    blocTest<MovementsBloc, MovementsState>(
      'no emite si el resumen no cambia',
      build: _buildBloc,
      seed: () => MovementsReady(
        WalletSummary(movements: _seed),
      ),
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-inexistente'),
      ),
      expect: () => <MovementsState>[],
    );

    // 6. Vaciar historial.

    blocTest<MovementsBloc, MovementsState>(
      'vacía el historial con MovementsCleared',
      build: _buildBloc,
      act: (bloc) => bloc.add(
        const MovementsCleared(),
      ),
      expect: () => [
        const MovementsReady(
          WalletSummary(movements: []),
        ),
      ],
    );

    // 7. Error durante la lectura.

    blocTest<MovementsBloc, MovementsState>(
      'emite carga y error cuando falla la lectura',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        const MovementsStarted(),
      ),
      expect: () => [
        const MovementsLoading(),
        const MovementsFailure(
          MovementsBloc.loadFailureMessage,
        ),
      ],
    );

    // 8. Error al agregar.

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla el alta',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        MovementAdded(_newMovement),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.addFailureMessage,
        ),
      ],
    );

    // 9. Error al eliminar.

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla la eliminación',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        const MovementRemoved('tx-001'),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.removeFailureMessage,
        ),
      ],
    );

    // 10. Error al vaciar historial.

    blocTest<MovementsBloc, MovementsState>(
      'emite error cuando falla la limpieza',
      build: () => MovementsBloc(
        repository: _FailingRepository(),
      ),
      act: (bloc) => bloc.add(
        const MovementsCleared(),
      ),
      expect: () => [
        const MovementsFailure(
          MovementsBloc.clearFailureMessage,
        ),
      ],
    );
  });
}

/// Repositorio falso que falla en todas las operaciones.
/// Permite probar los errores sin Firebase ni conexión a internet.

class _FailingRepository implements WalletRepository {
  @override
  Future<WalletSummary> loadSummary() async {
    throw Exception('Servicio no disponible');
  }

  @override
  Future<WalletSummary> addMovement(Movement movement) async {
    throw Exception('Servicio no disponible');
  }

  @override
  Future<WalletSummary> removeMovement(String movementId) async {
    throw Exception('Servicio no disponible');
  }

  @override
  Future<WalletSummary> clearMovements() async {
    throw Exception('Servicio no disponible');
  }
}
