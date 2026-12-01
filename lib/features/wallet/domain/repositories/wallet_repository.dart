import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Contrato de la capa de datos.
///
/// La presentación y el dominio dependen de esta abstracción, nunca de una
/// implementación concreta. En la Sesión 1 se usa una implementación en
/// memoria; en la Sesión 5 se sustituirá por Firestore sin tocar la interfaz.
abstract interface class WalletRepository {
  Future<WalletSummary> loadSummary();

  /// registra un movimiento y devuelve el resumen resultante
  Future<WalletSummary> addMovement(Movement movement);

  /// si el identificador no existe, la operacion no falla: es idempotente.
  Future<WalletSummary> removeMovement(String movementId);

  // Vacia el historial y devuelve el resumen resultante.
  Future<WalletSummary> clearMovements();

  /// Reemplaza el movimiento que tenga el mismo identificador y devuelve el
  /// resumen resultante. Si el identificador no existe, no falla ni duplica.
  Future<WalletSummary> updateMovement(Movement movement);
}
