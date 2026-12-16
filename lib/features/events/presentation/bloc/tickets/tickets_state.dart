part of 'tickets_bloc.dart';

/// «Vigentes | Historial» (EVT-024).
enum TicketsTab { current, history }

enum TicketsStatus { loading, ready, failure }

final class TicketsState {
  const TicketsState({
    this.status = TicketsStatus.loading,
    this.tab = TicketsTab.current,
    this.tickets = const [],
    this.now,
    this.offline = false,
  });

  final TicketsStatus status;
  final TicketsTab tab;
  final List<EventTicket> tickets;

  /// Hora de la última carga (para separar vigentes e historial).
  final DateTime? now;

  /// Vienen de lo guardado (sin señal).
  final bool offline;

  List<EventTicket> get current =>
      [...tickets.where((t) => t.isCurrent(now ?? DateTime.now()))]
        ..sort((a, b) => a.startsAt.compareTo(b.startsAt));

  List<EventTicket> get history =>
      [...tickets.where((t) => !t.isCurrent(now ?? DateTime.now()))]
        ..sort((a, b) => b.startsAt.compareTo(a.startsAt));

  TicketsState copyWith({
    TicketsStatus? status,
    TicketsTab? tab,
    List<EventTicket>? tickets,
    DateTime? now,
    bool? offline,
  }) => TicketsState(
    status: status ?? this.status,
    tab: tab ?? this.tab,
    tickets: tickets ?? this.tickets,
    now: now ?? this.now,
    offline: offline ?? this.offline,
  );
}
