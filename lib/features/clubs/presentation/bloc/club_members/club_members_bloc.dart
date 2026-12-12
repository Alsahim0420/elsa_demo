import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/entities/club_member.dart';
import '../../../domain/usecases/get_club.dart';
import '../../../domain/usecases/get_club_members.dart';
import '../../../domain/usecases/watch_clubs.dart';
import '../club_search/club_search_bloc.dart';

part 'club_members_event.dart';
part 'club_members_state.dart';

/// Miembros del club (propuesto): búsqueda, páginas y los cambios de rol o
/// expulsiones en cuanto ocurren.
class ClubMembersBloc extends Bloc<ClubMembersEvent, ClubMembersState> {
  ClubMembersBloc({
    required this._getClub,
    required this._getMembers,
    required this._watch,
    this.debounce = const Duration(milliseconds: 350),
  }) : super(const ClubMembersState()) {
    on<ClubMembersStarted>((e, emit) async {
      emit(state.copyWith(clubId: e.clubId));
      await _load(emit);
    });
    on<ClubMembersQueryChanged>(_onQuery);
    on<ClubMembersMoreRequested>(_onMore);
    on<_ClubMembersChanged>(_onChanged);
    _changes = _watch().listen((c) => add(_ClubMembersChanged(c)));
  }

  final GetClub _getClub;
  final GetClubMembers _getMembers;
  final WatchClubs _watch;
  final Duration debounce;
  late final StreamSubscription<ClubChange> _changes;
  int _request = 0;

  String? get myId => _watch.me?.id;

  Future<void> _onQuery(
    ClubMembersQueryChanged e,
    Emitter<ClubMembersState> emit,
  ) async {
    if (e.query.trim() == state.query.trim()) return;
    emit(state.copyWith(query: e.query));
    final request = ++_request;
    await Future<void>.delayed(debounce);
    if (request == _request && !isClosed) await _load(emit);
  }

  Future<void> _load(Emitter<ClubMembersState> emit) async {
    final request = ++_request;
    final id = state.clubId;
    emit(
      state.copyWith(status: ClubMembersStatus.loading, more: ClubMore.idle),
    );
    var club = state.club;
    if (club == null) {
      if (await _getClub(id) case Ok(:final value)) club = value;
      if (request != _request) return;
    }
    final r = await _getMembers(MembersQuery(id, text: state.query));
    if (request != _request) return;
    emit(switch (r) {
      Ok(:final value) when club != null => state.copyWith(
        status: ClubMembersStatus.ready,
        club: club,
        members: value.items,
        cursor: () => value.nextCursor,
      ),
      _ => state.copyWith(status: ClubMembersStatus.failure),
    });
  }

  Future<void> _onMore(
    ClubMembersMoreRequested e,
    Emitter<ClubMembersState> emit,
  ) async {
    if (state.status != ClubMembersStatus.ready ||
        !state.hasMore ||
        state.more == ClubMore.loading) {
      return;
    }
    final request = _request;
    emit(state.copyWith(more: ClubMore.loading));
    final r = await _getMembers(
      MembersQuery(state.clubId, text: state.query, cursor: state.cursor),
    );
    if (request != _request) return;
    switch (r) {
      case Ok(:final value):
        final known = {for (final m in state.members) m.person.id};
        emit(
          state.copyWith(
            members: [
              ...state.members,
              for (final m in value.items)
                if (!known.contains(m.person.id)) m,
            ],
            cursor: () => value.nextCursor,
            more: ClubMore.idle,
          ),
        );
      case Err():
        emit(state.copyWith(more: ClubMore.failure));
    }
  }

  void _onChanged(_ClubMembersChanged e, Emitter<ClubMembersState> emit) {
    final id = state.clubId;
    switch (e.change) {
      case ClubUpdated(:final club) when club.id == id:
        emit(state.copyWith(club: club));
      case MemberUpdated(:final clubId, :final member) when clubId == id:
        final i = state.members.indexWhere(
          (m) => m.person.id == member.person.id,
        );
        // Quien entra se suma al final, salvo que se esté buscando.
        if (i < 0 && (state.query.trim().isNotEmpty || state.hasMore)) {
          // Una expulsión que falló: la persona vuelve a la lista.
          if (!state.removed.contains(member.person.id)) return;
        }
        emit(
          state.copyWith(
            members: i < 0
                ? [...state.members, member]
                : ([...state.members]..[i] = member),
            removed: {...state.removed}..remove(member.person.id),
          ),
        );
      case MemberRemoved(:final clubId, :final personId) when clubId == id:
        emit(
          state.copyWith(
            members: [...state.members.where((m) => m.person.id != personId)],
            removed: {...state.removed, personId},
          ),
        );
      default:
        break;
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
