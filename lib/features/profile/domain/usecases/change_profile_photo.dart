import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/profile_repository.dart';

/// «Toca para cambiar foto»: elige y sube la foto. Por ahora la app no
/// tiene selector de imágenes (pendiente de decidir el paquete).
class ChangeProfilePhoto extends UseCase<String, NoParams> {
  const ChangeProfilePhoto(this._repository);
  final ProfileRepository _repository;

  @override
  Future<Result<String>> call(NoParams params) => _repository.changePhoto();
}
