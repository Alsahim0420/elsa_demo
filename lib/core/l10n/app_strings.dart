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

  // ── Inicio · barra superior ───────────────────────────────────────────
  String get homePlanFree;
  String homePlanTrial(int days);
  String get homePlanPremium;
  String homePlanRenewing(int days);
  String homeNotifications(int unread);
  String get homeCalendar;
  String get homeAccountMenu;
  String get menuMyProfile;
  String get menuSettings;
  String get menuSignOut;

  // ── Inicio · tarjetas ─────────────────────────────────────────────────
  String get homeCountdownOverline;
  String homeCountdown(int weeks, DateTime date);
  String get homeProgress;
  String get homeTodayOverline;
  String homeWeekProgress(double progress);
  String get homeStartSession;
  String get homeRestTitle;
  String get homeRestBody;
  String get homeSeePlan;
  String get homeGoalOverline;
  String get homeGoalTitle;
  String get homeGoalBody;
  String get homeDefineGoal;
  String get homeEventOverline;
  String homeEventIn(int days);
  String homeEventBody(int days);
  String get homeWantRacePlan;
  String get homeCoachOverline;
  String get homeTalkToCoach;
  String get homeTrouble;

  // ── Inicio · feed ─────────────────────────────────────────────────────
  String get homeFeedLabel;
  String get homeFeedSocial;
  String homeFeedSocialCount(int count);
  String get homeFeedMine;
  String get homePlannedActivities;
  String get homeDoneActivities;
  String get homeFeedEmpty;
  String get homeFeedError;
  String homeSessionDate(DateTime date);
  String get homeSoonTitle;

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

  // ── Objetivos y plan · formatos ───────────────────────────────────────
  List<String> get weekdayShort;
  String dayMonth(DateTime date);
  String shortDate(DateTime date);
  String mediumDate(DateTime date);
  String weekdayDayMonth(DateTime date);
  String eventDate(DateTime date, int hour, int minute);
  String days(int days);
  String km(double km);
  String goalDistance(double km, {required bool running});
  String meters(double meters);
  String metersGain(int meters);
  String durationHm(Duration d);
  String pace(int secondsPerKm);
  String speed(int secondsPerKm);
  String hoursShort(double hours);
  String get badgeOfficial;
  String get badgeProposed;
  String get badgePremium;
  String get noData;

  // ── Objetivos y plan · puerta del objetivo ────────────────────────────
  String get goalGateTitle;
  String get goalSearchPlaceholder;
  String goalCardBody(String date, String distance);
  String get goalNoResults;
  String goalCreate(String name);
  String get goalAlreadyInCatalog;
  String get newGoalOverline;
  String newGoalTitle(String name);
  String get similarTitle;
  String get similarMessage;
  String get goalNameLabel;
  String get raceDateLabel;
  String get distanceKmLabel;
  String get cityLabel;
  String get cityPlaceholder;
  String get addGpx;
  String get gpxAdded;
  String get createAndChoose;
  String get backToList;

  // ── Objetivos y plan · detalle y ranking ──────────────────────────────
  String get proposedByElsa;
  String proposedBy(String name);
  String get proposedByYou;
  String get goalDate;
  String get goalPlace;
  String get goalDistanceLabel;
  String get goalElevation;
  String get goalDaysLeft;
  String get goalTabsLabel;
  String get tabInfo;
  String get tabRanking;
  String get joinGoal;
  String get buildRacePlan;
  String get rankingSubtitle;
  String get rankingMetricLabel;
  String get metricDistance;
  String get metricElevation;
  String rankingRow(int position, String name);
  String get you;
  String get rankingEmptyTitle;
  String get rankingEmpty;
  String get rankingStatsHidden;
  String get replaceTitle;
  String replaceMessage(String plan);
  String get replaceNote;
  String get replaceConfirm;

  // ── Objetivos y plan · mi propia carrera ──────────────────────────────
  String get racePlanTitle;
  String get racePlanEntryHint;
  String get ownRace;
  String get catalogRace;
  String get raceNameLabel;
  String get raceNamePlaceholder;
  String get distancePlaceholder;
  String get startTimeLabel;
  String get searchRoute;
  String get proposedRoutes;
  String routeSummary(String distance, String? gain);
  String get routeProfileTitle;
  String get routeNoProfile;
  String get gpxNoElevation;
  String get gpxFromActivity;
  String get raceNotFound;
  String get elevationLabel;
  String get unsupportedFormat;
  String get generatingPlan;
  String get raceSaved;
  String get weekTitle;
  String get eventInWeek;
  String planOpensOn(DateTime date);
  String get seeMyRacePlan;

  // ── Objetivos y plan · plan de carrera ────────────────────────────────
  String get racePlanOverline;
  String get routeLabel;
  String get routeCatalogPattern;
  String get routeCatalogGpx;
  String get routeUploaded;
  String get noGpxMessage;
  String get uploadGpx;
  String get yourData;
  String get weightKgLabel;
  String get generateMyPlan;
  String get myPlanNormal;
  String get myPlanPreview;
  String get targetTime;
  String get paceLabel;
  String get speedLabel;
  String get targetTimeInfo;
  String get paceInfo;
  String get distanceInfo;
  String get planTabsLabel;
  String get tabTactics;
  String get tabPerKm;
  String get tabAll;
  String kmRange(int from, int to);
  String kmSingle(int km);
  String get milestonesTitle;
  String fuelWithWater(String fuel, int ml);
  String get fuelGel;
  String get fuelCaffeineGel;
  String regeneratePlan(int left, int total);
  String get hydrationTitle;
  String hourLabel(int hour);
  String hydrationValue(int ml, {required bool electrolytes});
  String get nutritionTitle;
  String nutritionValue(int gels, int grams);
  String get raceTomorrowTitle;
  String get raceTomorrowMessage;
  String get changeDateTitle;
  String get changeDateMessage;
  String get saveDate;
  String get freeNoFueling;
  String get goPremiumTitle;
  String get goPremiumBody;
  String get becomePremium;

  // ── Objetivos y plan · Premium ────────────────────────────────────────
  String get premiumTitle;
  String get premiumMessage;
  String get tierFree;
  String get tierFreeBody;
  String get tierPremium;
  String get tierPremiumBody;
  String get wantPremium;
  String get seePremium;
  String get maybeLater;
  String get premiumActivated;

  // ── Objetivos y plan · sesión ─────────────────────────────────────────
  String sessionTitle(String sport, int minutes);
  String get sportCyclingLower;
  String get sportRunningLower;
  String get sessionPlanned;
  String get sessionSkipped;
  String get sessionDone;
  String get sessionModeLabel;
  String get modeIndoor;
  String get modeOutdoor;
  String get targetLoad;
  String tss(int tss);
  String get blockWarmUp;
  String get blockMain;
  String get blockCoolDown;
  String blockCaption(int minutes, int zone);
  String get reschedule;
  String get sendToDevice;
  String get sessionMarkedDone;
  String get undo72h;
  String get sessionUndone;
  String get sessionMoved;
  String get sessionSent;
  String get skippedTitle;
  String get skippedMessage;
  String get skipReasonLabel;
  String get noSkipReason;
  String get markDone;
  String get rescheduleAgain;
  String get talkToCoach;
  String get rescheduleTitle;
  String get rescheduleMessage;
  String get todayIn;
  String get newDay;
  String get moveSession;

  // ── Objetivos y plan · Inicio (provisional) y errores ─────────────────
  String get trainingCardTitle;
  String get findGoal;
  String get todaySession;
  String get thisWeek;
  String sessionRow(String day, String title);
  String get goalsErrorTitle;
  String get goalsLoadFailed;
  String get goalsSaveFailed;
  String get quotaExhausted;
  String get validationDistanceRange;
  String get validationTimeInvalid;
  String get validationElevationRange;
  String get validationDayRequired;
  String get validationRacePast;
  String get gpxInvalid;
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

  // ── Inicio · barra superior ───────────────────────────────────────────
  @override
  String get homePlanFree => 'Quiero ser Premium';
  @override
  String homePlanTrial(int days) =>
      days == 1 ? '1 día Premium' : '$days días Premium';
  @override
  String get homePlanPremium => 'PREMIUM';
  @override
  String homePlanRenewing(int days) => days == 1
      ? 'Renueva en 1 día' // propuesto
      : 'Renueva en $days días';
  @override
  String homeNotifications(int unread) =>
      unread ==
          0 // propuesto
      ? 'Notificaciones'
      : unread == 1
      ? 'Notificaciones, 1 sin leer'
      : 'Notificaciones, $unread sin leer';
  @override
  String get homeCalendar => 'Calendario'; // propuesto
  @override
  String get homeAccountMenu => 'Menú de tu cuenta'; // propuesto
  @override
  String get menuMyProfile => 'Mi Perfil';
  @override
  String get menuSettings => 'Configuración';
  @override
  String get menuSignOut => 'Cerrar sesión';

  // ── Inicio · tarjetas ─────────────────────────────────────────────────
  @override
  String get homeCountdownOverline => 'Cuenta regresiva';
  @override
  String homeCountdown(int weeks, DateTime date) =>
      '$weeks sem · ${date.day} ${_monthsShort[date.month - 1]} ${date.year}';
  @override
  String get homeProgress => 'Avance';
  @override
  String get homeTodayOverline => 'Hoy · entreno';
  @override
  String homeWeekProgress(double progress) =>
      '${(progress * 100).round()}% de la semana';
  @override
  String get homeStartSession => 'Empezar sesión';
  @override
  String get homeRestTitle => 'Día de descanso';
  @override
  String get homeRestBody => 'Recupera o muévete suave';
  @override
  String get homeSeePlan => 'Ver mi plan';
  @override
  String get homeGoalOverline => 'Tu objetivo';
  @override
  String get homeGoalTitle => 'Define tu meta de la temporada';
  @override
  String get homeGoalBody =>
      'Tu plan de entreno se arma en torno a tu meta. Elígela y ELSA te '
      'programa las sesiones.';
  @override
  String get homeDefineGoal => 'Definir objetivo';
  @override
  String get homeEventOverline => 'Próximo evento con tu comunidad';
  @override
  String homeEventIn(int days) => switch (days) {
    <= 0 => 'hoy', // propuesto
    1 => 'mañana', // propuesto
    _ => 'en $days días',
  };
  @override
  String homeEventBody(int days) =>
      'Próximo evento con tu comunidad · ${homeEventIn(days)}';
  @override
  String get homeWantRacePlan => 'Quiero mi plan de carrera';
  @override
  String get homeCoachOverline => 'Tu coach dice';
  @override
  String get homeTalkToCoach => 'Hablar con coach';
  @override
  String get homeTrouble => '¿Problemas al cargar? Desliza para refrescar.';

  // ── Inicio · feed ─────────────────────────────────────────────────────
  @override
  String get homeFeedLabel => 'Feed'; // propuesto
  @override
  String get homeFeedSocial => 'FEED SOCIAL';
  @override
  String homeFeedSocialCount(int count) =>
      count == 0 ? homeFeedSocial : 'FEED SOCIAL · $count';
  @override
  String get homeFeedMine => 'MI FEED';
  @override
  String get homePlannedActivities => 'Actividades planeadas';
  @override
  String get homeDoneActivities => 'Actividades realizadas';
  @override
  String get homeFeedEmpty => 'Aún no hay actividad';
  @override
  String get homeFeedError => 'No se pudieron cargar las actividades';
  @override
  String homeSessionDate(DateTime date) =>
      '${_weekdaysShort[date.weekday - 1]} ${date.day} '
      '${_monthsShort[date.month - 1]}';
  @override
  String get homeSoonTitle => 'Muy pronto'; // propuesto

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

  // ── Objetivos y plan · formatos ───────────────────────────────────────
  static const _weekdaysShort = [
    'lun',
    'mar',
    'mié',
    'jue',
    'vie',
    'sáb',
    'dom',
  ];

  static String _cap(String s) => '${s[0].toUpperCase()}${s.substring(1)}';

  /// Miles con punto («2.100»).
  static String _thousands(int n) {
    final digits = n.abs().toString();
    final b = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) b.write('.');
      b.write(digits[i]);
    }
    return b.toString();
  }

  /// Un decimal con coma, sin «,0».
  static String _decimal(double v) => v == v.roundToDouble()
      ? _thousands(v.round())
      : v.toStringAsFixed(1).replaceAll('.', ',');

  @override
  List<String> get weekdayShort => [for (final d in _weekdaysShort) _cap(d)];
  @override
  String dayMonth(DateTime date) => '${date.day} de ${_months[date.month - 1]}';
  @override
  String shortDate(DateTime date) =>
      '${_weekdaysShort[date.weekday - 1]} ${date.day} '
      '${_monthsShort[date.month - 1]} ${date.year}';
  @override
  String mediumDate(DateTime date) =>
      '${date.day} ${_monthsShort[date.month - 1]} ${date.year}';
  @override
  String weekdayDayMonth(DateTime date) =>
      '${_weekdays[date.weekday - 1]} ${date.day} '
      '${_monthsShort[date.month - 1]}';
  @override
  String eventDate(DateTime date, int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final period = hour < 12 ? 'a. m.' : 'p. m.';
    return '${_cap(_weekdaysShort[date.weekday - 1])} ${date.day} '
        '${_monthsShort[date.month - 1]} · '
        '$h12:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  String days(int days) => days == 1 ? '1 día' : '$days días';
  @override
  String km(double km) => '${_decimal(km)} km';
  @override
  String goalDistance(double km, {required bool running}) =>
      running ? '${km.round()}K' : this.km(km);
  @override
  String meters(double meters) => '${_thousands(meters.round())} m';
  @override
  String metersGain(int meters) => '${_thousands(meters)} m D+';
  @override
  String durationHm(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60;
    return h == 0 ? '$m min' : '$h h $m min';
  }

  @override
  String pace(int secondsPerKm) =>
      '${secondsPerKm ~/ 60}:${(secondsPerKm % 60).toString().padLeft(2, '0')} /km';
  @override
  String speed(int secondsPerKm) => // propuesto (ciclismo)
      '${(3600 / secondsPerKm).toStringAsFixed(1).replaceAll('.', ',')} km/h';
  @override
  String hoursShort(double hours) => hours == 0
      ? '0'
      : hours == hours.roundToDouble()
      ? '${hours.round()}h'
      : _decimal(hours);
  @override
  String get badgeOfficial => 'Oficial';
  @override
  String get badgeProposed => 'Propuesta';
  @override
  String get badgePremium => 'Premium';
  @override
  String get noData => 'Sin dato'; // propuesto

  // ── Objetivos y plan · puerta del objetivo ────────────────────────────
  @override
  String get goalGateTitle => '¿Para qué deporte quieres entrenar?';
  @override
  String get goalSearchPlaceholder => 'Buscar objetivos';
  @override
  String goalCardBody(String date, String distance) => '$date · $distance';
  @override
  String get goalNoResults => 'No hay objetivos que coincidan';
  @override
  String goalCreate(String name) => 'Crear «$name»';
  @override
  String get goalAlreadyInCatalog =>
      'Eso ya está en el catálogo para ese año: búscalo y elígelo.';
  @override
  String get newGoalOverline => 'Carrera nueva';
  @override
  String newGoalTitle(String name) => 'Crear «$name» con sugerencias';
  @override
  String get similarTitle => '¿Es alguna de estas?';
  @override
  String get similarMessage =>
      'Elige una para no duplicarla. Si no es ninguna, crea la tuya abajo.';
  @override
  String get goalNameLabel => 'Nombre';
  @override
  String get raceDateLabel => 'Fecha de la carrera';
  @override
  String get distanceKmLabel => 'Distancia (km)';
  @override
  String get cityLabel => 'Ciudad';
  @override
  String get cityPlaceholder => 'Ej.: Guatapé, Antioquia'; // propuesto
  @override
  String get addGpx => 'Agregar la ruta (GPX)';
  @override
  String get gpxAdded => 'Ruta agregada'; // propuesto
  @override
  String get createAndChoose => 'Crear y elegir';
  @override
  String get backToList => 'Volver a la lista';

  // ── Objetivos y plan · detalle y ranking ──────────────────────────────
  @override
  String get proposedByElsa => 'Propuesto por ELSA';
  @override
  String proposedBy(String name) => 'Propuesto por $name';
  @override
  String get proposedByYou => 'Propuesto por ti'; // propuesto
  @override
  String get goalDate => 'Fecha';
  @override
  String get goalPlace => 'Lugar';
  @override
  String get goalDistanceLabel => 'Distancia';
  @override
  String get goalElevation => 'Elevación';
  @override
  String get goalDaysLeft => 'Faltan';
  @override
  String get goalTabsLabel => 'Secciones del objetivo'; // propuesto
  @override
  String get tabInfo => 'Información';
  @override
  String get tabRanking => 'Ver ranking';
  @override
  String get joinGoal => 'Unirse al Objetivo';
  @override
  String get buildRacePlan => 'Armar mi plan de carrera'; // propuesto
  @override
  String get rankingSubtitle =>
      'Últimas 4 semanas · km y desnivel de los inscritos';
  @override
  String get rankingMetricLabel => 'Métrica del ranking'; // propuesto
  @override
  String get metricDistance => 'Distancia';
  @override
  String get metricElevation => 'Desnivel';
  @override
  String rankingRow(int position, String name) => '$position · $name';
  @override
  String get you => 'Tú';
  @override
  String get rankingEmptyTitle => 'Aún no hay ranking'; // propuesto
  @override
  String get rankingEmpty =>
      'Nadie ha registrado actividades en las últimas 4 semanas.';
  @override
  String get rankingStatsHidden =>
      'Tienes las estadísticas apagadas: solo tú ves tu fila. Actívalas en '
      'tu perfil para aparecer en el ranking.';
  @override
  String get replaceTitle => '¿Reemplazar tu plan actual?';
  @override
  String replaceMessage(String plan) =>
      'Tu objetivo nuevo toma el relevo de «$plan»: ese plan se cierra '
      '(queda en tu historial) y entrenas para este. Si está a más de 24 '
      'semanas, un puente de mantenimiento te lleva hasta él.';
  @override
  String get replaceNote =>
      'Tu plan se arma de nuevo para el objetivo nuevo; no arrastra el '
      'progreso del plan actual.';
  @override
  String get replaceConfirm => 'Reemplazar y seguir';

  // ── Objetivos y plan · mi propia carrera ──────────────────────────────
  @override
  String get racePlanTitle => 'Plan de Carrera';
  @override
  String get racePlanEntryHint => 'Elige cómo armar tu plan de carrera';
  @override
  String get ownRace => 'Mi propia carrera';
  @override
  String get catalogRace => 'Carrera del catálogo';
  @override
  String get raceNameLabel => 'Nombre de la carrera';
  @override
  String get raceNamePlaceholder => 'Ej.: Maratón de Medellín';
  @override
  String get distancePlaceholder => 'Ej.: 42';
  @override
  String get startTimeLabel => 'Hora de largada';
  @override
  String get searchRoute => 'Buscar ruta';
  @override
  String get proposedRoutes => 'Rutas propuestas'; // propuesto
  @override
  String routeSummary(String distance, String? gain) =>
      gain == null ? distance : '$distance · $gain';
  @override
  String get routeProfileTitle => 'Perfil de la ruta';
  @override
  String get routeNoProfile => 'Sin perfil';
  @override
  String get gpxNoElevation =>
      'Este GPX no trae altimetría: no inventamos el desnivel.';
  @override
  String get gpxFromActivity =>
      'Tomamos tu actividad como la ruta de la carrera.';
  @override
  String get raceNotFound => // propuesto
      'No encontramos esta carrera: escribe la distancia y el desnivel.';
  @override
  String get elevationLabel => 'Desnivel (m D+)';
  @override
  String get unsupportedFormat =>
      'Las carreras por etapas o multideporte no están disponibles en esta '
      'versión.';
  @override
  String get generatingPlan => 'Generando tu plan';
  @override
  String get raceSaved => 'Tu carrera quedó guardada';
  @override
  String get weekTitle => 'Tu semana';
  @override
  String get eventInWeek => 'Evento en tu semana';
  @override
  String planOpensOn(DateTime date) =>
      'Tu plan se abre el ${date.day} de ${_months[date.month - 1]} de '
      '${date.year}';
  @override
  String get seeMyRacePlan => 'Ver mi plan de carrera';

  // ── Objetivos y plan · plan de carrera ────────────────────────────────
  @override
  String get racePlanOverline => 'Plan de carrera';
  @override
  String get routeLabel => 'Recorrido';
  @override
  String get routeCatalogPattern => 'Patrón del catálogo';
  @override
  String get routeCatalogGpx => 'GPX del catálogo'; // propuesto
  @override
  String get routeUploaded => 'Tu GPX'; // propuesto
  @override
  String get noGpxMessage =>
      'Este objetivo no tiene GPX; usaremos el patrón del catálogo para '
      'armar tu plan';
  @override
  String get uploadGpx => 'Subir GPX';
  @override
  String get yourData => 'Tus datos';
  @override
  String get weightKgLabel => 'Peso (kg)';
  @override
  String get generateMyPlan => 'Generar mi plan';
  @override
  String get myPlanNormal => 'Mi plan · Normal';
  @override
  String get myPlanPreview => 'Mi plan · Vista previa';
  @override
  String get targetTime => 'Tiempo objetivo';
  @override
  String get paceLabel => 'Ritmo';
  @override
  String get speedLabel => 'Velocidad'; // propuesto (ciclismo)
  @override
  String get targetTimeInfo => // propuesto
      'Tiempo estimado para terminar con tu forma actual.';
  @override
  String get paceInfo => // propuesto
      'Ritmo medio que sostiene el tiempo objetivo.';
  @override
  String get distanceInfo => // propuesto
      'Distancia del recorrido con que se armó tu plan.';
  @override
  String get planTabsLabel => 'Vista del plan'; // propuesto
  @override
  String get tabTactics => 'Bloques tácticos';
  @override
  String get tabPerKm => 'Km a km';
  @override
  String get tabAll => 'Todo el plan';
  @override
  String kmRange(int from, int to) => 'Km $from a $to';
  @override
  String kmSingle(int km) => 'Km $km';
  @override
  String get milestonesTitle => 'Hitos que deciden la prueba';
  @override
  String fuelWithWater(String fuel, int ml) => '$fuel y $ml ml de agua';
  @override
  String get fuelGel => 'Gel';
  @override
  String get fuelCaffeineGel => 'Gel con cafeína';
  @override
  String regeneratePlan(int left, int total) =>
      'Regenerar mi plan · quedan $left de $total';
  @override
  String get hydrationTitle => 'Hidratación';
  @override
  String hourLabel(int hour) => 'Hora $hour';
  @override
  String hydrationValue(int ml, {required bool electrolytes}) =>
      electrolytes ? '$ml ml con electrolitos' : '$ml ml de agua';
  @override
  String get nutritionTitle => 'Nutrición durante';
  @override
  String nutritionValue(int gels, int grams) =>
      gels == 1 ? '1 gel de $grams g' : '$gels geles de $grams g';
  @override
  String get raceTomorrowTitle => 'Carrera mañana';
  @override
  String get raceTomorrowMessage =>
      'Tu plan de carrera trae solo táctica, nutrición e hidratación.';
  @override
  String get changeDateTitle => 'Cambiar la fecha de la carrera';
  @override
  String get changeDateMessage =>
      'Tu plan se recalcula con la nueva fecha. Elige una fecha que no haya '
      'pasado.';
  @override
  String get saveDate => 'Guardar fecha';
  @override
  String get freeNoFueling =>
      'Tu plan Free no incluye hidratación ni nutrición';
  @override
  String get goPremiumTitle => 'Pásate a Premium';
  @override
  String get goPremiumBody =>
      'Hidratación, geles por hora y nutrición para tu carrera.';
  @override
  String get becomePremium => 'Hazte Premium';

  // ── Objetivos y plan · Premium ────────────────────────────────────────
  @override
  String get premiumTitle => 'Mueve tus entrenos';
  @override
  String get premiumMessage =>
      'Con Premium cambias de fecha cualquier entreno y el plan se reajusta '
      'solo.';
  @override
  String get tierFree => 'Free';
  @override
  String get tierFreeBody => 'Tu plan sigue tal como salió.';
  @override
  String get tierPremium => 'Premium';
  @override
  String get tierPremiumBody => 'Mueves sesiones y el plan se reajusta.';
  @override
  String get wantPremium => 'Quiero ser Premium';
  @override
  String get seePremium => 'Ver todo lo que incluye Premium';
  @override
  String get maybeLater => 'Quizás luego';
  @override
  String get premiumActivated => // propuesto
      'Ya tienes Premium (simulado, sin cobro).';

  // ── Objetivos y plan · sesión ─────────────────────────────────────────
  @override
  String sessionTitle(String sport, int minutes) =>
      'Sesión de $sport · $minutes min';
  @override
  String get sportCyclingLower => 'ciclismo';
  @override
  String get sportRunningLower => 'running';
  @override
  String get sessionPlanned => 'Plan';
  @override
  String get sessionSkipped => 'Saltada';
  @override
  String get sessionDone => 'Hecho';
  @override
  String get sessionModeLabel => 'Modo';
  @override
  String get modeIndoor => 'Indoor';
  @override
  String get modeOutdoor => 'Outdoor';
  @override
  String get targetLoad => 'Carga objetivo';
  @override
  String tss(int tss) => 'TSS $tss';
  @override
  String get blockWarmUp => 'Calentamiento';
  @override
  String get blockMain => 'Trabajo principal';
  @override
  String get blockCoolDown => 'Vuelta a la calma';
  @override
  String blockCaption(int minutes, int zone) => '$minutes min en zona $zone';
  @override
  String get reschedule => 'Reprogramar';
  @override
  String get sendToDevice => 'Enviar al dispositivo';
  @override
  String get sessionMarkedDone => 'Sesión marcada como hecha';
  @override
  String get undo72h => 'Deshacer · 72h';
  @override
  String get sessionUndone => 'La sesión volvió a su estado anterior'; // propuesto
  @override
  String get sessionMoved => 'Sesión movida'; // propuesto
  @override
  String get sessionSent => 'Sesión enviada a tu dispositivo'; // propuesto
  @override
  String get skippedTitle => 'Entrenamiento saltado';
  @override
  String get skippedMessage => 'Esta sesión fue marcada como saltada.';
  @override
  String get skipReasonLabel => 'Motivo';
  @override
  String get noSkipReason => 'Sin motivo registrado.';
  @override
  String get markDone => 'Marcar como hecha';
  @override
  String get rescheduleAgain => 'Reagendar';
  @override
  String get talkToCoach => 'Hablar con coach';
  @override
  String get rescheduleTitle => 'Reprogramar sesión';
  @override
  String get rescheduleMessage =>
      'Muévela a otro día de esta semana. Tu carga total no cambia, solo '
      'cómo se reparte.';
  @override
  String get todayIn => 'Hoy en';
  @override
  String get newDay => 'Nuevo día';
  @override
  String get moveSession => 'Mover sesión';

  // ── Objetivos y plan · Inicio (provisional) y errores ─────────────────
  @override
  String get trainingCardTitle => 'Objetivos y plan'; // propuesto
  @override
  String get findGoal => 'Buscar objetivo'; // propuesto
  @override
  String get todaySession => 'Sesión de hoy'; // propuesto
  @override
  String get thisWeek => 'Esta semana'; // propuesto
  @override
  String sessionRow(String day, String title) => '$day · $title'; // propuesto
  @override
  String get goalsErrorTitle => 'Algo salió mal'; // propuesto
  @override
  String get goalsLoadFailed => // propuesto
      'No pudimos cargar esta información. Inténtalo de nuevo.';
  @override
  String get goalsSaveFailed => // propuesto
      'No pudimos guardar el cambio. Inténtalo de nuevo.';
  @override
  String get quotaExhausted => // propuesto
      'Ya usaste todas las regeneraciones de este plan.';
  @override
  String get validationDistanceRange => // propuesto
      'Escribe una distancia entre 1 y 1.000 km.';
  @override
  String get validationTimeInvalid => // propuesto
      'Escribe la hora como HH:MM (24 h).';
  @override
  String get validationElevationRange => // propuesto
      'Escribe un desnivel entre 0 y 10.000 m.';
  @override
  String get validationDayRequired => 'Elige un día.'; // propuesto
  @override
  String get validationRacePast => 'Esta carrera ya pasó.';
  @override
  String get gpxInvalid => 'El archivo GPX no es válido o pesa más de 10 MB.';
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
