part of 'tracking_bloc.dart';

enum TrackingStatus {
  loading,

  /// Elegir a quién (ACT-007 · sin elegir / consentimiento).
  setup,
  starting,

  /// Compartiendo (ACT-008).
  sharing,
  stopping,

  /// ACT-007 · Falta el permiso.
  permissionMissing,
  failure,
}

/// Aviso tras una acción.
enum TrackingNotice { none, alreadyActive, stopped, startFailed, stopFailed }

final class TrackingState {
  const TrackingState({
    this.status = TrackingStatus.loading,
    this.contacts = const [],
    this.selected = const {},
    this.otherNumber = '',
    this.showErrors = false,
    this.tracking,
    this.notice = TrackingNotice.none,
    this.noticeId = 0,
  });

  final TrackingStatus status;
  final List<TrackingContact> contacts;

  /// Ids de los contactos elegidos.
  final Set<String> selected;
  final String otherNumber;

  /// Se muestran los errores tras el primer «Aceptar».
  final bool showErrors;
  final LiveTracking? tracking;
  final TrackingNotice notice;

  /// Sube con cada aviso para mostrarlo aunque se repita.
  final int noticeId;

  List<TrackingContact> get selectedContacts => [
    for (final c in contacts)
      if (selected.contains(c.id)) c,
  ];

  TrackingFieldError? get _phoneError =>
      TrackingValidators.otherPhone(otherNumber);
  TrackingFieldError? get _recipientsError => TrackingValidators.recipients(
    contacts: selected.length,
    otherPhone: otherNumber,
  );

  TrackingFieldError? get phoneError => showErrors ? _phoneError : null;
  TrackingFieldError? get recipientsError =>
      showErrors ? _recipientsError : null;

  /// Hay a quién enviar y todo es válido: se ve el consentimiento.
  bool get isValid => _phoneError == null && _recipientsError == null;

  bool get isBusy =>
      status == TrackingStatus.starting || status == TrackingStatus.stopping;

  TrackingState copyWith({
    TrackingStatus? status,
    List<TrackingContact>? contacts,
    Set<String>? selected,
    String? otherNumber,
    bool? showErrors,
    LiveTracking? Function()? tracking,
    TrackingNotice? notice,
    int? noticeId,
  }) => TrackingState(
    status: status ?? this.status,
    contacts: contacts ?? this.contacts,
    selected: selected ?? this.selected,
    otherNumber: otherNumber ?? this.otherNumber,
    showErrors: showErrors ?? this.showErrors,
    tracking: tracking != null ? tracking() : this.tracking,
    notice: notice ?? this.notice,
    noticeId: noticeId ?? this.noticeId,
  );
}
