import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../goals/domain/entities/session.dart';
import '../../../../goals/domain/usecases/watch_session_changes.dart';
import '../../../domain/entities/feed.dart';
import '../../../domain/usecases/get_my_feed.dart';
import '../../../domain/usecases/get_social_feed.dart';

part 'home_feed_event.dart';
part 'home_feed_state.dart';

/// Feed de Inicio («FEED SOCIAL» y «MI FEED»). Carga aparte del resto: si
/// falla, Inicio sigue visible y el feed muestra «Reintentar».
class HomeFeedBloc extends Bloc<HomeFeedEvent, HomeFeedState> {
  HomeFeedBloc({
    required this._getSocialFeed,
    required this._getMyFeed,
    required WatchSessionChanges watchSessionChanges,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const HomeFeedState()) {
    on<HomeFeedStarted>(_onStarted);
    on<HomeFeedTabChanged>(_onTabChanged);
    on<HomeFeedRetried>(_onRetried);
    on<HomeFeedRefreshed>(_onRefreshed);
    on<_FeedSessionsChanged>((e, emit) => _loadMine(emit, keep: true));
    _changes = watchSessionChanges().listen(
      (s) => add(_FeedSessionsChanged(s)),
    );
  }

  final GetSocialFeed _getSocialFeed;
  final GetMyFeed _getMyFeed;
  final DateTime Function() _now;
  late final StreamSubscription<PlannedSession> _changes;

  Future<void> _onStarted(HomeFeedStarted e, Emitter<HomeFeedState> emit) =>
      Future.wait([_loadSocial(emit), _loadMine(emit)]);

  void _onTabChanged(HomeFeedTabChanged e, Emitter<HomeFeedState> emit) =>
      emit(state.copyWith(tab: e.tab));

  Future<void> _onRetried(HomeFeedRetried e, Emitter<HomeFeedState> emit) {
    if (state.tab == HomeFeedTab.social) {
      emit(state.copyWith(socialStatus: HomeFeedStatus.loading));
      return _loadSocial(emit);
    }
    emit(state.copyWith(mineStatus: HomeFeedStatus.loading));
    return _loadMine(emit);
  }

  Future<void> _onRefreshed(HomeFeedRefreshed e, Emitter<HomeFeedState> emit) {
    HomeFeedStatus retry(HomeFeedStatus s) =>
        s == HomeFeedStatus.failure ? HomeFeedStatus.loading : s;
    emit(
      state.copyWith(
        socialStatus: retry(state.socialStatus),
        mineStatus: retry(state.mineStatus),
      ),
    );
    return Future.wait([
      _loadSocial(emit, keep: true),
      _loadMine(emit, keep: true),
    ]);
  }

  /// Con [keep], si falla y ya había datos, se conservan.
  Future<void> _loadSocial(
    Emitter<HomeFeedState> emit, {
    bool keep = false,
  }) async {
    final r = await _getSocialFeed(const NoParams());
    if (isClosed) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        socialStatus: HomeFeedStatus.ready,
        posts: value,
      ),
      Err() => state.copyWith(
        socialStatus: keep && state.socialLoaded
            ? HomeFeedStatus.ready
            : HomeFeedStatus.failure,
      ),
    });
  }

  Future<void> _loadMine(
    Emitter<HomeFeedState> emit, {
    bool keep = false,
  }) async {
    final r = await _getMyFeed(_now());
    if (isClosed) return;
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        mineStatus: HomeFeedStatus.ready,
        myFeed: () => value,
      ),
      Err() => state.copyWith(
        mineStatus: keep && state.myFeed != null
            ? HomeFeedStatus.ready
            : HomeFeedStatus.failure,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
