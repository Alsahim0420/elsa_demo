part of 'personal_data_bloc.dart';

sealed class PersonalDataEvent {
  const PersonalDataEvent();
}

/// Abrir la pantalla (o «Reintentar»).
final class PersonalDataStarted extends PersonalDataEvent {
  const PersonalDataStarted();
}

/// Cambió algún campo: llega el formulario completo.
final class PersonalDataEdited extends PersonalDataEvent {
  const PersonalDataEdited(this.form);
  final PersonalForm form;
}

/// «Guardar».
final class PersonalDataSubmitted extends PersonalDataEvent {
  const PersonalDataSubmitted();
}

/// «Toca para cambiar foto».
final class PersonalDataPhotoRequested extends PersonalDataEvent {
  const PersonalDataPhotoRequested();
}
