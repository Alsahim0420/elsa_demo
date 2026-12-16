import '../../../../core/error/result.dart';
import '../entities/home_highlights.dart';

/// Datos propios de Inicio. Lo del entreno (objetivo, sesiones, plan) sale
/// de los casos de uso de objetivos.
abstract interface class HomeRepository {
  /// Próximo evento con la comunidad y mensaje del coach.
  Future<Result<HomeHighlights>> getHighlights();
}
