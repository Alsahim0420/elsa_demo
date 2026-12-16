import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/event_change.dart';
import '../../../domain/entities/event_ticket.dart';
import '../../../domain/usecases/tickets.dart';
import '../../../domain/usecases/watch_events.dart';

part 'tickets_event.dart';
part 'tickets_state.dart';

/// «Mis QRs» (EVT-024): vigentes e historial. Sin señal muestra las
/// guardadas en el teléfono.
class TicketsBloc extends Bloc<TicketsEvent, TicketsState> {
  TicketsBloc({
    required this._getTickets,
    required WatchEvents watchEvents,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const TicketsState()) {
    on<TicketsStarted>(_onStarted);
    on<TicketsTabSelected>((e, emit) => emit(state.copyWith(tab: e.tab)));
    _changes = watchEvents().listen((c) {
      if (c is EventTicketsChanged) add(const TicketsStarted(quiet: true));
    });
  }

  final GetTickets _getTickets;
  final DateTime Function() _now;
  late final StreamSubscription<EventChange> _changes;

  Future<void> _onStarted(TicketsStarted e, Emitter<TicketsState> emit) async {
    if (!e.quiet || state.status != TicketsStatus.ready) {
      emit(state.copyWith(status: TicketsStatus.loading));
    }
    final r = await _getTickets(const NoParams());
    emit(switch (r) {
      Ok(:final value) => state.copyWith(
        status: TicketsStatus.ready,
        tickets: value.tickets,
        offline: value.offline,
        now: _now(),
      ),
      Err() => state.copyWith(
        status: state.status == TicketsStatus.ready
            ? TicketsStatus.ready
            : TicketsStatus.failure,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
