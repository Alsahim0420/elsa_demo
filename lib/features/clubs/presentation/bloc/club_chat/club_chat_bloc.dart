import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/domain/person_ref.dart';
import '../../../../../core/error/result.dart';
import '../../../domain/entities/club_change.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/entities/club_failure.dart';
import '../../../domain/usecases/get_club_messages.dart';
import '../../../domain/usecases/send_club_message.dart';
import '../../../domain/usecases/watch_clubs.dart';
import '../../../domain/validators/club_validators.dart';

part 'club_chat_event.dart';
part 'club_chat_state.dart';

/// Chat del club en su versión sencilla (CLUB-029): el mensaje se ve al
/// instante y, si no sale, se puede reintentar. La sección «16 · Chat» lo
/// amplía.
class ClubChatBloc extends Bloc<ClubChatEvent, ClubChatState> {
  ClubChatBloc({
    required this._getMessages,
    required this._send,
    required this._watch,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ClubChatState()) {
    on<ClubChatStarted>(_onStarted);
    on<ClubMessageSent>((e, emit) async {
      final me = _watch.me;
      if (me == null || ClubValidators.text(e.text) != null) return;
      final entry = ClubChatEntry(
        ClubMessage(
          id: 'local-${++_ids}',
          author: me,
          text: e.text.trim(),
          sentAt: _now(),
        ),
        status: ClubSendStatus.sending,
      );
      emit(state.copyWith(entries: [...state.entries, entry]));
      await _deliver(entry, emit);
    });
    on<ClubMessageRetried>((e, emit) async {
      final entry = state.entries
          .where((x) => x.message.id == e.messageId)
          .firstOrNull;
      if (entry?.status == ClubSendStatus.failed) await _deliver(entry!, emit);
    });
    on<_ClubChatLeft>((e, emit) => emit(state.copyWith(left: true)));
    _changes = _watch().listen((c) {
      final out = switch (c) {
        ClubUpdated(:final club) => club.id == state.clubId && !club.isMember,
        ClubRemoved(:final clubId) => clubId == state.clubId,
        _ => false,
      };
      if (out) add(const _ClubChatLeft());
    });
  }

  final GetClubMessages _getMessages;
  final SendClubMessage _send;
  final WatchClubs _watch;
  final DateTime Function() _now;
  late final StreamSubscription<ClubChange> _changes;
  int _ids = 0;

  PersonRef? get me => _watch.me;

  Future<void> _onStarted(
    ClubChatStarted e,
    Emitter<ClubChatState> emit,
  ) async {
    emit(ClubChatState(clubId: e.clubId));
    emit(switch (await _getMessages(e.clubId)) {
      Ok(:final value) => state.copyWith(
        status: ClubChatStatus.ready,
        entries: [for (final m in value) ClubChatEntry(m)],
      ),
      Err(failure: ClubFailure(type: ClubFailureType.forbidden)) =>
        state.copyWith(left: true),
      Err() => state.copyWith(status: ClubChatStatus.failure),
    });
  }

  Future<void> _deliver(
    ClubChatEntry entry,
    Emitter<ClubChatState> emit,
  ) async {
    final id = entry.message.id;
    void put(ClubChatEntry value) => emit(
      state.copyWith(
        entries: [
          for (final x in state.entries) x.message.id == id ? value : x,
        ],
      ),
    );
    put(ClubChatEntry(entry.message, status: ClubSendStatus.sending));
    put(switch (await _send(
      SendClubMessageParams(state.clubId, entry.message.text),
    )) {
      Ok(:final value) => ClubChatEntry(value),
      Err() => ClubChatEntry(entry.message, status: ClubSendStatus.failed),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
