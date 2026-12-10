import '../error/result.dart';

/// Caso de uso asíncrono con parámetros [P] que devuelve un [Result] de [T].
abstract class UseCase<T, P> {
  const UseCase();
  Future<Result<T>> call(P params);
}

/// Para casos de uso sin parámetros.
final class NoParams {
  const NoParams();
}
