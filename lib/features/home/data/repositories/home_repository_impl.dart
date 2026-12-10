import '../../../../core/error/result.dart';
import '../../domain/entities/feed.dart';
import '../../domain/entities/home_failure.dart';
import '../../domain/entities/home_header.dart';
import '../../domain/entities/home_highlights.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_exception.dart';
import '../datasources/home_remote_data_source.dart';

class HomeRepositoryImpl implements HomeRepository {
  HomeRepositoryImpl({required this._remote});

  final HomeRemoteDataSource _remote;

  Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on HomeException {
      return const Err(HomeFailure(HomeFailureType.loadFailed));
    } catch (_) {
      return const Err(HomeFailure(HomeFailureType.unknown));
    }
  }

  @override
  Future<Result<HomeAccount>> getAccount() =>
      _run(() async => (await _remote.fetchAccount()).toEntity());

  @override
  Future<Result<HomeHighlights>> getHighlights() =>
      _run(() async => (await _remote.fetchHighlights()).toEntity());

  @override
  Future<Result<List<SocialPost>>> getSocialFeed() => _run(
    () async => [for (final p in await _remote.fetchSocialFeed()) p.toEntity()],
  );
}
