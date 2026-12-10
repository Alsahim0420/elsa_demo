import '../../../../core/error/result.dart';
import '../entities/feed.dart';
import '../entities/home_header.dart';
import '../entities/home_highlights.dart';

/// Datos propios de Inicio. Lo del entreno (objetivo, sesiones, plan) sale
/// de los casos de uso de objetivos.
abstract interface class HomeRepository {
  /// Periodo de Premium y notificaciones sin leer.
  Future<Result<HomeAccount>> getAccount();

  /// Próximo evento con la comunidad y mensaje del coach.
  Future<Result<HomeHighlights>> getHighlights();

  /// Publicaciones del feed social.
  Future<Result<List<SocialPost>>> getSocialFeed();
}
