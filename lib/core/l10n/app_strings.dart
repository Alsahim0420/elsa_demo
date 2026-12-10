import 'package:material_ui/material_ui.dart';

/// Todos los textos visibles de la app en un solo lugar.
///
/// Para localizar: crear otra subclase (p. ej. `AppStringsEn`) y entregarla
/// con [AppStringsScope]. Cuando se adopte gen-l10n, cada getter pasa a una
/// clave ARB con el mismo nombre.
abstract class AppStrings {
  const AppStrings();

  /// Textos del contexto (o español si no hay [AppStringsScope]).
  static AppStrings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStringsScope>()?.strings ??
      const AppStringsEs();

  // ── App ───────────────────────────────────────────────────────────────
  String get appTitle;
  String get brandName;
  String get brandTagline;
  String get back;
  String get retry;
  String get loading;

  // ── Acceso · comunes ──────────────────────────────────────────────────
  String get continueWithGoogle;
  String get continueWithApple;
  String get orWithEmail;
  String get emailLabel;
  String get emailPlaceholder;
  String get passwordLabel;
  String get passwordPlaceholder;
  String get termsOfService;
  String get privacyPolicy;
  String get alreadyHaveAccount;
  String get signInLink;

  // ── Entrada ───────────────────────────────────────────────────────────
  String get loginTitle;
  String get loginSubtitle;
  String get forgotPassword;
  String get loginButton;
  String get noAccount;
  String get signUpLink;
  String get loginLegalPrefix;
  String get loginLoading;
  String get passwordUpdated;

  // ── Crear cuenta ──────────────────────────────────────────────────────
  String get registerTitle;
  String get registerSubtitle;
  String get fullNameLabel;
  String get fullNamePlaceholder;
  String get acceptTermsLabel;
  String get registerButton;
  String referralTitle(String inviterName);
  String referralMessage(String code, String inviterName);

  // ── Verifica tu cuenta ────────────────────────────────────────────────
  String get verifyTitle;
  String verifySubtitle(String email);
  String get verifyNotice;
  String get verifyCodeLabel;
  String get codePlaceholder;
  String get verifyButton;
  String get verifyResend;
  String resendCountdown(int seconds);

  // ── Restablecer contraseña ────────────────────────────────────────────
  String get resetTitle;
  String get resetRequestSubtitle;
  String get resetSendCode;
  String get resetConfirmSubtitle;
  String get resetCodeSent;
  String get resetCodeLabel;
  String get resetResendCode;
  String get newPasswordLabel;
  String get confirmPasswordLabel;
  String get resetButton;
  String get resetCancel;

  // ── Cuenta desactivada ────────────────────────────────────────────────
  String get deactivatedTitle;
  String deactivatedMessage(DateTime until);
  String get reactivateButton;
  String get exitButton;

  // ── Hoja de términos ──────────────────────────────────────────────────
  String get termsSheetTitle;
  String get termsSheetMessage;
  String get termsAcceptButton;
  String get termsSaveError;

  // ── Errores del servidor ──────────────────────────────────────────────
  String get errorInvalidCredentials;
  String get errorExpired;
  String get errorGeneric;
  String get errorForbidden;
  String get errorEmailInUse;
  String get errorInvalidCode;
  String errorTooManyRequests(int seconds);

  // ── Validación de formularios ─────────────────────────────────────────
  String get validationEmailEmpty;
  String get validationEmailInvalid;
  String get validationPasswordEmpty;
  String validationPasswordTooShort(int min);
  String get validationNameEmpty;
  String validationCode(int length);
  String get validationPasswordsMismatch;
  String get validationTermsRequired;

  // ── Inicio ────────────────────────────────────────────────────────────
  String homeGreeting(String firstName, DateTime now);
  String homeDate(DateTime now);
  String get navHome;
  String get navTraining;
  String get navCoach;
  String get navCommunity;
  String get navProfile;
  String get signOutTitle;
  String get signOutMessage;
  String get signOutConfirm;
  String get cancel;

  // ── Onboarding · comunes ──────────────────────────────────────────────
  String get continueLabel;
  String get close;
  String get previousStep;
  String get onboardingSkip;
  String get errorSaveProgress;
  String get comingSoon;

  // ── Onboarding · pantalla de dispositivo ──────────────────────────────
  String get deviceOverline;
  String get deviceTitle;
  String get deviceSubtitle;
  String deviceDestination(String destination);
  String get deviceLater;
  String get integrationGarmin;
  String get integrationStrava;
  String get integrationPolar;
  String get integrationWahoo;
  String get integrationHammerhead;
  String get integrationAppleHealth;
  String get healthPermissionDenied;
  String get openSettings;
  String integrationConnectError(String name);

  // ── Primeros pasos ────────────────────────────────────────────────────
  String get gettingStartedTitle;
  String get stepCompleteProfile;
  String get stepSyncDevices;
  String get stepAiTeam;
  String get stepSeasonGoals;
  String get stepConnectPeople;
  String get stepJoinCommunities;
  String get stepNearbyEvents;
  String get stepNutrition;
  String gettingStartedEntryTitle(int done, int total);
  String get gettingStartedEntryBody;

  // ── Puerta de datos básicos ───────────────────────────────────────────
  String get basicDataOverline;
  String get basicDataTitle;
  String get basicDataMessage;
  String get birthDateLabel;
  List<String> get monthLabelsShort;
  String longDate(DateTime date);
  String yearsOld(int years);
  String get dayLabel;
  String get monthLabel;
  String get yearLabel;
  String get dateHint;
  String get sexLabel;
  String get sexMale;
  String get sexFemale;
  String get weightLabel;
  String get heightLabel;
  String get unitKg;
  String get unitCm;
  String get pickerDecrease;
  String get pickerIncrease;
  String get rulerHint;
  String get levelLabel;
  String get levelBeginner;
  String get levelIntermediate;
  String get levelAdvanced;
  String get basicDataSave;
  String get notNow;

  // ── Asistente «Preparar el entreno» ───────────────────────────────────
  String get wizardGoalTitle;
  String get wizardAboutYouTitle;
  String get wizardAvailabilityTitle;
  String get wizardSummaryTitle;
  String wizardStepOf(int step, int total);
  String get sportLabel;
  String get sportCycling;
  String get sportRunning;
  String get intentLabel;
  String get intentRace;
  String get intentIconicClimb;
  String get intentImproveSkill;
  String get intentKeepFit;
  String get aboutYouLevel;
  String get aboutYouWeightHeight;
  String get aboutYouBirthDate;
  String get done;
  String get availabilityHint;
  List<String> get weekdayInitials;
  List<String> get weekdayNames;
  String get warmUpLabel;
  String warmUpMinutes(int minutes);
  String get save;
  String get summaryGoal;
  String get summaryDaysPerWeek;
  String get summaryWeeklyHours;
  String get summaryFtp;
  String hours(double hours);
  String watts(int watts);
  String get planBuilding;
  String get startTraining;
  String get errorLoadGoals;

  // ── Validación del onboarding ─────────────────────────────────────────
  String get validationRequired;
  String get validationDateInvalid;
  String validationTooYoung(int minAge);
  String validationWeightRange(int min, int max);
  String validationHeightRange(int min, int max);
  String get validationGoalRequired;
  String get validationDaysRequired;
}

/// Español (Colombia): textos tal como están en Penpot.
class AppStringsEs extends AppStrings {
  const AppStringsEs();

  static const _months = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', //
    'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];
  static const _monthsShort = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
    'jul', 'ago', 'sept', 'oct', 'nov', 'dic',
  ];
  static const _weekdays = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  @override
  String get appTitle => 'ELSA 360';
  @override
  String get brandName => 'ELSA360';
  @override
  String get brandTagline => 'Comunidad Endurance';
  @override
  String get back => 'Volver';
  @override
  String get retry => 'Reintentar';
  @override
  String get loading => 'Cargando';

  @override
  String get continueWithGoogle => 'Continúa con Google';
  @override
  String get continueWithApple => 'Continúa con Apple';
  @override
  String get orWithEmail => 'o con tu correo';
  @override
  String get emailLabel => 'Email';
  @override
  String get emailPlaceholder => 'tu@email.com';
  @override
  String get passwordLabel => 'Contraseña';
  @override
  String get passwordPlaceholder => 'Tu contraseña';
  @override
  String get termsOfService => 'Términos del Servicio';
  @override
  String get privacyPolicy => 'Política de Privacidad';
  @override
  String get alreadyHaveAccount => '¿Ya tienes cuenta?';
  @override
  String get signInLink => 'Inicia sesión';

  @override
  String get loginTitle => 'Iniciar sesión';
  @override
  String get loginSubtitle => 'Bienvenido de vuelta, atleta';
  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';
  @override
  String get loginButton => 'ENTRAR';
  @override
  String get noAccount => '¿No tienes cuenta?';
  @override
  String get signUpLink => 'Regístrate';
  @override
  String get loginLegalPrefix => 'Al iniciar sesión aceptas nuestros';
  @override
  String get loginLoading => 'Entrando a tu cuenta';
  @override
  String get passwordUpdated =>
      'Contraseña actualizada con éxito. Ya puedes iniciar sesión.';

  @override
  String get registerTitle => 'Crear cuenta';
  @override
  String get registerSubtitle => 'Únete a la comunidad endurance';
  @override
  String get fullNameLabel => 'Nombre completo';
  @override
  String get fullNamePlaceholder => 'Carlos Rueda';
  @override
  String get acceptTermsLabel => 'He leído y acepto';
  @override
  String get registerButton => 'CREAR CUENTA';
  @override
  String referralTitle(String inviterName) => 'Te invitó $inviterName';
  @override
  String referralMessage(String code, String inviterName) =>
      'Código $code aplicado. $inviterName gana puntos si pagas ELSA Pro.';

  @override
  String get verifyTitle => 'Verifica tu cuenta';
  @override
  String verifySubtitle(String email) => 'Ingresa el código enviado a $email';
  @override
  String get verifyNotice => '¡Revisa tu email para confirmar tu cuenta!';
  @override
  String get verifyCodeLabel => 'Código de verificación';
  @override
  String get codePlaceholder => 'Código de 6 dígitos';
  @override
  String get verifyButton => 'Confirmar Registro';
  @override
  String get verifyResend => '¿No te llegó?';
  @override
  String resendCountdown(int seconds) =>
      'Puedes pedir otro código en $seconds segundos.';

  @override
  String get resetTitle => 'Restablecer contraseña';
  @override
  String get resetRequestSubtitle => 'Te enviaremos un código de recuperación';
  @override
  String get resetSendCode => 'ENVIAR CÓDIGO';
  @override
  String get resetConfirmSubtitle =>
      'Ingresa el código de 6 dígitos y tu nueva clave';
  @override
  String get resetCodeSent =>
      'Código enviado. Revisa tu bandeja principal o la carpeta de spam.';
  @override
  String get resetCodeLabel => 'Código de recuperación';
  @override
  String get resetResendCode => 'Reenviar código';
  @override
  String get newPasswordLabel => 'Nueva contraseña';
  @override
  String get confirmPasswordLabel => 'Confirmar contraseña';
  @override
  String get resetButton => 'Restablecer contraseña';
  @override
  String get resetCancel => 'Cancelar y volver al inicio';

  @override
  String get deactivatedTitle => 'Tu cuenta está desactivada';
  @override
  String deactivatedMessage(DateTime until) =>
      'Puedes reactivarla hasta el ${until.day} de ${_months[until.month - 1]} '
      'de ${until.year}.';
  @override
  String get reactivateButton => 'Reactivar mi cuenta';
  @override
  String get exitButton => 'Salir';

  @override
  String get termsSheetTitle => 'Términos y Privacidad';
  @override
  String get termsSheetMessage =>
      'Para continuar usando ELSA360, acepta nuestros Términos del Servicio y '
      'Política de Privacidad.';
  @override
  String get termsAcceptButton => 'Aceptar y continuar';
  @override
  String get termsSaveError =>
      'No pudimos guardar tu aceptación. Revisa tu conexión e inténtalo de '
      'nuevo.';

  // Los mensajes marcados «propuesto» no están en Penpot: pendientes de
  // revisión por diseño.
  @override
  String get errorInvalidCredentials => // propuesto
      'El correo o la contraseña no coinciden. Revísalos e inténtalo de nuevo.';
  @override
  String get errorExpired => 'Tu intento de entrar venció. Inténtalo de nuevo.';
  @override
  String get errorGeneric => 'Algo salió mal. Inténtalo de nuevo.';
  @override
  String get errorForbidden => 'No tienes acceso a esta sección';
  @override
  String get errorEmailInUse => // propuesto
      'Ya hay una cuenta con este correo. Inicia sesión o usa otro correo.';
  @override
  String get errorInvalidCode => 'Ese código no es válido o venció.';
  @override
  String errorTooManyRequests(int seconds) => resendCountdown(seconds);

  @override
  String get validationEmailEmpty => 'Escribe tu correo.'; // propuesto
  @override
  String get validationEmailInvalid => // propuesto
      'Revisa el correo: debe verse como tu@email.com.';
  @override
  String get validationPasswordEmpty => 'Escribe tu contraseña.'; // propuesto
  @override
  String validationPasswordTooShort(int min) => 'Usa al menos $min caracteres.'; // propuesto
  @override
  String get validationNameEmpty => 'Escribe tu nombre completo.'; // propuesto
  @override
  String validationCode(int length) => 'El código tiene $length dígitos.'; // propuesto
  @override
  String get validationPasswordsMismatch => // propuesto
      'Las contraseñas no coinciden.';
  @override
  String get validationTermsRequired => 'Debes aceptar para continuar';

  @override
  String homeGreeting(String firstName, DateTime now) {
    final h = now.hour;
    final part = h < 12
        ? 'Buenos días'
        : h < 19
        ? 'Buenas tardes'
        : 'Buenas noches';
    return '$part, $firstName';
  }

  @override
  String homeDate(DateTime now) =>
      '${_weekdays[now.weekday - 1]} · ${now.day} ${_monthsShort[now.month - 1]}';
  @override
  String get navHome => 'Inicio';
  @override
  String get navTraining => 'Entreno';
  @override
  String get navCoach => 'Coach';
  @override
  String get navCommunity => 'Comunidad';
  @override
  String get navProfile => 'Perfil';
  @override
  String get signOutTitle => 'Cerrar sesión'; // propuesto
  @override
  String get signOutMessage => // propuesto
      'Tendrás que volver a entrar con tu correo o tu cuenta de Google o Apple.';
  @override
  String get signOutConfirm => 'Cerrar sesión'; // propuesto
  @override
  String get cancel => 'Cancelar';

  // ── Onboarding · comunes ──────────────────────────────────────────────
  @override
  String get continueLabel => 'Continuar';
  @override
  String get close => 'Cerrar';
  @override
  String get previousStep => 'Paso anterior'; // propuesto
  @override
  String get onboardingSkip => 'Saltar'; // propuesto
  @override
  String get errorSaveProgress =>
      'No pudimos guardar tu avance. Inténtalo de nuevo.';
  @override
  String get comingSoon => 'Muy pronto podrás hacerlo desde aquí.'; // propuesto

  // ── Onboarding · pantalla de dispositivo ──────────────────────────────
  @override
  String get deviceOverline => 'Último paso';
  @override
  String get deviceTitle => 'Conecta tu reloj o app';
  @override
  String get deviceSubtitle =>
      'Conecta ahora y te traemos tus últimas semanas de entrenamiento. '
      'Si prefieres, hazlo después desde tu perfil.';
  @override
  String deviceDestination(String destination) =>
      'Estás a un paso de llegar a $destination.\n'
      'Tu cuenta ya está lista. Conecta tu dispositivo o hazlo después.';
  @override
  String get deviceLater => 'Después';
  @override
  String get integrationGarmin => 'Garmin';
  @override
  String get integrationStrava => 'Strava';
  @override
  String get integrationPolar => 'Polar';
  @override
  String get integrationWahoo => 'Wahoo';
  @override
  String get integrationHammerhead => 'Hammerhead';
  @override
  String get integrationAppleHealth => 'Apple Health';
  @override
  String get healthPermissionDenied => // propuesto
      'No diste permiso para leer Apple Health. Puedes activarlo en Ajustes.';
  @override
  String get openSettings => 'Abrir Ajustes'; // propuesto
  @override
  String integrationConnectError(String name) => // propuesto
      'No pudimos conectar $name. Inténtalo de nuevo.';

  // ── Primeros pasos ────────────────────────────────────────────────────
  @override
  String get gettingStartedTitle => 'Primeros pasos';
  @override
  String get stepCompleteProfile => 'Completa tus datos';
  @override
  String get stepSyncDevices => 'Sincroniza tus dispositivos';
  @override
  String get stepAiTeam => 'Conoce y configura tu equipo IA';
  @override
  String get stepSeasonGoals => 'Define tus objetivos de temporada';
  @override
  String get stepConnectPeople => 'Conecta con los tuyos';
  @override
  String get stepJoinCommunities => 'Únete a las comunidades';
  @override
  String get stepNearbyEvents => 'Mira qué eventos hay cerca';
  @override
  String get stepNutrition => 'Optimiza tu nutrición';
  @override
  String gettingStartedEntryTitle(int done, int total) =>
      'Primeros pasos $done/$total';
  @override
  String get gettingStartedEntryBody => 'Retoma los pasos que te faltan';

  // ── Puerta de datos básicos ───────────────────────────────────────────
  @override
  String get basicDataOverline => 'Datos básicos';
  @override
  String get basicDataTitle => 'Antes de tu objetivo';
  @override
  String get basicDataMessage =>
      'Con estos datos calculamos tus zonas, tu carga y tu plan. '
      'Solo te pedimos los que faltan.';
  @override
  String get birthDateLabel => 'Fecha de nacimiento';
  @override
  List<String> get monthLabelsShort => [
    for (final m in _monthsShort) '${m[0].toUpperCase()}${m.substring(1)}',
  ];
  @override
  String longDate(DateTime date) =>
      '${date.day} de ${_months[date.month - 1]} de ${date.year}';
  @override
  String yearsOld(int years) => '$years años'; // propuesto
  @override
  String get dayLabel => 'Día'; // propuesto (lectores de pantalla)
  @override
  String get monthLabel => 'Mes'; // propuesto (lectores de pantalla)
  @override
  String get yearLabel => 'Año'; // propuesto (lectores de pantalla)
  @override
  String get dateHint => 'Gira las ruedas para elegir'; // propuesto
  @override
  String get sexLabel => 'Sexo';
  @override
  String get sexMale => 'Masculino';
  @override
  String get sexFemale => 'Femenino';
  @override
  String get weightLabel => 'Peso actual (kg)';
  @override
  String get heightLabel => 'Estatura (cm)';
  @override
  String get unitKg => 'kg';
  @override
  String get unitCm => 'cm';
  @override
  String get pickerDecrease => 'Restar'; // propuesto (lectores de pantalla)
  @override
  String get pickerIncrease => 'Sumar'; // propuesto (lectores de pantalla)
  @override
  String get rulerHint => 'Desliza la regla o usa − y +'; // propuesto
  @override
  String get levelLabel => 'Nivel deportivo';
  @override
  String get levelBeginner => 'Principiante';
  @override
  String get levelIntermediate => 'Intermedio';
  @override
  String get levelAdvanced => 'Avanzado';
  @override
  String get basicDataSave => 'Guardar y continuar';
  @override
  String get notNow => 'Ahora no';

  // ── Asistente «Preparar el entreno» ───────────────────────────────────
  @override
  String get wizardGoalTitle => 'Tu deporte';
  @override
  String get wizardAboutYouTitle => 'Cuéntanos de ti';
  @override
  String get wizardAvailabilityTitle => 'Disponibilidad y calentamiento';
  @override
  String get wizardSummaryTitle => 'Tu plan personalizado, creado por ELSA';
  @override
  String wizardStepOf(int step, int total) => 'Paso $step de $total';
  @override
  String get sportLabel => 'Deporte'; // propuesto (solo lectores de pantalla)
  @override
  String get sportCycling => 'Ciclismo';
  @override
  String get sportRunning => 'Running';
  @override
  String get intentLabel => 'Intención';
  @override
  String get intentRace => 'Carrera';
  @override
  String get intentIconicClimb => 'Puerto emblemático';
  @override
  String get intentImproveSkill => 'Mejorar habilidad';
  @override
  String get intentKeepFit => 'Mantener la forma';
  @override
  String get aboutYouLevel => 'Nivel';
  @override
  String get aboutYouWeightHeight => 'Peso y estatura';
  @override
  String get aboutYouBirthDate => 'Fecha de nacimiento';
  @override
  String get done => 'Listo';
  @override
  String get availabilityHint =>
      'Elige los días que entrenas. Luego ajusta las horas de cada día.';
  @override
  List<String> get weekdayInitials => const ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
  @override
  List<String> get weekdayNames => _weekdays;
  @override
  String get warmUpLabel => 'Calentamiento';
  @override
  String warmUpMinutes(int minutes) => '$minutes min';
  @override
  String get save => 'Guardar';
  @override
  String get summaryGoal => 'Tu objetivo';
  @override
  String get summaryDaysPerWeek => 'Días / semana';
  @override
  String get summaryWeeklyHours => 'Disponibilidad semanal total';
  @override
  String get summaryFtp => 'Valores iniciales · FTP';
  @override
  String hours(double hours) {
    final whole = hours == hours.roundToDouble();
    final text = whole
        ? hours.toStringAsFixed(0)
        : hours.toStringAsFixed(1).replaceAll('.', ',');
    return '$text h';
  }

  @override
  String watts(int watts) => '$watts W';
  @override
  String get planBuilding =>
      'Estamos armando tu plan. Te avisamos cuando esté listo.';
  @override
  String get startTraining => 'Empezar a entrenar';
  @override
  String get errorLoadGoals => // propuesto
      'No pudimos cargar los objetivos. Inténtalo de nuevo.';

  // ── Validación del onboarding ─────────────────────────────────────────
  @override
  String get validationRequired => 'Completa este dato.'; // propuesto
  @override
  String get validationDateInvalid => // propuesto
      'Escribe una fecha válida (DD/MM/AAAA).';
  @override
  String validationTooYoung(int minAge) =>
      'Debes tener al menos $minAge años para usar ELSA.';
  @override
  String validationWeightRange(int min, int max) => // propuesto
      'Escribe un peso entre $min y $max kg.';
  @override
  String validationHeightRange(int min, int max) => // propuesto
      'Escribe una estatura entre $min y $max cm.';
  @override
  String get validationGoalRequired => // propuesto
      'Elige una intención y un objetivo para continuar.';
  @override
  String get validationDaysRequired => 'Elige al menos un día.'; // propuesto
}

/// Entrega un [AppStrings] distinto al de por defecto (otro idioma).
class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    super.key,
    required this.strings,
    required super.child,
  });

  final AppStrings strings;

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      strings != oldWidget.strings;
}

extension AppStringsContext on BuildContext {
  /// Atajo: `context.strings.loginTitle`.
  AppStrings get strings => AppStrings.of(this);
}
