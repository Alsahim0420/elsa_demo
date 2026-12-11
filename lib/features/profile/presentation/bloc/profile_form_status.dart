/// Estado de un formulario del perfil.
enum ProfileFormStatus {
  loading,
  ready,

  /// No se pudo cargar el perfil (error con «Reintentar»).
  loadFailed,
  saving,

  /// Guardado: la página vuelve con [ProfileSaveOutcome].
  saved,
}

/// Con qué aviso vuelve una página del perfil tras guardar.
enum ProfileSaveOutcome {
  /// «Cambios guardados».
  saved,

  /// «Tu plan puede necesitar ajuste»: cambió algo que usa el plan (zonas,
  /// disponibilidad, peso, fecha de nacimiento, sexo o nivel).
  planMayChange,
}
