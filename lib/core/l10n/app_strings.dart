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
  String get errorLinkRequired;
  String get errorPasswordResetRequired;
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
  String get homeFeedMine;
  String get homeFeedError;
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

  // ── Actividades e integraciones (Penpot · 06) ─────────────────────────
  String get devicesTitle;
  String get devicesErrorTitle;
  String get devicesLoadError;
  String get integrationDisconnected;
  String get integrationConnecting;
  String get integrationSyncing;
  String get integrationConnected;
  String get integrationError;
  String get integrationPermissionDenied;
  String get integrationReconnectRequired;
  String get integrationConnect;
  String get integrationSyncNow;
  String get integrationDisconnect;
  String get integrationReconnect;
  String integrationLastSync(DateTime at, DateTime now);
  String integrationDisconnectTitle(String name);
  String integrationDisconnectMessage(String name);
  String integrationUnlinked(String name);
  String integrationSynced(String name, int completedSessions);
  String integrationSyncError(String name);
  String oauthSuccessTitle(String name);
  String oauthSuccessMessage(String name);
  String get oauthErrorTitle;
  String oauthLinkedElsewhere(String name);
  String get oauthBackToProfile;
  String get healthTitle;
  String get healthHistory;
  String get healthReads;
  String get profileDevices;

  // ── Compartir mi ubicación (Penpot · 06) ──────────────────────────────
  String get shareLocation;
  String contactLine(String name, String phone);
  String get trackingOtherNumber;
  String get trackingOtherPlaceholder;
  String get trackingSyncCardTitle;
  String get trackingSyncCardAction;
  String get trackingDisclaimer;
  String get trackingAccept;
  String trackingConsent(List<String> names, List<String> phones);
  String get trackingPhoneInvalid;
  String get trackingNoRecipient;
  String get trackingPermissionTitle;
  String get trackingPermissionMessage;
  String get trackingGoToSettings;
  String get trackingActiveTitle;
  String get trackingActiveMessage;
  String get trackingCloseFirst;
  String get trackingSharing;
  String get trackingProfileData;
  String get trackingHeight;
  String trackingHeightValue(double meters);
  String get trackingStop;
  String get trackingSendFailed;
  String get trackingStopped;
  String get trackingStartError;
  String get trackingStopError;
  String get trackingLoadError;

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

  // ── Objetivos y plan · Pro ────────────────────────────────────────────
  String get premiumMessage;
  String get maybeLater;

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
  String get sessionSkippedNotice;
  String get skipSession;
  String get sessionMoved;
  String get sessionSent;
  String get sessionSendFailed;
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

  // ── Entreno · cabecera y secciones ────────────────────────────────────
  String get trainingOverline;
  String get trainingTitle;
  String get trainingSections;
  String get trainingTabToday;
  String get trainingTabWeek;
  String get trainingTabHistory;
  String get trainingTabNutrition;
  String get trainingTabWellness;
  String get trainingErrorTitle;
  String get trainingLoadFailed;

  // ── Entreno · Hoy ─────────────────────────────────────────────────────
  String get trainingCarousel;
  String get performanceOverline;
  String get performanceTitle;
  String get readinessLabel;
  String get readinessRecovering;
  String get readinessOptimal;
  String get readinessProductive;
  String get readinessStrained;
  String acwrRampUp(double acwr, int rampUp);
  String get fitnessLabel;
  String get formLabel;
  String get fatigueLabel;
  String metricTrend(int value, int previous);
  String get trendArrowsHint;
  String get recoveryOverline;
  String get recoveryHrv;
  String get recoveryRestingHr;
  String get recoverySleep;
  String get recoveryManual;
  String recoverySource(String metric, String source);
  String get unitMs;
  String get unitPpm;
  String sleepDuration(double hours);
  String rangeAbove(String range);
  String rangeBelow(String range);
  String get recoveryCoachTitle;
  String get recoveryCoachBody;
  String get connectDevice;
  String get recoveryFormTitle;
  String get recoverySleepLabel;
  String get recoveryRestingHrLabel;
  String get recoveryHrvLabel;
  String get recoveryUnknown;
  String get recoverySaved;
  String get recoverySaveFailed;
  String get validationSleepRange;
  String get validationRestingHrRange;
  String get validationHrvRange;
  String get todayPlanTitle;
  String todaySessionDetail(int minutes, int? zone);
  String get seeDetails;
  String get restDayBody;
  String get noPlanTitle;
  String get noPlanBody;
  String get wantTrainingPlan;
  String get loadCalendarTitle;
  String weekRange(DateTime from, DateTime to);
  String openWeek(String range);
  String durationShort(int minutes);
  String loadDone(int minutes, int tss);
  String loadPlanned(int minutes);
  String loadProgress(int doneMinutes, int plannedMinutes);
  String dayShort(DateTime date);
  String get allWeek;
  String get noSessions;
  String sessionLine(String name, int minutes);

  // ── Entreno · Semana ──────────────────────────────────────────────────
  String get volumeTitle;
  String get metricDuration;
  String get metricLoad;
  String get previousWeek;
  String get nextWeek;
  String get volumeDone;
  String get volumePlanned;
  String get volumeCompliance;
  String percent(double fraction);
  String compliance(double fraction);
  String loadTss(int tss);
  String get legendMissed;
  String volumeSummary(String done, String planned, double fraction);
  String get generatePlan;
  String get noDataTitle;
  String get noWeekData;
  String get balanceTitle;
  String get balanceSubtitle;
  String get howItWorks;
  String get balanceHelp;
  String get understood;
  String get acwrLow;
  String get acwrOptimal;
  String get acwrHigh;
  String get acwrVeryHigh;
  String acwrWithBand(double acwr, String band);
  String rampUpLine(int rampUp);
  String get zonesTitle;
  String get zonesHeartRate;
  String get zonesPower;
  String zonesSubtitle(int maxHr);
  String zoneName(int zone);
  String zoneRange(int from, int to);
  String get zonesPowerSoon;
  String get zonesNoticeTitle;
  String get zonesNoticeBody;
  String get zonesNoticeHint;
  String get trendTitle;
  String trendRange(int days);
  String get acwrLabel;
  String chartSummary(String title, int points);
  String chartDay(DateTime date);

  // ── Perfil · Mi Perfil (Penpot · 07) ──────────────────────────────────
  String profileLocation(String city, String country);
  String profileStreak(int days);
  String profileStravaSynced(Duration ago);
  String get profileStravaConnected;
  String get profileConnectStrava;
  String get profileMyQrs;
  String get profileEdit;
  String get profileEditPhoto;
  String get profileFollowing;
  String get profileFollowers;
  String get profileClubs;
  String get profileStatsTitle;
  List<String> get profileStatsPeriods;
  String get profileStatsAll;
  String get profileStatDistance;
  String get profileStatTime;
  String get profileStatElevation;
  String get profileStatActivities;
  String get profileStatEvents;
  String get profileStatChallenges;
  String profileDistance(double km, {required bool miles});
  String profileDuration(int minutes);
  String profileElevation(int meters);
  String profileCount(int value);
  String get profileRecentTitle;
  String get profileSeeAll;
  String get profileGoalsTitle;
  String get profileSeeAllGoals;
  String get profileAddGoal;
  String get profileCommunityTitle;
  String get profileClubAdmin;
  String get profilePlanTitle;
  String get profileNoActivitiesTitle;
  String get profileNoActivitiesMessage;
  String get profileZonesReview;
  String get profileZonesReviewBody;
  String get profileErrorTitle;
  String get profileLoadError;
  String get profileSummaryError;

  // ── Perfil · Editar perfil y cuenta ───────────────────────────────────
  String get editProfileTitle;
  String get personalDataTitle;
  String get trainingZonesTitle;
  String get preferencesTitle;
  String get weeklyAvailabilityTitle;
  String get privacyTitle;
  String get profileNutritionTitle;
  String get accountTitle;
  String get termsAndPrivacy;
  String get deactivateAccount;
  String get deleteAccount;
  String get deactivateTitle;
  String get deactivateMessage;
  String get deactivateConfirm;
  String get deleteTitle;
  String get deleteMessage;
  String get deleteConfirm;
  String get accountActionError;
  String get profileSaved;
  String get profilePlanMayChange;
  String get profileSaveError;
  String get unsavedTitle;
  String get unsavedMessage;
  String get unsavedDiscard;
  String get unsavedKeep;
  String get selectPlaceholder;

  // ── Perfil · Datos personales ─────────────────────────────────────────
  String get changePhoto;
  String get photoUploading;
  String get photoUnsupported;
  String get phoneLabel;
  String get phonePlaceholder;
  String get countryLabel;
  String get documentTypeLabel;
  String get documentNumberLabel;
  String get bloodTypeLabel;
  String get emergencyContactTitle;
  String get contactNameLabel;
  String get contactPhoneLabel;
  List<String> get countries;
  List<String> get documentTypes;
  List<String> get bloodTypes;
  String get errorNameTooShort;
  String get errorPhoneInvalid;
  String errorTooOld(int maxAge);
  String get errorDocumentInvalid;
  String get errorContactIncomplete;
  String get errorHoursMax;
  String get errorHoursInvalid;
  String errorThresholdRange(int min, int max, String unit);
  String get errorZoneOrder;
  String get errorZoneGap;
  String get errorZoneOverlap;
  String get errorZoneEnds;

  // ── Perfil · Zonas de entrenamiento ───────────────────────────────────
  List<String> get zonesSports;
  String get zonesHeartRateLong;
  String zonesEstimated(DateTime updated);
  String zonesCustom(DateTime updated);
  String get zonesMine;
  String zonesThresholdPower(int watts);
  String zonesThresholdHeartRate(int bpm);
  String get zonesThresholdFieldPower;
  String get zonesThresholdFieldHeartRate;
  List<String> get powerZoneNames;
  List<String> get heartRateZoneNames;
  String profileZoneName(int number, String name);
  String get unitWatts;
  String get unitBpm;
  String zoneBelow(int value, String unit);
  String zoneBetween(int from, int to, String unit);
  String zoneAbove(int value, String unit);
  String zoneEndLabel(String unit);
  String get zonesEdit;
  String get zonesReset;
  String get zonesResetTitle;
  String get zonesResetMessage;
  String get zonesResetConfirm;
  String get zonesResetDone;
  String get zonesEmptyTitle;
  String get zonesEmptyMessage;

  // ── Perfil · Disponibilidad, nutrición, preferencias y privacidad ────
  String get availabilityBlankNotice;
  List<String> get weekdayTitles;
  String get slotMorning;
  String get slotAfternoon;
  String get slotNight;
  String get maxHoursLabel;
  String get maxHoursPlaceholder;
  String get targetWeightLabel;
  String get heightLabelNutrition;
  String get bodyTypeLabel;
  List<String> get bodyTypes;
  String get dietLabel;
  List<String> get diets;
  String toTargetWeight(double kg);
  String get saveChanges;
  String get distanceUnitLabel;
  List<String> get distanceUnits;
  String get mainSportLabel;
  String get notificationsTitle;
  String get notifyEvents;
  String get notifyClubs;
  String get notifyTrainingReminders;
  String get notifySocial;
  String get notifyChallenges;
  String get notifyCoach;
  String get quietHoursLabel;
  String get quietHoursHint;
  String get quietHoursFrom;
  String get quietHoursTo;
  String get quietHoursInvalid;
  String get quietHoursSame;
  String get pushDeniedNotice;
  String get pushOpenSettings;
  String get pushOffNotice;

  // ── Notificaciones (Penpot · 13) ──────────────────────────────────────
  String get pushTitle;
  String get pushBody;
  String get pushError;
  String get pushGranted;
  String get notificationsMarkAll;
  String get notificationNew;
  String get notificationAccept;
  String get notificationDecline;
  String get notificationAccepted;
  String get notificationDeclined;
  String get notificationUnavailable;
  String get notificationDelete;
  String get notificationDeleted;
  String get notificationsEmptyTitle;
  String get notificationsEmptyBody;
  String get notificationsError;
  String get notificationsErrorBody;
  String get notificationsOffline;
  String get notificationsMoreError;
  String get notificationsMarkAllFailed;
  String get notificationsDeleteFailed;
  String get notificationsActionFailed;
  String get notificationsReadFailed;
  String get notificationsToday;
  String get notificationsYesterday;
  String get notificationsThisWeek;
  String get notificationsEarlier;
  String get notificationAgeNow;
  String notificationAgeMinutes(int minutes);
  String notificationAgeHours(int hours);
  String notificationAgeDays(int days);
  String notificationAgeDate(DateTime at);
  String notificationUnreadLabel(String title);
  String notifyPostLiked(String actor, int others);
  String notifyPostCommented(String actor);
  String notifyNewFollower(String actor);
  String get notifyClubJoinRequestTitle;
  String notifyClubJoinRequest(String actor, String club);
  String notifyClubRequestAccepted(String club);
  String notifyClubRoleChanged(String club, {required bool admin});
  String notifyClubMessage(String actor, String club);
  String notifyClubEventCreatedTitle(String club);
  String notifyClubEventCreated(String club, String event, DateTime? at);
  String notifyEventInvite(String actor);
  String notifyEventLine(String event, DateTime? at);
  String get notifyEventRegistered;
  String get notifyEventWaitlistPromoted;
  String notifyEventWaitlistPromotedBody(String event);
  String notifyEventCancelled(String event);
  String get notifyEventCancelledBody;
  String notifyEventReminder(String event);
  String notifyEventReminderBody(DateTime at);
  String notifyChallengeStarted(String name);
  String notifyChallengeEndingSoon(String name);
  String notifyDaysLeft(int days);
  String notifyChallengeGoalReached(String name);
  String notifyClubChallengeCreated(String club);
  String notifySessionToday(String name);
  String get notifySessionTodayBody;
  String get notifyCoachMessage;
  String get notifyProTrialEnding;
  String get notifyProPaymentConfirmed;
  String get notifyProPaymentConfirmedBody;
  String get notifyProRenewalFailed;
  String get notifyProRenewalFailedBody;
  String get notifyClubPointsExpiring;
  String get notifyClubPointsExpiringBody;
  String get notifyClubLevelUp;
  String get notifyClubLevelUpBody;
  String get notifyClubOrderShipped;
  String get notifyClubOrderShippedBody;
  String get notifyClubReturnApproved;
  String get notifyClubReturnApprovedBody;
  String get privacyProfileLabel;
  List<String> get privacyProfileOptions;
  String get privacyActivitiesLabel;
  List<String> get privacyActivityOptions;
  String get mapPrivacyZone;
  String get enabled;
  String get disabled;
  String get privacyMinorNotice;

  // ── Coach IA ──────────────────────────────────────────────────────────
  String get coachTeamTitle;
  String get coachConversations;
  String get coachRoleCoach;
  String get coachRoleNutritionist;
  String get coachRoleWellbeing;
  String coachChatTitle(String name, String role);
  String coachInputPlaceholder(String name);
  String get coachSend;
  String get coachStop;
  String get coachMoreOptions;
  String get coachChangeStyle;
  String get coachDeleteHistory;
  String get coachStyleTitle;
  String get coachStyleSubtitle;
  String get coachStyleMotivator;
  String get coachStyleMotivatorBody;
  String get coachStyleTechnical;
  String get coachStyleTechnicalBody;
  String get coachStyleFriendly;
  String get coachStyleFriendlyBody;
  String get coachStyleStrict;
  String get coachStyleStrictBody;
  String get coachStyleConfirm;
  String get coachSendFailed;
  String get coachResend;
  String get coachUnavailable;
  String get coachQuotaFree;
  String coachQuotaPremium(int limit);
  String get coachQuotaBack;
  String get coachProposalSoften;
  String get coachProposalMove;
  String get coachProposalRest;
  String get coachPlannedLoad;
  String get coachProposedLoad;
  String get coachProposedDuration;
  String get coachNewDay;
  String coachTss(int tss);
  String get coachConfirm;
  String get coachApplied;
  String get coachRejected;
  String get coachApplyFailed;
  String get coachSoftened;
  String get coachMoved;
  String get coachRested;
  String get coachDeleteTitle;
  String get coachDeleteBody;
  String get coachDeleteConfirm;
  String get coachDeleteFailed;
  String get coachHistoryDeleted;
  String get coachHealthDisclaimer;
  String get coachRecipesTitle;
  String get coachRecipesBody;
  String get coachPlanFree;
  String get coachPlanPremium;
  String get coachRecipesFree;
  String get coachRecipesPremium;
  String get coachPremiumStarted;
  String get coachLoadFailed;
  String coachTooLong(int max);
  String get coachDuration;
  String get coachZone;
  String coachZoneValue(int zone);
  String get coachLoad;
  String coachTime(DateTime at);
  String get coachTyping;

  // ── Feed social (Penpot · 09) ─────────────────────────────────────────
  String get feedFilterLabel;
  String get feedFilterAll;
  String get feedFilterClubs;
  String get feedFilterCycling;
  String get feedFilterRunning;
  String get feedRouteMap;
  String get feedHeartRate;
  String get feedDistance;
  String get feedTime;
  String get feedTrimps;
  String get feedTss;
  String get feedElevation;
  String get feedPace;
  String feedPaceValue(int secondsPerKm);
  String get feedFirstLike;
  String get feedErrorMessage;
  String get feedNoFollowingTitle;
  String get feedNoFollowingBody;
  String get feedQuietTitle;
  String get feedQuietBody;
  String get feedFilterEmptyTitle;
  String get feedFilterEmptyBody;
  String get feedMineEmptyTitle;
  String get feedMineEmptyBody;
  String get feedMoreError;
  String get feedEnd;
  String get feedRefreshFailed;
  String get feedPhotoLabel;
  String get feedPhotoError;
  String get feedAchievement;
  String feedLikes(int count, {required bool liked});
  String feedComments(int count);
  String get feedShare;
  String get discoverTitle;
  String get discoverSearch;
  String get discoverEmptyTitle;
  String get discoverEmptyBody;
  String get discoverNoneTitle;
  String get discoverNoneBody;
  String get discoverError;
  String get follow;
  String get followingLabel;
  String followPerson(String name);
  String followingPerson(String name);
  String unfollowTitle(String name);
  String get unfollowBody;
  String get unfollowConfirm;
  String get followFailed;
  String get visibilityTitle;
  String get visibilityEveryoneBody;
  String get visibilityFollowersBody;
  String get visibilityOnlyMeBody;
  String get visibilityUseDefault;
  String get visibilitySaved;
  String get moreOptions;
  String get postTitle;
  String get postError;
  String get postGoneTitle;
  String get postGoneBody;
  String get commentsTitle;
  String get commentsEmpty;
  String get commentsError;
  String get commentsMore;
  String get commentPlaceholder;
  String get commentSend;
  String get commentFailed;
  String get commentDelete;
  String get commentDeleteTitle;
  String get commentDeleteFailed;
  String get cantUndo;
  String get undo;
  String get postHide;
  String get postHidden;
  String get postReport;
  String get postVisibility;
  String get postDelete;
  String get postDeleteTitle;
  String get postDeleteConfirm;
  String get postDeleted;
  String get postDeleteFailed;
  String get likeFailed;
  String get actionFailed;
  String get reportTitle;
  String get reportBody;
  String get reportSpam;
  String get reportHarassment;
  String get reportInappropriate;
  String get reportFalse;
  String get reportOther;
  String get reportSend;
  String get reported;
  String blockPerson(String name);
  String blockTitle(String name);
  String get blockBody;
  String get blockConfirm;
  String get blocked;
  String get athleteTitle;
  String get athleteError;
  String get athleteGoneTitle;
  String get athleteGoneBody;
  String get athletePrivateTitle;
  String athletePrivateBody(String name);
  String get athleteNoPosts;
  String get athleteNoPostsBody;
  String get composeActivityTitle;
  String get composeTextTitle;
  String get composeNameLabel;
  String get composeNameHint;
  String get composeTextLabel;
  String get composeTextOptional;
  String get composeTextHint;
  String get composeAddPhoto;
  String get composePublish;
  String get composePublished;
  String get composeLoadError;
  String get composeFailed;
  String get composeAlreadyShared;
  String get composeEntry;
  String tooLong(int max);
  String socialWhen(DateTime at, DateTime now);

  // ── Clubes (Penpot · 10) ──────────────────────────────────────────────
  String get homeClubsTitle;
  String get homeClubsAll;
  String get homeChallengesTitle;
  String get homeNoClubs;
  String get homeSuggestedClubs;
  String get clubsMine;
  String get clubsSuggested;
  String get clubsSearch;
  String get clubsCreate;
  String get clubsError;
  String get clubsErrorBody;
  String get clubsSearchHint;
  String get clubsSearchEmpty;
  String get clubsSearchEmptyBody;
  String get clubsMoreError;
  String get clubPublic;
  String get clubPrivate;
  String get clubMember;
  String get clubAdmin;
  String get clubEvents;
  String get clubChallenges;
  String get clubChat;
  String get clubHighlights;
  String get clubSections;
  String get clubLeave;
  String get clubJoin;
  String get clubRequest;
  String get clubSoleAdminBody;
  String get clubAssignAdmin;
  String get clubErrorTitle;
  String get clubErrorBody;
  String get clubGoneTitle;
  String get clubGoneBody;
  String get clubSectionError;
  String get clubNoEvents;
  String get clubNoEventsBody;
  String get clubNoEventsAdmin;
  String get clubNoChallenges;
  String get clubNoChallengesBody;
  String get clubNoChallengesAdmin;
  String get clubNoHighlights;
  String get clubNoHighlightsBody;
  String get clubNoHighlightsAdmin;
  String get clubCreateEvent;
  String get clubCreateChallenge;
  String get clubNewHighlight;
  String get clubPinned;
  String get clubPhoto;
  String get clubRouteMap;
  String get clubAccept;
  String get clubReject;
  String get clubCancelRequest;
  String get clubChatMembersOnly;
  String get clubMembersTitle;
  String get clubInvite;
  String get clubEdit;
  String get clubDelete;
  String get clubLeaveBody;
  String get clubLeaveConfirm;
  String get clubRejectConfirm;
  String get clubDeleteBody;
  String get clubDeleteConfirm;
  String get clubMembersSearch;
  String get clubMembersError;
  String get clubMembersEmpty;
  String get clubMembersEmptyBody;
  String get clubYou;
  String get clubMakeAdmin;
  String get clubRemoveAdmin;
  String get clubRemoveMember;
  String get clubMakeAdminBody;
  String get clubRemoveAdminBody;
  String get clubRemoveBody;
  String get clubConfirm;
  String get clubRemoveConfirm;
  String get clubRequestCancelled;
  String get clubDeleted;
  String get clubInvited;
  String get clubOffline;
  String get clubForbidden;
  String get clubActionFailed;
  String get clubEditTitle;
  String get clubName;
  String get clubNameHint;
  String get clubDescription;
  String get clubDescriptionHint;
  String get clubCity;
  String get clubCityHint;
  String get clubSportLabel;
  String get clubAccess;
  String get clubAccessPublicBody;
  String get clubAccessPrivateBody;
  String get clubAddLogo;
  String get clubChangeLogo;
  String get clubCreateSubmit;
  String get clubCreated;
  String get clubSaved;
  String get clubFormFailed;
  String get clubNameTaken;
  String get clubGoing;
  String get clubNotGoing;
  String get clubAttendance;
  String get clubFinished;
  String get clubEventTitle;
  String get clubChallengeTitle;
  String get clubItemGone;
  String get clubItemError;
  String get clubChallengeDates;
  String get clubChallengeGoal;
  String get clubChallengeLeft;
  String get clubChallengeElapsed;
  String get clubChallengeMine;
  String get clubChallengeGroup;
  String get clubParticipate;
  String get clubTime;
  String get clubDistance;
  String get clubElevation;
  String get clubChatHint;
  String get clubChatEmpty;
  String get clubChatEmptyBody;
  String get clubChatError;
  String get clubChatLeft;
  String get clubMessageFailed;
  String get clubMessageSending;
  String get clubEventNameHint;
  String get clubDate;
  String get clubDateHint;
  String get clubPlace;
  String get clubPlaceHint;
  String get clubEventDescriptionHint;
  String get clubChallengeDescriptionHint;
  String get clubRange;
  String get clubRangeHint;
  String get clubMetricLabel;
  String get clubText;
  String get clubPhotoKind;
  String get clubRouteKind;
  String get clubHighlightKindLabel;
  String get clubTextHint;
  String get clubPinTop;
  String get clubPinOrder;
  String get clubPublish;
  String get clubPickPhoto;
  String get clubPickRoute;
  String get clubEventCreated;
  String get clubChallengeCreated;
  String get clubHighlightPublished;
  String get clubContentFailed;
  String get clubBenefitOpen;
  String get clubBenefitUnlocked;
  String get clubBenefitLocked;
  String get clubBenefitRedeemed;
  String get clubBenefitSoldOut;
  String get clubBenefitError;
  String get clubQr;
  String get clubQrBody;
  String get clubInvalidDate;
  String get clubPastDate;
  String get clubEndBeforeStart;
  String get clubInvalidGoal;
  String get clubPickPhotoError;
  String get clubPickRouteError;
  String clubSport({required bool running});
  String clubMembers(int count);
  String clubRequestSent(String club);
  String clubRequestRejected(String club);
  String clubRequests(int count);
  String clubRejectTitle(String name);
  String get clubRejectBody;
  String clubLeaveTitle(String club);
  String clubDeleteTitle(String club);
  String clubMakeAdminTitle(String name);
  String clubRemoveAdminTitle(String name);
  String clubRemoveTitle(String name);
  String clubMemberOptions(String name);
  String clubJoined(String club);
  String clubLeft(String club);
  String clubMadeAdmin(String name);
  String clubMadeMember(String name);
  String clubMemberRemoved(String name);
  String clubRequestAccepted(String name);
  String clubRequestDeclined(String name);
  String tooShort(int min);
  String clubEventRow(DateTime at, String place);
  String clubEventMoment(DateTime at);
  String clubDateRange(DateTime from, DateTime to);
  String clubAmount(int value, {required bool hours, required bool meters});
  String clubChallengeName(String amount, {required bool running});
  String clubGoal(String amount);
  String clubGoalDetail(String metric, String amount);
  String clubDaysLeft(int days, {required bool over});
  String clubParticipationRow(int events, int benefits);
  String clubParticipation(int events, String club);
  String clubBenefitBody(int events, DateTime until);
  String clubGoalHint({required bool hours, required bool meters});

  // ── Retos (Penpot · 11) ───────────────────────────────────────────────
  String get composeAchievementTitle;
  String get homeChallengesAll;
  String get communitySections;
  String get communityClubs;
  String get communityChallenges;
  String get challengeFilters;
  String get challengeSport;
  String get challengeSort;
  String get challengeMine;
  String get challengeAvailable;
  String get challengeFinishedFilter;
  String get challengeMetricFilter;
  String get challengeApply;
  String get challengeClearFilters;
  String get challengeSortForYou;
  String get challengeSortEnding;
  String get challengeSortPopular;
  String get challengeOutingsType;
  String get challengeEmptyFilters;
  String get challengeEmpty;
  String get challengeEmptyBody;
  String get challengeEmptyMine;
  String get challengeEmptyMineBody;
  String get challengeSeeAvailable;
  String get challengeListError;
  String get challengePickClub;
  String get challengeEnrollPick;
  String get challengeParticipants;
  String get challengeLeft;
  String get challengePaceTitle;
  String get challengeReachable;
  String get challengeDemanding;
  String get challengeMyProgress;
  String get challengeTabs;
  String get challengeRanking;
  String get challengeClubs;
  String get challengeInfo;
  String get challengeJoined;
  String get challengeLeave;
  String get challengeLeaveTitle;
  String get challengeLeaveBody;
  String get challengeLeaveConfirm;
  String get challengeFinishedBadge;
  String get challengeClosedBadge;
  String get challengeFullBadge;
  String get challengeFullNotice;
  String get challengeMembersOnly;
  String get challengeReadOnly;
  String get challengeBeFirst;
  String get challengeReached;
  String get challengeReachedBadge;
  String get challengeCelebrationImage;
  String get challengeShare;
  String get challengeSeeRanking;
  String get challengeRules;
  String get challengeWhatCounts;
  String get challengeWhichActivities;
  String get challengeTie;
  String get challengeTieValue;
  String get challengeSource;
  String get challengeDatesRule;
  String get challengeSync;
  String get challengeSyncUpToDate;
  String get challengeSyncFailed;
  String get challengeAnonymous;
  String get challengeRankingEmpty;
  String get challengeRankingError;
  String get challengeRankingLimited;
  String get challengeRankingAll;
  String get challengeMyPosition;
  String get challengeClubsEmpty;
  String get challengeClubsError;
  String get challengeEnroll;
  String get challengeEdit;
  String get challengeClose;
  String get challengeCloseTitle;
  String get challengeCloseBody;
  String get challengeCloseConfirm;
  String get challengeEditLocked;
  String get challengeStartLocked;
  String get challengeEndShortened;
  String get challengeSaved;
  String get challengeSaveFailed;
  String get challengeJoinedToast;
  String get challengeLeftToast;
  String get challengeClosedToast;
  String get challengeOffline;
  String get challengeFullToast;
  String get challengeOverToast;
  String get challengeForbidden;
  String get challengeActionFailed;
  String challengeFilterCount(String label, int count);
  String challengeSportOption(String sport, int count);
  String challengeEmptySport(String sport);
  String challengeOutings(int count);
  String challengeOutingsName(int count, int minKm);
  String challengeOutingsRule(int minKm);
  String challengeElevationName(String amount);
  String challengePeople(int count);
  String challengePeopleOf(int count, int capacity);
  String challengeEndsIn(int days);
  String challengeStartsIn(int days);
  String challengeZeroDays();
  String challengeNeedEvery(int days);
  String challengeNeedPerDay(String amount);
  String challengeValue(double value);
  String challengeProgressOf(double value, String goal);
  String challengeFinishedOn(DateTime day);
  String challengeClosedOn(DateTime day);
  String challengeUpcoming(DateTime day);
  String challengeActivities({required bool running, required bool indoor});
  String challengePoints({required bool hours, required bool meters});
  String challengeSynced(int count);
  String challengeMe(String name);
  String challengeCelebrationBody(String challenge, String total);
  String challengeShareTitle(String challenge);
  String challengeEnrolled(String club);

  // ── Eventos y salidas (Penpot · 12) ───────────────────────────────────
  String get eventsTitle;
  String get communityEvents;
  String get eventTitle;
  String get eventPastTitle;
  String get eventSeePast;
  String get eventTabs;
  String get eventMine;
  String eventMineCount(int count);
  String get eventDiscover;
  String get eventCreate;
  String get eventSearch;
  String get eventFilters;
  String get eventSport;
  String get eventLocation;
  String get eventDateFilter;
  String get eventSort;
  String get eventSortBy;
  String get eventSoonest;
  String get eventPopular;
  String get eventClearAll;
  String eventOptionCount(String label, int count);
  String eventDateRange(DateTime? from, DateTime? to);
  String eventCountSorted(int count, String sort);
  String eventMonthHeader(DateTime month, int count);
  String get eventFrom;
  String get eventTo;
  String get eventDays30;
  String get eventMonths3;
  String get eventMonths6;
  String get eventSearchCity;
  String get eventNearMe;
  String get eventSportCycling;
  String get eventSportRunning;
  String get eventSportSwimming;
  String get eventSportMtb;
  String get eventLevelBeginner;
  String get eventLevelIntermediate;
  String get eventLevelAdvanced;
  String eventDayTime(DateTime at);
  String eventRow(DateTime at, String place);
  String eventInDays(int days);
  String get eventPlacePending;
  String eventKm(double km);
  String eventRegistered(int count);
  String eventRegisteredOf(int count, int capacity);
  String get eventUnlimited;
  String eventMoney(int amount);
  String get eventFree;
  String get eventOfficial;
  String get eventRegisteredBadge;
  String get eventRequestedBadge;
  String eventWaitlistBadge(int position);
  String get eventFull;
  String get eventCancelled;
  String get eventFinished;
  String get eventLive;
  String get eventToday;
  String get eventOrganizerBadge;
  String get eventPrivate;
  String get eventProFree;
  String get eventJoinShort;
  String get eventSeePhotos;
  String get eventEmpty;
  String get eventEmptyBody;
  String get eventEmptyFilters;
  String get eventEmptyFiltersBody;
  String get eventEmptyMine;
  String get eventEmptyMineBody;
  String get eventEmptyPast;
  String get eventEmptyPastBody;
  String get eventDiscoverAction;
  String get eventListError;
  // Detalle (EVT-006, EVT-010).
  String get eventSections;
  String get eventInfo;
  String get eventParticipants;
  String eventOrganizedBy(String name);
  String eventZoneTime(DateTime localStart, int offsetMinutes);
  String eventCancelledBecause(String reason);
  String get eventCancelledNotice;
  String eventExternalNotice(String host);
  String eventProDiscount(int percent);
  String get eventDistanceLabel;
  String eventDistance(double km);
  String get eventDirections;
  String get eventRouteMap;
  String get eventCost;
  String eventPriceWithPro(String price, String withPro);
  String get eventDeadline;
  String eventDeadlineValue(DateTime at);
  String get eventRules;
  String eventAllies(String clubs);
  String eventSponsors(String names);
  String eventWaitlistCount(int count);
  String eventWaitlistPosition(int position);
  String get eventConfirmAttendance;
  String get eventGoing;
  String get eventNotGoing;
  String get eventAddCalendar;
  String get eventRemindMe;
  String get eventTicketNotice;
  String get eventSeeTickets;
  String get eventShareActivity;
  String get eventRecordActivity;
  String get eventParticipantsPrivate;
  String get eventNoParticipants;
  String get eventNoParticipantsBody;
  String get eventParticipantsError;
  String eventSpotsLeft(int count);
  String get eventLoadError;
  String get eventGone;
  String get eventGoneBody;
  String get eventEdit;
  String get eventManage;
  String get eventCancelAction;
  String get eventShare;
  String eventShareTitle(String name);
  String eventShareDoneTitle(String name);
  String get eventShareFeed;
  String get eventCopyLink;
  String get eventShareOutside;
  String get eventLinkCopied;
  // Acciones del detalle.
  String get eventJoin;
  String get eventJoinFree;
  String eventPay(String price);
  String get eventJoinExternal;
  String get eventRequestJoin;
  String get eventRequestSent;
  String get eventJoinWaitlist;
  String get eventJoinWaitlistButton;
  String get eventFullButton;
  String get eventWriteOrganizer;
  String get eventRegistrationClosed;
  String get eventCancelledButton;
  String get eventStarted;
  String get eventLeave;
  String get eventLeaveWaitlist;
  String get eventLeaveTitle;
  String get eventLeaveWaitlistTitle;
  String get eventConfirm;
  String get eventValidateEntries;
  String get eventCancelTitle;
  String get eventCancelBody;
  String get eventCancelReason;
  String get eventCancelReasonHint;
  String get eventCancelConfirm;
  String get eventKeep;
  String eventRemoveTitle(String name);
  String get eventRemoveBody;
  String get eventRemoveConfirm;
  // Avisos.
  String get eventJoined;
  String get eventWaitlisted;
  String get eventRequested;
  String get eventLeftToast;
  String get eventCancelledToast;
  String get eventAttendeeRegistered;
  String get eventAttendeeRemoved;
  String get eventActivityRecorded;
  String get eventCalendarAdded;
  String get eventReminderSet;
  String get eventOffline;
  String get eventFullToast;
  String get eventClosedToast;
  String get eventForbidden;
  String get eventMissingData;
  String get eventInvalidAttendee;
  String get eventActionFailed;
  String get eventPlanLimit;
  String get eventSaveFailed;
  // Sorteo (EVT-032).
  String eventRaffleActive(DateTime closesAt);
  String get eventRaffleIn;
  String get eventRaffleInBody;
  String get eventRaffleOut;
  String get eventRaffleWomenOnly;
  String get eventRaffleJoinToEnter;
  String eventRafflePrize(String prize);
  String eventRaffleChance(int participants, int percent);
  String get eventRaffleFinished;
  String get eventRaffleDone;
  String get eventRaffleWinners;
  String eventRaffleWinner(int position, String name, String prize);
  String eventRaffleSeed(String seed);
  // Confirmar inscripción (EVT-011).
  String get eventConfirmData;
  String get eventConfirmDataBody;
  String get eventDataDocument;
  String get eventDataBlood;
  String get eventDataPhone;
  String get eventDataEmergency;
  String get eventDataMissing;
  String get eventContinue;
  String get eventUpdateData;
  // Pago (EVT-008).
  String get eventPayTitle;
  String get eventPayChecking;
  String get eventPayCheckingBody;
  String get eventPayApproved;
  String get eventPayApprovedBody;
  String get eventPayProcessing;
  String get eventPayProcessingBody;
  String get eventPayIncomplete;
  String get eventPayIncompleteBody;
  String get eventPayReopen;
  String get eventPayDeclined;
  String get eventPayDeclinedBody;
  String get eventPayRetry;
  // Crear y editar (EVT-004, EVT-005).
  String get eventSteps;
  String eventStep(int step, int total);
  String get eventStepData;
  String get eventStepSponsors;
  String get eventStepInvite;
  String get eventName;
  String get eventNameHint;
  String get eventLevel;
  String get eventDateLabel;
  String get eventTimeLabel;
  String get eventPlace;
  String get eventPlaceHint;
  String get eventDistanceHint;
  String get eventCapacityField;
  String get eventDescriptionHint;
  String get eventAddRule;
  String eventRemoveRule(String rule);
  String get eventRepeat;
  String get eventRepeatWeeks;
  String eventWeeks(int weeks);
  String eventRepeatSummary(int count, DateTime last);
  String get eventAddPhotos;
  String get eventAlliesLabel;
  String get eventElsaRole;
  String get eventPrice;
  String get eventPriceHint;
  String get eventProDiscountLabel;
  String get eventProDiscountHint;
  String get eventExternalLink;
  String get eventQrEntry;
  String get eventParticipantsOnly;
  String get eventSponsorsTitle;
  String get eventSponsorsHint;
  String get eventSponsorName;
  String get eventSponsorNameHint;
  String get eventAddSponsor;
  String get eventRemoveSponsor;
  String eventSponsorFormats(int mb);
  String get eventImageFormat;
  String get eventImageSize;
  String get eventInviteTitle;
  String eventInviteBody(String name);
  String get eventSearchAthlete;
  String get eventNoAthletes;
  String eventInviteCount(int count);
  String get eventSkip;
  String get eventNext;
  String get eventCreated;
  String get eventSaved;
  String get eventInviteFailed;
  String get eventTooLong;
  String get eventInvalidDate;
  String get eventInvalidTime;
  String get eventPastDate;
  String get eventInvalidNumber;
  String get eventTooMany;
  String get eventInvalidUrl;
  String get eventInvalidEmail;
  // Gestión: pagos, inscribir asistente y recordatorios (EVT-014 a 016).
  String get eventPayments;
  String eventPaymentsSummary(
    int approved,
    String total,
    int pending,
    int review,
  );
  String get eventCheckWompi;
  String get eventPaymentsError;
  String get eventPaymentApproved;
  String get eventPaymentPending;
  String get eventPaymentExpired;
  String get eventPaymentReview;
  String eventRegisteredBy(String name);
  String eventProDiscountAmount(String amount);
  String get eventRegisterAttendee;
  String get eventRegisterAttendeeBody;
  String get eventAttendeeContact;
  String get eventAttendeeContactHint;
  String eventRegisterWithEmail(String email);
  String get eventAttendeeName;
  String get eventAttendeeMethod;
  String get eventPaidCash;
  String get eventCourtesy;
  String get eventRegisterAction;
  String get eventReminders;
  String eventReminderStats(int sent, int openedPercent, int failed);
  String get eventRemindersError;
  String eventDoorOpensAt(DateTime at);
  // Validar entradas (EVT-022, EVT-026).
  String get eventStaff;
  String get eventPickDoor;
  String get eventNoDoorEvents;
  String get eventNoDoorEventsBody;
  String get eventDoorHint;
  String get eventDoorOffline;
  String get eventDoorError;
  String eventCheckedIn(int done, int total);
  String get eventAimCamera;
  String get eventScan;
  String get eventScanUnavailable;
  String get eventNoQr;
  String get eventSearchDoor;
  String get eventManualCheckIn;
  String eventEnteredShort(DateTime at);
  String get eventCheckValid;
  String get eventCheckUsed;
  String get eventCheckInvalid;
  String get eventCheckNotFound;
  String get eventCheckNoQr;
  String get eventCheckInvalidBody;
  String get eventCheckNotFoundBody;
  String get eventCheckNoQrBody;
  String eventEntryAt(DateTime at);
  String eventEnteredAt(DateTime at);
  String eventValidatedBy(String name);
  String eventDoor(String door);
  String get eventReadNext;
  // Mis QRs (EVT-024, EVT-025).
  String get eventTickets;
  String eventTicketsCurrent(int count);
  String get eventTicketsHistory;
  String get eventTicketsOffline;
  String get eventTicketsError;
  String get eventNoTickets;
  String get eventNoHistory;
  String get eventNoTicketsBody;
  String get eventTicketFree;
  String get eventTicketOnline;
  String get eventTicketCash;
  String get eventTicketCourtesy;
  String get eventShowQr;
  String get eventTicketUsed;
  String get eventTicketVoid;
  String eventTicketUsedOn(DateTime at);
  String get eventTicketCancelled;
  String get eventTicketTitle;
  String eventTicketQrLabel(String code);
  String get eventPaymentPendingNotice;
  String get eventPaymentFailedNotice;
  String get eventShowAtDoor;

  // ── Pagos y suscripción ───────────────────────────────────────────────
  String get proName;
  String get proBadge;
  String get tierFreemium;
  String get tierPro;
  String get wantPro;
  String get seeAllPro;
  String proChipTrial(int days);
  String proChipEnding(int days);
  String get proChipPro;
  String proChipRenewing(int days);
  // PAG-001 · Ventana del plan.
  String proWindowTrialTitle(int days);
  String get proWindowTrialBody;
  String proWindowKeepTrial(int days);
  String proWindowEndingTitle(int days);
  String get proWindowEndingBody;
  String get proRenew;
  String proWindowRenewingTitle(int days);
  String get proWindowRenewingBody;
  String proTrialEndingTitle(int days);
  String get proChoosePlan;
  String proContinuePrice(String price);
  String proPricePerYear(String price);
  String get proPendingPaymentNotice;
  // PAG-002 · Comparación.
  String get proHeadline;
  String get proStatusFreemium;
  String proStatusTrial(int days);
  String get proStatusPro;
  String get proBenefitDate;
  String get proBenefitAdaptive;
  String get proBenefitCommunity;
  String get proBenefitAccessible;
  String get proBenefitAvailable;
  String get proCompareTitle;
  String get proNutritionFreeNote;
  String get proOffline;
  String get proRowTitleTrainingPlans;
  String get proRowTitleRacePlans;
  String get proRowTitleInstantFeedback;
  String get proRowTitleCoachMessages;
  String get proRowTitleMonthlyReport;
  String get proRowTitleNutritionCoach;
  String get proRowTitleClubs;
  String get proRowTitleRaces;
  String get proRowTitleEvents;
  String get proRowTitlePlanAdjustments;
  String get proRowTitleSendToDevice;
  String get proRowTitleFullRanking;
  String get proRowTitleProPricing;
  String get proRowFreeTrainingPlans;
  String get proRowFreeRacePlans;
  String get proRowFreeInstantFeedback;
  String get proRowFreeCoachMessages;
  String get proRowFreeMonthlyReport;
  String get proRowFreeNutritionCoach;
  String get proRowFreeClubs;
  String get proRowFreeRaces;
  String get proRowFreeEvents;
  String get proRowFreePlanAdjustments;
  String get proRowFreeSendToDevice;
  String get proRowFreeFullRanking;
  String get proRowFreeProPricing;
  String get proRowProTrainingPlans;
  String get proRowProRacePlans;
  String get proRowProInstantFeedback;
  String get proRowProCoachMessages;
  String get proRowProMonthlyReport;
  String get proRowProNutritionCoach;
  String get proRowProClubs;
  String get proRowProRaces;
  String get proRowProEvents;
  String get proRowProPlanAdjustments;
  String get proRowProSendToDevice;
  String get proRowProFullRanking;
  String get proRowProProPricing;
  String get proFreeForAllTitle;
  List<String> get proFreeForAll;
  String proFromPerMonth(String price);
  // PAG-003 · Muro.
  String get proWallTitleTrainingPlans;
  String get proWallTitleRacePlans;
  String get proWallTitleInstantFeedback;
  String get proWallTitleCoachMessages;
  String get proWallTitleMonthlyReport;
  String get proWallTitleNutritionCoach;
  String get proWallTitleClubs;
  String get proWallTitleRaces;
  String get proWallTitleEvents;
  String get proWallTitlePlanAdjustments;
  String get proWallTitleSendToDevice;
  String get proWallTitleFullRanking;
  String get proWallTitleProPricing;
  String get proWallMessageTrainingPlans;
  String get proWallMessageRacePlans;
  String get proWallMessageInstantFeedback;
  String get proWallMessageCoachMessages;
  String get proWallMessageMonthlyReport;
  String get proWallMessageNutritionCoach;
  String get proWallMessageClubs;
  String get proWallMessageRaces;
  String get proWallMessageEvents;
  String get proWallMessagePlanAdjustments;
  String get proWallMessageSendToDevice;
  String get proWallMessageFullRanking;
  String get proWallMessageProPricing;
  String get proTrial14Title;
  String get proTrial14Body;
  String get proTrial14Start;
  String get proTrial14Started;
  String get proUnlocked;
  // Compra (PAG-006 a PAG-012).
  String get proCheckoutTitle;
  String proStep(int step, int total);
  String get proChooseHowTitle;
  String get proOptionSubscribe;
  String get proOptionSubscribeBody;
  String get proOptionOneTime;
  String get proOptionOneTimeBody;
  String get proOptionExtend;
  String get proOptionExtendBody;
  String get proTrialDaysTitle;
  String proTrialDaysUsed(int used, int total);
  String proTrialDaysLeft(int days);
  String get proChoosePlanTitle;
  String get planMonthly;
  String get planQuarterly;
  String get planSemiannual;
  String get planAnnual;
  String planEvery(int days);
  String planPerMonth(String price);
  String get unitMonth;
  String get unitQuarter;
  String get unitSemester;
  String get unitYear;
  String get proHaveCode;
  String get proCodeLabel;
  String get proApplyCode;
  String get proCodeInvalid;
  String proCodeApplied(String code);
  String get proRemoveCode;
  String proPriceTodayWithCode(String price);
  String get proNoPaymentToday;
  String get proNoPaymentTodayBody;
  String get proActivate;
  String proContinueWithPrice(String price, String unit);
  String get proCancelAnytime;
  String get proOneTimeNote;
  String get proChange;
  String get proUsdNotice;
  String get proGoToPayment;
  String get proGatewayFailed;
  List<String> get proLegal;
  // PAG-008 · Medio de pago.
  String get proMethodTitle;
  String get proMethodCard;
  String get proMethodNequi;
  String get proNequiNumber;
  String get proNequiHint;
  String get proNequiInvalid;
  String get proAcceptPrefix;
  String get proRegulation;
  String get proDataPolicy;
  String get proProcessedBy;
  String get proSendToNequi;
  String get proCardNumber;
  String get proCardHolder;
  String get proCardExpiry;
  String get proCardExpiryHint;
  String get proCardCvc;
  String get proCardInvalid;
  String get proCardExpiryInvalid;
  String get proCardCvcInvalid;
  String get proRequired;
  String get proCardNotice;
  String get proRegisterCard;
  String get proContractsError;
  String get proNequiWaitTitle;
  String get proNequiWaitBody;
  List<String> get proNequiSteps;
  String get proNequiApproved;
  String get proUseOtherMethod;
  String get proNequiStillPending;
  // PAG-009 · Revisar y pagar.
  String get proReviewTitle;
  String get proSummaryPlan;
  String get proSummaryMethod;
  String proSummaryMembership(String plan);
  String get proSummaryToday;
  String proRenewsFor(String price, int days);
  String proAuthorize(String plan, String method);
  String proPay(String price);
  String get proSecurePayment;
  // PAG-012 · Extender la prueba.
  String get proExtendTitle;
  String get proExtendHeadlineGift;
  String get proExtendHeadlineExpired;
  String get proWhichPlan;
  String proExtendTerms(
    DateTime endsAt,
    DateTime chargeFrom,
    String price,
    String plan,
    String unit,
  );
  String get proWhichMethod;
  String get proNoMethod;
  String proExtendAccept(String price, String unit, String method);
  String get proExtendAction;
  String get proPriceChanged;
  // Resultados.
  String get proResultActiveTitle;
  String get proResultActiveBody;
  String proResultActiveOneTime(String plan);
  String get proResultQueuedTitle;
  String get proResultQueuedBody;
  String get proResultValidatingTitle;
  String proResultValidatingBody(String plan);
  String get proResultDeclinedTitle;
  String get proResultDeclinedBody;
  String get proResultFailedTitle;
  String get proResultFailedBody;
  String get proResultCancelledTitle;
  String get proResultCancelledBody;
  String get proResultMethodUpdated;
  String get proVerifying;
  String get proTryOtherMethod;
  String get proTryAgain;
  String get proBackHome;
  String get proSaveFailed;
  // PAG-013 · Mi plan.
  String get myPlanTitle;
  String get myPlanEntry;
  String get myPlanYourPlan;
  String myPlanName(String? plan);
  String get myPlanTrialName;
  String get myPlanNextCharge;
  String get myPlanMethod;
  String get myPlanAutoRenew;
  String get myPlanActive;
  String get myPlanInactive;
  String get myPlanUpdateMethod;
  String get myPlanChangePlan;
  String get myPlanCancelRenewal;
  String myPlanCancelNote(DateTime until, bool trial);
  String myPlanTrialExtended(DateTime until);
  String myPlanScheduled(String plan, DateTime from);
  String myPlanEnding(DateTime until);
  String myPlanTrialLeft(int days);
  String myPlanTrialEnds(DateTime until);
  String get myPlanFreemiumBody;
  String myPlanQueuedPaid(DateTime ends, String next);
  String myPlanQueuedGift(DateTime ends, DateTime until);
  String get myPlanChangeLater;
  String myPlanGrace(DateTime until);
  String get myPlanTrialNoMethod;
  String myPlanTrial14Note(DateTime until);
  String get myPlanEndsLabel;
  String get myPlanError;
  String get myPlanRedeem;
  String get myPlanRestore;
  String get myPlanCancelled;
  String get myPlanChanged;
  // PAG-014 · Cambiar de plan.
  String myPlanChangeBody(DateTime at);
  String get myPlanYourCurrent;
  String myPlanNextChargeLine(DateTime at, String price);
  String myPlanChangeTo(String plan);
  String get myPlanSamePlan;
  // PAG-015 · Cancelar.
  String get myPlanCancelTitle;
  String myPlanCancelMessage(DateTime until);
  String get myPlanKeepPro;
  String get myPlanYesCancel;
  // PAG-005 · Canjear.
  String get giftTitle;
  String get giftCode;
  String get giftRedeem;
  String get giftInvalid;
  String get giftUsed;
  String giftDone(DateTime until);
  // PAG-017 · Restaurar.
  String get restoreTitle;
  String get restoreHeadline;
  String get restoreBody;
  String get restoreAction;
  String get restoreDone;
  String get restoreNothing;
  String get restoreError;
  // ── Club ELSA (Penpot · 18) ──
  String get proRowTitleClubBenefits;
  String get proRowFreeClubBenefits;
  String get proRowProClubBenefits;
  String get proWallTitleClubBenefits;
  String get proWallMessageClubBenefits;
  String get navClub;
  String get clubElsaTitle;
  String get clubElsaSpendable;
  String clubElsaPointsWord(int n);
  String clubElsaNumber(int n);
  String clubElsaPoints(int n);
  String clubElsaSigned(int n);
  String clubElsaEquivalent(int money);
  String clubElsaBrandSummary(int points);
  String clubElsaLevel(int n);
  String clubElsaLevelPoints(int n);
  String clubElsaMissingFor(int missing, int next);
  String get clubElsaMaxLevel;
  String get clubElsaMaxBadge;
  String get clubElsaProBadge;
  String get clubElsaBenefitsOfYourLevel;
  String clubElsaBenefitsOfLevel(int n);
  String clubElsaReachLevel(int n);
  String get clubElsaOnlyPro;
  String get clubElsaFreemiumCap;
  String get clubElsaKnowPro;
  String clubElsaBenefitCoachChats(int n);
  String get clubElsaBenefitFreeRide;
  String clubElsaBenefitDiscount(int pct);
  String get clubElsaBenefitRedeem;
  String clubElsaBenefitRaceBonus(int amount);
  String get clubElsaBenefitWeeklyReport;
  String get clubElsaNoBenefits;
  String get clubElsaSeeHistory;
  String get clubElsaRanking;
  String get clubElsaStore;
  String get clubElsaLevelBenefits;
  String get clubElsaMissedPoints;
  String get clubElsaMyOrders;
  String get clubElsaInvite;
  String get clubElsaRaceBonus;
  String get clubElsaEmptyTitle;
  String get clubElsaEmptyMessage;
  String get clubElsaSeeChallenges;
  String get clubElsaErrorTitle;
  String get clubElsaErrorMessage;
  String get clubElsaStoreSoon;
  String get clubElsaStoreSoonMessage;
  String clubElsaExpiringNotice(int points, int days);
  String get clubElsaGoToStore;
  String clubElsaEarned(int n);
  String clubElsaLevelUp(int level);
  String clubElsaSummaryLine(int level, int points);
  String get clubElsaSeeClub;
  String get clubElsaHistoryTitle;
  String get clubElsaTabHistory;
  String get clubElsaTabExpiring;
  String get clubElsaFilterAll;
  String get clubElsaFilterEarned;
  String get clubElsaFilterRedeemed;
  String get clubElsaKindReturned;
  String get clubElsaKindAdjusted;
  String get clubElsaKindExpired;
  String clubElsaMovementDetail(DateTime at, String kind);
  String clubElsaSpendableFooter(int n);
  String get clubElsaLoadMore;
  String get clubElsaLoadMoreFailed;
  String get clubElsaFefo;
  String clubElsaDaysLeft(int days);
  String clubElsaExpiresOn(DateTime at);
  String get clubElsaNoMovementsTitle;
  String get clubElsaNoMovementsMessage;
  String get clubElsaNoLotsTitle;
  String get clubElsaNoLotsMessage;
  String get clubElsaOfflineTitle;
  String get clubElsaOfflineMessage;
  String get clubElsaBrandBalances;
  String get clubElsaBrandNote;
  String get clubElsaNoBrandsTitle;
  String get clubElsaNoBrandsMessage;
  String get clubElsaRankingTitle;
  String get clubElsaYourPosition;
  String clubElsaPosition(int n);
  String clubElsaRankingValue(int points, int level);
  String get clubElsaRankingLimited;
  String get clubElsaRankingEmptyTitle;
  String get clubElsaRankingEmptyMessage;
  String get clubElsaRankingNoMe;
  String get clubElsaRankingError;
  String clubElsaMonth(DateTime month);
  String clubElsaMissedTotal(int n);
  String clubElsaMissedEarned(int n);
  String clubElsaMissedReached(DateTime? at);
  String clubElsaMissedKm(int done, int target);
  String clubElsaMissedActivities(int done, int target);
  String clubElsaMissedPercent(int done, int target);
  String clubElsaMissedPending(DateTime month, DateTime ready);
  String get clubElsaSeeMyHistory;
  String clubElsaSeeMonth(DateTime month);
  String get clubElsaMissedNone;
  String get clubElsaStatusActive;
  String get clubElsaStatusClaim;
  String get clubElsaStatusSoon;
  String get clubElsaStatusSee;
  String get clubElsaStatusClaimed;
  String get clubElsaYourLevel;
  String clubElsaFromPoints(int n);
  String get clubElsaFreeRideTitle;
  String get clubElsaFreeRideMessage;
  String clubElsaAvailableUntil(DateTime at);
  String clubElsaNextFreeRide(DateTime at);
  String get clubElsaCopyCode;
  String get clubElsaCodeCopied;
  String clubElsaBonusIntro(int amount);
  String clubElsaBonusCost(int cost);
  String clubElsaBonusRedeem(int cost);
  String get clubElsaBonusConfirmTitle;
  String clubElsaBonusConfirmMessage(String race, int cost);
  String get clubElsaConfirmRedeem;
  String get clubElsaBonusCode;
  String clubElsaBonusFor(String race);
  String clubElsaValidUntil(DateTime at);
  String clubElsaNextBonus(DateTime at);
  String get clubElsaBonusSoldOut;
  String clubElsaBonusSoldOutMessage(DateTime at);
  String get clubElsaBonusLocked;
  String get clubElsaRaceDateLabel;
  String get clubElsaTabInvite;
  String get clubElsaTabMyReferrals;
  String get clubElsaReferralCardTitle;
  String get clubElsaReferralMessage;
  String get clubElsaPlanMonthly;
  String get clubElsaPlanQuarterly;
  String get clubElsaPlanSemiannual;
  String get clubElsaPlanAnnual;
  String get clubElsaShareLink;
  String get clubElsaCopy;
  String get clubElsaLinkCopied;
  String clubElsaShareText(String link);
  String clubElsaReferralsSummary(int paid, int points);
  String clubElsaRegisteredOn(DateTime at);
  String get clubElsaReferralPending;
  String get clubElsaNoReferralsTitle;
  String get clubElsaNoReferralsMessage;
  String get storeTitle;
  String storePlanLine(bool pro, int level, int discount);
  String get storeAll;
  String get storeRides;
  String get storeRuns;
  String get storeExperiences;
  String get storeJersey;
  String get storeAllies;
  String storePayUpTo(int pct);
  String storeSeeCart(int count);
  String get storeSoldOut;
  String get storeDisabledTitle;
  String get storeDisabledMessage;
  String get storeEmpty;
  String get storeError;
  String storePointsUpTo(int points);
  String storeDiscount(int pct);
  String get storeListPrice;
  String storeLevelDiscount(int pct);
  String get storeYourPrice;
  String storeCanPayWithPoints(int money, int pct, int points);
  String get storeSize;
  String get storeSizeRequired;
  String get storeShipping;
  String get storeNoShipping;
  String get storeAddToCart;
  String get storeAdded;
  String get storeSeeCartShort;
  String storeBrandPoints(String brand);
  String get storeProPrice;
  String get storeDescription;
  String get cartTitle;
  String get cartEmptyTitle;
  String get cartEmptyMessage;
  String get cartUsePoints;
  String cartCap(int points);
  String get cartSubtotal;
  String get cartPointsUsed;
  String get cartBrandPointsUsed;
  String get cartTotal;
  String cartPay(int money);
  String get cartRedeem;
  String get cartRemove;
  String get cartClear;
  String get cartClearTitle;
  String get cartClearMessage;
  String get cartClearYes;
  String cartLineDetail(String? size, int quantity);
  String get cartBlockLevel;
  String get cartBlockMinimum;
  String get cartBlockStore;
  String get cartConfirmTitle;
  String cartConfirmMessage(int points, int money);
  String cartConfirmPointsOnly(int points);
  String get cartConfirmYes;
  String get cartPriceChanged;
  String get cartPaidTitle;
  String cartPaidMessage(String number);
  String get cartSeeOrder;
  String get cartPendingTitle;
  String cartReserved(int points);
  String get cartPayOnWeb;
  String get cartReservedNote;
  String get cartRejected;
  String get ordersTitle;
  String get ordersEmptyTitle;
  String get ordersEmptyMessage;
  String orderNumber(String number);
  String get orderAwaitingPayment;
  String get orderPaymentPending;
  String get orderPaymentRejected;
  String get orderPaid;
  String get orderShipped;
  String get orderDelivered;
  String get orderReturnRequested;
  String get orderReturned;
  String get orderCancelled;
  String orderSummary(DateTime at, int money);
  String get orderTitle;
  String get orderProducts;
  String get orderShipping;
  String orderTracking(String carrier, String tracking);
  String orderEstimated(DateTime at);
  String get orderStepPaid;
  String get orderStepShipped;
  String get orderStepDelivered;
  String orderReturnUntil(DateTime at);
  String get orderRequestReturn;
  String get orderCancel;
  String get orderCancelTitle;
  String orderCancelMessage(int points);
  String get orderCancelYes;
  String get orderKeep;
  String get orderCancelledDone;
  String get orderPaidDone;
  String get orderReturnSent;
  String get orderNotFound;
  String get returnSizeDoesNotFit;
  String get returnDefective;
  String get returnOther;
  String get returnIntro;
  String get returnDetail;
  String get returnDetailPlaceholder;
  String get returnSend;
  String get returnReasonRequired;
  String get returnDetailRequired;
  String get returnDetailTooLong;
  String get returnConfirmTitle;
  String returnConfirmMessage(int points);
  String get returnConfirmYes;
  String get clubElsaNotEligible;
  String get clubElsaInsufficient;
  String get clubElsaStoreDisabled;
  String get clubElsaOutOfStock;
  String get clubElsaQuotaExhausted;
  String get clubElsaAlreadyClaimed;
  String get clubElsaReturnClosed;
  String get clubElsaGatewayFailed;
  String get clubElsaSaveFailed;
  String get clubElsaLoadFailed;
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
  String get errorLinkRequired => // propuesto
      'Ya tienes una cuenta con este correo. Entra como lo hiciste la '
      'primera vez y vincula este método desde tu perfil.';
  @override
  String get errorPasswordResetRequired => // propuesto
      'Por seguridad debes crear una contraseña nueva. Toca «¿Olvidaste tu '
      'contraseña?» para recibir un código.';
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
  String get homeFeedSocial => 'Feed social';
  @override
  String get homeFeedMine => 'Mi feed';
  @override
  String get homeFeedError => 'No se pudieron cargar las actividades';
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
      'Tu plan Freemium no incluye hidratación ni nutrición';
  @override
  String get goPremiumTitle => 'Pásate a Pro';
  @override
  String get goPremiumBody =>
      'Hidratación, geles por hora y nutrición para tu carrera.';
  @override
  String get becomePremium => 'Hazte Pro';

  // ── Objetivos y plan · Pro ────────────────────────────────────────────
  @override
  String get premiumMessage =>
      'Con Pro cambias de fecha cualquier entreno y el plan se reajusta '
      'solo.';
  @override
  String get maybeLater => 'Quizás luego';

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
  String get sessionSkippedNotice => 'Sesión omitida'; // propuesto
  @override
  String get skipSession => 'Omitir sesión'; // propuesto
  @override
  String get sessionMoved => 'Sesión movida'; // propuesto
  @override
  String get sessionSent => 'Enviado';
  @override
  String get sessionSendFailed => 'Error de envío';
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

  // ── Entreno · cabecera y secciones ────────────────────────────────────
  @override
  String get trainingOverline => 'Análisis';
  @override
  String get trainingTitle => 'ENTRENO';
  @override
  String get trainingSections => 'Secciones de Entreno'; // propuesto
  @override
  String get trainingTabToday => 'Hoy';
  @override
  String get trainingTabWeek => 'Semana';
  @override
  String get trainingTabHistory => 'Histórico';
  @override
  String get trainingTabNutrition => 'Nutrición';
  @override
  String get trainingTabWellness => 'Bienestar';
  @override
  String get trainingErrorTitle => 'Algo salió mal'; // propuesto
  @override
  String get trainingLoadFailed => // propuesto
      'No pudimos cargar tu entreno. Inténtalo de nuevo.';

  // ── Entreno · Hoy ─────────────────────────────────────────────────────
  @override
  String get trainingCarousel => 'Tu estado de hoy'; // propuesto
  @override
  String get performanceOverline => 'Rendimiento';
  @override
  String get performanceTitle => 'Estado del día · según tu Forma';
  @override
  String get readinessLabel => 'Estado'; // propuesto (lectores de pantalla)
  @override
  String get readinessRecovering => 'Recuperando';
  @override
  String get readinessOptimal => 'Óptimo';
  @override
  String get readinessProductive => 'Productivo'; // propuesto
  @override
  String get readinessStrained => 'Entrenando fuerte';
  @override
  String acwrRampUp(double acwr, int rampUp) =>
      'ACWR ${acwr.toStringAsFixed(2)} · ${_signed(rampUp)} TSS/sem';
  @override
  String get fitnessLabel => 'Fitness';
  @override
  String get formLabel => 'Forma';
  @override
  String get fatigueLabel => 'Fatiga';
  @override
  String metricTrend(int value, int previous) =>
      '$value ${value > previous
          ? '↑'
          : value < previous
          ? '↓'
          : '→'}';
  @override
  String get trendArrowsHint => 'Flechas: cambio contra el día anterior';
  @override
  String get recoveryOverline => 'Recuperación';
  @override
  String get recoveryHrv => 'HRV';
  @override
  String get recoveryRestingHr => 'FC en reposo';
  @override
  String get recoverySleep => 'Sueño';
  @override
  String get recoveryManual => 'Ingresado por ti'; // propuesto
  @override
  String recoverySource(String metric, String source) => '$metric · $source';
  @override
  String get unitMs => 'ms';
  @override
  String get unitPpm => 'ppm';
  @override
  String sleepDuration(double hours) {
    final m = (hours * 60).round();
    return m % 60 == 0 ? '${m ~/ 60} h' : '${m ~/ 60} h ${m % 60} min';
  }

  @override
  String rangeAbove(String range) => 'Sobre $range';
  @override
  String rangeBelow(String range) => 'Bajo $range'; // propuesto
  @override
  String get recoveryCoachTitle => 'Recomendación del coach de bienestar';
  @override
  String get recoveryCoachBody => // propuesto
      'Conecta tu reloj o anota cómo dormiste y tu pulso en reposo: así '
      'sabremos si hoy te conviene apretar o recuperar.';
  @override
  String get connectDevice => 'Conectar dispositivo';
  @override
  String get recoveryFormTitle => 'Completa tus métricas';
  @override
  String get recoverySleepLabel => 'SUEÑO (HORAS)';
  @override
  String get recoveryRestingHrLabel => 'FC EN REPOSO (PPM)';
  @override
  String get recoveryHrvLabel => 'HRV (MS)';
  @override
  String get recoveryUnknown => 'No las conozco';
  @override
  String get recoverySaved => 'Métricas guardadas'; // propuesto
  @override
  String get recoverySaveFailed => // propuesto
      'No pudimos guardar tus métricas. Inténtalo de nuevo.';
  @override
  String get validationSleepRange => // propuesto
      'Escribe horas entre 0 y 24, por ejemplo 7,5.';
  @override
  String get validationRestingHrRange => // propuesto
      'Escribe un pulso entre 25 y 120 ppm.';
  @override
  String get validationHrvRange => 'Escribe un HRV entre 5 y 250 ms.'; // propuesto
  @override
  String get todayPlanTitle => 'Plan de hoy';
  @override
  String todaySessionDetail(int minutes, int? zone) =>
      zone == null ? '$minutes min' : '$minutes min · FC zona $zone';
  @override
  String get seeDetails => 'Ver detalles';
  @override
  String get restDayBody => 'No hay sesiones programadas para hoy.';
  @override
  String get noPlanTitle => 'Aún no tienes un plan de entrenamiento activo';
  @override
  String get noPlanBody =>
      'Pasa a Pro para recibir tu plan y ver tu estado de entrenamiento.';
  @override
  String get wantTrainingPlan => 'Quiero mi plan de entrenamiento';
  @override
  String get loadCalendarTitle => 'Calendario de carga';
  @override
  String weekRange(DateTime from, DateTime to) =>
      '${from.day} ${_monthsShort[from.month - 1]} a '
      '${to.day} ${_monthsShort[to.month - 1]}';
  @override
  String openWeek(String range) => '$range · abierta';
  @override
  String durationShort(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    if (h == 0) return '${m}m';
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  @override
  String loadDone(int minutes, int tss) =>
      '${durationShort(minutes)} · $tss TSS';
  @override
  String loadPlanned(int minutes) => '${durationShort(minutes)} planificadas';
  @override
  String loadProgress(int doneMinutes, int plannedMinutes) =>
      '${durationShort(doneMinutes)} / ${durationShort(plannedMinutes)}';
  @override
  String dayShort(DateTime date) {
    final w = _weekdaysShort[date.weekday - 1];
    return '${w[0].toUpperCase()}${w.substring(1)} ${date.day}';
  }

  @override
  String get allWeek => 'Lun a Dom';
  @override
  String get noSessions => 'Sin sesiones';
  @override
  String sessionLine(String name, int minutes) =>
      '$name · ${durationShort(minutes)}';

  // ── Entreno · Semana ──────────────────────────────────────────────────
  @override
  String get volumeTitle => 'Volumen';
  @override
  String get metricDuration => 'Duración';
  @override
  String get metricLoad => 'Carga';
  @override
  String get previousWeek => 'Semana anterior'; // propuesto (lectores)
  @override
  String get nextWeek => 'Semana siguiente'; // propuesto (lectores)
  @override
  String get volumeDone => 'Realizado';
  @override
  String get volumePlanned => 'Planificado';
  @override
  String get volumeCompliance => 'Cumplimiento';
  @override
  String percent(double fraction) => '${(fraction * 100).round()} %';
  @override
  String compliance(double fraction) => '${percent(fraction)} de cumplimiento';
  @override
  String loadTss(int tss) => '$tss TSS';
  @override
  String get legendMissed => 'No realizado';
  @override
  String volumeSummary(String done, String planned, double fraction) =>
      'Realizado $done de $planned planificado, ${percent(fraction)}.';
  @override
  String get generatePlan => 'Generar mi plan';
  @override
  String get noDataTitle => 'Sin datos';
  @override
  String get noWeekData => 'Aún no hay datos de esta semana.';
  @override
  String get balanceTitle => 'Balance de cargas';
  @override
  String get balanceSubtitle => 'Fitness vs. fatiga';
  @override
  String get howItWorks => '¿Cómo funciona?';
  @override
  String get balanceHelp =>
      'Tu FORMA (CTL) es la condición que acumulas en las últimas 6 semanas. '
      'La FATIGA (ATL) es el cansancio de los últimos 7 días. La FRESCURA '
      '(TSB) es forma menos fatiga: en positivo estás descansado y listo; en '
      'negativo vas cargado, prioriza recuperar.';
  @override
  String get understood => 'Entendido';
  @override
  String get acwrLow => 'Bajo carga';
  @override
  String get acwrOptimal => 'En rango'; // propuesto
  @override
  String get acwrHigh => 'Carga alta'; // propuesto
  @override
  String get acwrVeryHigh => 'Riesgo de sobrecarga'; // propuesto
  @override
  String acwrWithBand(double acwr, String band) =>
      'ACWR ${acwr.toStringAsFixed(2)} · $band';
  @override
  String rampUpLine(int rampUp) => 'Ramp-up: ${_signed(rampUp)} TSS/sem';
  @override
  String get zonesTitle => 'Zonas de esfuerzo';
  @override
  String get zonesHeartRate => 'Frecuencia cardíaca';
  @override
  String get zonesPower => 'Potencia';
  @override
  String zonesSubtitle(int maxHr) =>
      'Tiempo por zona en la semana · FC máx $maxHr ppm = 100 %';
  @override
  String zoneName(int zone) =>
      'Z$zone ${switch (zone) {
        1 => 'recuperación activa',
        2 => 'resistencia aeróbica',
        3 => 'tempo',
        4 => 'umbral',
        5 => 'VO2 máx',
        _ => 'capacidad anaeróbica',
      }}';
  @override
  String zoneRange(int from, int to) => '$from a $to';
  @override
  String get zonesPowerSoon =>
      'Las zonas de potencia se mostrarán igual que las de frecuencia '
      'cardíaca cuando estén listas.';
  @override
  String get zonesNoticeTitle => 'Zonas Coggan 7';
  @override
  String get zonesNoticeBody => 'Sin datos suficientes para este periodo';
  @override
  String get zonesNoticeHint => 'Ver aviso de las zonas'; // propuesto (lectores)
  @override
  String get trendTitle => 'Gestión del rendimiento';
  @override
  String trendRange(int days) => '${days}d';
  @override
  String get acwrLabel => 'ACWR';
  @override
  String chartSummary(String title, int points) => // propuesto (lectores)
      '$title: gráfica de $points días.';
  @override
  String chartDay(DateTime date) =>
      '${date.day} ${_monthsShort[date.month - 1]}';

  // ── Actividades e integraciones ───────────────────────────────────────
  @override
  String get devicesTitle => 'Dispositivos';
  @override
  String get devicesErrorTitle => 'Algo salió mal'; // propuesto
  @override
  String get devicesLoadError => // propuesto
      'No pudimos cargar tus dispositivos. Revisa tu conexión.';
  @override
  String get integrationDisconnected => 'Desconectado';
  @override
  String get integrationConnecting => 'Conectando'; // propuesto
  @override
  String get integrationSyncing => 'Sincronizando';
  @override
  String get integrationConnected => 'Conectado';
  @override
  String get integrationError => 'Error';
  @override
  String get integrationPermissionDenied => 'Permiso denegado';
  @override
  String get integrationReconnectRequired => 'Reconexión necesaria';
  @override
  String get integrationConnect => 'Conectar';
  @override
  String get integrationSyncNow => 'Sincronizar ahora';
  @override
  String get integrationDisconnect => 'Desconectar';
  @override
  String get integrationReconnect => 'Reconectar';
  @override
  String integrationLastSync(DateTime at, DateTime now) {
    final day = DateTime(at.year, at.month, at.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    final when = switch (diff) {
      0 => 'hoy',
      1 => 'ayer', // propuesto
      _ => dayMonth(at), // propuesto
    };
    final h12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final period = at.hour < 12 ? 'a. m.' : 'p. m.';
    return 'Última sincronización: $when, '
        '$h12:${at.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  String integrationDisconnectTitle(String name) => '¿Desconectar $name?'; // propuesto
  @override
  String integrationDisconnectMessage(String name) => // propuesto
      'Dejaremos de traer tus actividades de $name. '
      'Lo que ya sincronizaste se queda.';
  @override
  String integrationUnlinked(String name) => '$name desconectado'; // propuesto
  @override
  String integrationSynced(String name, int completedSessions) => // propuesto
  switch (completedSessions) {
    0 => '$name sincronizado',
    1 => '$name sincronizado · completamos 1 sesión de tu plan',
    _ =>
      '$name sincronizado · completamos $completedSessions sesiones '
          'de tu plan',
  };
  @override
  String integrationSyncError(String name) => // propuesto
      'No pudimos sincronizar $name. Inténtalo de nuevo.';
  @override
  String oauthSuccessTitle(String name) => '${name.toUpperCase()} CONECTADO!';
  @override
  String oauthSuccessMessage(String name) =>
      'Tu cuenta de $name fue vinculada exitosamente. '
      'Sincronizando actividades...';
  @override
  String get oauthErrorTitle => 'ERROR DE CONEXION';
  @override
  String oauthLinkedElsewhere(String name) =>
      'Esta cuenta de $name ya está conectada a otro perfil de ELSA. '
      'Desconéctala allí o escríbenos a soporte para pasarla a esta cuenta.';
  @override
  String get oauthBackToProfile => 'VOLVER AL PERFIL';
  @override
  String get healthTitle => 'Apple Health (iOS)';
  @override
  String get healthHistory => 'Traeremos tus entrenos de los últimos 30 días.';
  @override
  String get healthReads =>
      'Qué leemos: entrenamientos, frecuencia cardíaca, distancia, calorías '
      'activas, rutas de caminata y carrera, y conteo de pasos.';
  @override
  String get profileDevices => 'Dispositivos'; // propuesto (fila en Perfil)

  // ── Compartir mi ubicación ────────────────────────────────────────────
  @override
  String get shareLocation => 'Compartir mi ubicación';
  @override
  String contactLine(String name, String phone) => '$name · $phone';
  @override
  String get trackingOtherNumber => 'Otro número';
  @override
  String get trackingOtherPlaceholder => 'Ej.: 310 555 0142';
  @override
  String get trackingSyncCardTitle => 'Sincroniza tus salidas automáticamente.';
  @override
  String get trackingSyncCardAction => 'Conectar';
  @override
  String get trackingDisclaimer =>
      'Es un seguimiento, no un sistema de auxilio.';
  @override
  String get trackingAccept => 'Aceptar';
  @override
  String trackingConsent(List<String> names, List<String> phones) {
    final parts = [...names, for (final p in phones) 'al $p'];
    final who = parts.length == 1
        ? parts.single
        : '${parts.sublist(0, parts.length - 1).join(', ')} y ${parts.last}';
    return 'Se envía a $who hasta que termines o 10 horas.';
  }

  @override
  String get trackingPhoneInvalid => // propuesto
      'Escribe un celular de 10 dígitos que empiece por 3.';
  @override
  String get trackingNoRecipient => // propuesto
      'Elige tu contacto o escribe otro número.';
  @override
  String get trackingPermissionTitle =>
      'Falta el permiso de ubicación en segundo plano.';
  @override
  String get trackingPermissionMessage => 'Actívalo en Ajustes.';
  @override
  String get trackingGoToSettings => 'Ir a Ajustes';
  @override
  String get trackingActiveTitle => 'Ya tienes un seguimiento activo';
  @override
  String get trackingActiveMessage =>
      'Solo puedes tener un seguimiento activo. Para empezar otro, cierra el '
      'primero.';
  @override
  String get trackingCloseFirst => 'Cerrar el primero';
  @override
  String get trackingSharing => 'Compartiendo hasta que termines';
  @override
  String get trackingProfileData => 'Datos del perfil';
  @override
  String get trackingHeight => 'Altura';
  @override
  String trackingHeightValue(double meters) =>
      '${meters.toStringAsFixed(2).replaceAll('.', ',')} m';
  @override
  String get trackingStop => 'Cortar';
  @override
  String get trackingSendFailed => 'El número no tiene WhatsApp o está mal.';
  @override
  String get trackingStopped => // propuesto
      'Dejaste de compartir tu ubicación.';
  @override
  String get trackingStartError => // propuesto
      'No pudimos empezar el seguimiento. Inténtalo de nuevo.';
  @override
  String get trackingStopError => // propuesto
      'No pudimos cortar el seguimiento. Inténtalo de nuevo.';
  @override
  String get trackingLoadError => // propuesto
      'No pudimos cargar tus contactos. Revisa tu conexión.';

  // ── Perfil · Mi Perfil (Penpot · 07) ──────────────────────────────────
  @override
  String profileLocation(String city, String country) =>
      [city, country].where((x) => x.trim().isNotEmpty).join(', ');
  @override
  String profileStreak(int days) =>
      'Racha actual · $days ${days == 1 ? 'día' : 'días'}';
  @override
  String profileStravaSynced(Duration ago) {
    final when = ago.inMinutes < 1
        ? 'ahora'
        : ago.inMinutes < 60
        ? 'hace ${ago.inMinutes} min'
        : ago.inHours < 24
        ? 'hace ${ago.inHours} h'
        : 'hace ${ago.inDays} ${ago.inDays == 1 ? 'día' : 'días'}';
    return 'Strava · Sincronizado $when';
  }

  @override
  String get profileStravaConnected => 'Strava · Conectado'; // propuesto
  @override
  String get profileConnectStrava => 'Conectar Strava';
  @override
  String get profileMyQrs => 'Mis QRs';
  @override
  String get profileEdit => 'Editar perfil';
  @override
  String get profileEditPhoto => 'Cambiar foto'; // propuesto (lectores)
  @override
  String get profileFollowing => 'Siguiendo';
  @override
  String get profileFollowers => 'Seguidores';
  @override
  String get profileClubs => 'Clubes';
  @override
  String get profileStatsTitle => 'Estadísticas históricas';
  @override
  List<String> get profileStatsPeriods => const [
    '7 días',
    '30 días',
    'Año',
    'Total',
  ];
  @override
  String get profileStatsAll => 'Todos';
  @override
  String get profileStatDistance => 'Distancia';
  @override
  String get profileStatTime => 'Tiempo';
  @override
  String get profileStatElevation => 'Elevación';
  @override
  String get profileStatActivities => 'Actividades';
  @override
  String get profileStatEvents => 'Eventos';
  @override
  String get profileStatChallenges => 'Retos';
  @override
  String profileDistance(double km, {required bool miles}) {
    final v = ((miles ? km / 1.609344 : km) * 10).round() / 10;
    return '${_decimal(v)} ${miles ? 'mi' : 'km'}';
  }

  @override
  String profileDuration(int minutes) {
    final h = minutes ~/ 60, m = minutes % 60;
    if (h == 0) return '$m min';
    return m == 0 ? '$h h' : '$h h $m min';
  }

  @override
  String profileElevation(int meters) => '${_thousands(meters)} m';
  @override
  String profileCount(int value) => _thousands(value);
  @override
  String get profileRecentTitle => 'Actividad reciente';
  @override
  String get profileSeeAll => 'Ver todo';
  @override
  String get profileGoalsTitle => 'Mis objetivos';
  @override
  String get profileSeeAllGoals => 'Ver todos';
  @override
  String get profileAddGoal => 'Agregar objetivo'; // propuesto (lectores)
  @override
  String get profileCommunityTitle => 'Presencia en comunidad';
  @override
  String get profileClubAdmin => 'Admin';
  @override
  String get profilePlanTitle => 'Mi plan';
  @override
  String get profileNoActivitiesTitle => 'Aún no tienes actividades'; // propuesto
  @override
  String get profileNoActivitiesMessage =>
      'Conecta Strava o registra tu primera actividad';
  @override
  String get profileZonesReview => 'Revisa tus zonas';
  @override
  String get profileZonesReviewBody => // propuesto
      'Revisa tus zonas: las ajustaste hace más de 90 días.';
  @override
  String get profileErrorTitle => 'Algo salió mal'; // propuesto
  @override
  String get profileLoadError => // propuesto
      'No pudimos cargar tu perfil. Revisa tu conexión.';
  @override
  String get profileSummaryError => // propuesto
      'No pudimos cargar tus estadísticas.';

  // ── Perfil · Editar perfil y cuenta ───────────────────────────────────
  @override
  String get editProfileTitle => 'Editar perfil';
  @override
  String get personalDataTitle => 'Datos personales';
  @override
  String get trainingZonesTitle => 'Zonas de entrenamiento';
  @override
  String get preferencesTitle => 'Preferencias';
  @override
  String get weeklyAvailabilityTitle => 'Disponibilidad semanal';
  @override
  String get privacyTitle => 'Privacidad';
  @override
  String get profileNutritionTitle => 'Nutrición';
  @override
  String get accountTitle => 'Cuenta'; // propuesto
  @override
  String get termsAndPrivacy => 'Términos y Privacidad'; // propuesto
  @override
  String get deactivateAccount => 'Desactivar cuenta'; // propuesto
  @override
  String get deleteAccount => 'Eliminar cuenta'; // propuesto
  @override
  String get deactivateTitle => '¿Desactivar tu cuenta?'; // propuesto
  @override
  String get deactivateMessage => // propuesto
      'Tu perfil dejará de verse. Puedes reactivarla durante 30 días '
      'entrando de nuevo.';
  @override
  String get deactivateConfirm => 'Desactivar'; // propuesto
  @override
  String get deleteTitle => '¿Eliminar tu cuenta?'; // propuesto
  @override
  String get deleteMessage => // propuesto
      'Se borrarán tu perfil, tus actividades y tu plan. No se puede '
      'deshacer.';
  @override
  String get deleteConfirm => 'Eliminar'; // propuesto
  @override
  String get accountActionError => // propuesto
      'No pudimos completar la acción. Inténtalo de nuevo.';
  @override
  String get profileSaved => 'Cambios guardados';
  @override
  String get profilePlanMayChange => 'Tu plan puede necesitar ajuste';
  @override
  String get profileSaveError => // propuesto
      'No pudimos guardar los cambios. Inténtalo de nuevo.';
  @override
  String get unsavedTitle => '¿Salir sin guardar?'; // propuesto
  @override
  String get unsavedMessage => 'Perderás los cambios que hiciste.'; // propuesto
  @override
  String get unsavedDiscard => 'Salir sin guardar'; // propuesto
  @override
  String get unsavedKeep => 'Seguir editando'; // propuesto
  @override
  String get selectPlaceholder => 'Elige una opción'; // propuesto

  // ── Perfil · Datos personales ─────────────────────────────────────────
  @override
  String get changePhoto => 'Toca para cambiar foto';
  @override
  String get photoUploading => 'Subiendo foto';
  @override
  String get photoUnsupported => 'Formato no soportado. Usa JPG, PNG o WebP.';
  @override
  String get phoneLabel => 'Teléfono';
  @override
  String get phonePlaceholder => '+57 300 123 4567';
  @override
  String get countryLabel => 'País';
  @override
  String get documentTypeLabel => 'Tipo de documento';
  @override
  String get documentNumberLabel => 'Número de documento';
  @override
  String get bloodTypeLabel => 'Tipo de sangre';
  @override
  String get emergencyContactTitle => 'Contacto de emergencia';
  @override
  String get contactNameLabel => 'Nombre';
  @override
  String get contactPhoneLabel => 'Teléfono';
  @override
  List<String> get countries => const [
    // propuesto (lista corta)
    'Colombia',
    'Argentina',
    'Chile',
    'Ecuador',
    'España',
    'Estados Unidos',
    'México',
    'Perú',
    'Venezuela',
  ];
  @override
  List<String> get documentTypes => const [
    'Cédula de ciudadanía',
    'Cédula de extranjería', // propuesto
    'Tarjeta de identidad', // propuesto
    'Pasaporte', // propuesto
  ];
  @override
  List<String> get bloodTypes => const [
    'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', //
  ];
  @override
  String get errorNameTooShort => 'Escribe tu nombre completo.'; // propuesto
  @override
  String get errorPhoneInvalid => // propuesto
      'Escribe un celular de 10 dígitos (p. ej. 300 123 4567).';
  @override
  String errorTooOld(int maxAge) => // propuesto
      'Revisa la fecha: la edad máxima es de $maxAge años.';
  @override
  String get errorDocumentInvalid => // propuesto
      'Escribe un número de documento de 5 a 12 dígitos.';
  @override
  String get errorContactIncomplete => // propuesto
      'Completa el nombre y el teléfono del contacto.';
  @override
  String get errorHoursMax => 'El máximo por día es de 24 horas.';
  @override
  String get errorHoursInvalid => // propuesto
      'Escribe las horas con números (p. ej. 1,5).';
  @override
  String errorThresholdRange(int min, int max, String unit) => // propuesto
      'Escribe un valor entre $min y $max $unit.';
  @override
  String get errorZoneOrder => // propuesto
      'Esta zona termina antes de empezar.';
  @override
  String get errorZoneGap => // propuesto
      'Hay un hueco entre esta zona y la anterior.';
  @override
  String get errorZoneOverlap => // propuesto
      'Esta zona se cruza con la anterior.';
  @override
  String get errorZoneEnds => 'Revisa los límites de las zonas.'; // propuesto

  // ── Perfil · Zonas de entrenamiento ───────────────────────────────────
  @override
  List<String> get zonesSports => const ['Ciclismo', 'Carrera', 'Natación'];
  @override
  String get zonesHeartRateLong => 'Frecuencia cardiaca';
  @override
  String zonesEstimated(DateTime updated) =>
      'Estimadas · Última actualización: ${updated.day} '
      '${_monthsShort[updated.month - 1]} ${updated.year}';
  @override
  String zonesCustom(DateTime updated) => 'Propias · ${longDate(updated)}';
  @override
  String get zonesMine => 'Mis zonas';
  @override
  String zonesThresholdPower(int watts) => 'Umbral de referencia: FTP $watts W';
  @override
  String zonesThresholdHeartRate(int bpm) => // propuesto
      'Umbral de referencia: FC de umbral $bpm lpm';
  @override
  String get zonesThresholdFieldPower => 'Umbral de referencia (W)';
  @override
  String get zonesThresholdFieldHeartRate => // propuesto
      'Umbral de referencia (lpm)';
  @override
  List<String> get powerZoneNames => const [
    'recuperación activa',
    'resistencia aeróbica',
    'tempo',
    'umbral',
    'VO2 máx',
    'capacidad anaeróbica',
  ];
  @override
  List<String> get heartRateZoneNames => const [
    // propuesto
    'recuperación',
    'resistencia aeróbica',
    'tempo',
    'umbral',
    'VO2 máx',
  ];
  @override
  String profileZoneName(int number, String name) => 'Zona $number · $name';
  @override
  String get unitWatts => 'W';
  @override
  String get unitBpm => 'lpm';
  @override
  String zoneBelow(int value, String unit) => 'Menos de $value $unit';
  @override
  String zoneBetween(int from, int to, String unit) => '$from a $to $unit';
  @override
  String zoneAbove(int value, String unit) => 'Más de $value $unit';
  @override
  String zoneEndLabel(String unit) => 'Termina en ($unit)'; // propuesto
  @override
  String get zonesEdit => 'Editar zonas'; // propuesto
  @override
  String get zonesReset => 'Restablecer estimadas'; // propuesto
  @override
  String get zonesResetTitle => '¿Restablecer tus zonas?'; // propuesto
  @override
  String get zonesResetMessage => // propuesto
      'Volverás a las zonas que estima ELSA y perderás tus ajustes.';
  @override
  String get zonesResetConfirm => 'Restablecer'; // propuesto
  @override
  String get zonesResetDone => 'Zonas restablecidas'; // propuesto
  @override
  String get zonesEmptyTitle => 'Sin zonas para este deporte todavía';
  @override
  String get zonesEmptyMessage => 'Por ahora solo tienes zonas de Ciclismo.';

  // ── Perfil · Disponibilidad, nutrición, preferencias y privacidad ────
  @override
  String get availabilityBlankNotice =>
      'Si dejas un día en blanco, asumimos que puedes entrenar todo el día.';
  @override
  List<String> get weekdayTitles => [for (final d in _weekdays) _cap(d)];
  @override
  String get slotMorning => 'Mañana';
  @override
  String get slotAfternoon => 'Tarde';
  @override
  String get slotNight => 'Noche';
  @override
  String get maxHoursLabel => 'Máx.';
  @override
  String get maxHoursPlaceholder => 'h'; // propuesto
  @override
  String get targetWeightLabel => 'Peso objetivo (kg)';
  @override
  String get heightLabelNutrition => 'Altura (cm)';
  @override
  String get bodyTypeLabel => 'Tipo corporal';
  @override
  List<String> get bodyTypes => const ['Ectomorfo', 'Mesomorfo', 'Endomorfo'];
  @override
  String get dietLabel => 'Tipo de dieta';
  @override
  List<String> get diets => const [
    'Regular',
    'Vegetariana',
    'Vegana',
    'Keto',
    'Paleo',
    'Sin gluten',
  ];
  @override
  String toTargetWeight(double kg) {
    if (kg.abs() < 0.05) return 'Estás en tu peso objetivo'; // propuesto
    final v = _decimal(kg.abs());
    return kg > 0
        ? 'Te faltan $v kg por bajar'
        : 'Te faltan $v kg por subir'; // propuesto («por subir»)
  }

  @override
  String get saveChanges => 'Guardar cambios';
  @override
  String get distanceUnitLabel => 'Unidades de distancia'; // propuesto
  @override
  List<String> get distanceUnits => const ['km', 'millas'];
  @override
  String get mainSportLabel => 'Deporte principal';
  @override
  String get notificationsTitle => 'Notificaciones';
  @override
  String get notifyEvents => 'Alertas de eventos';
  @override
  String get notifyClubs => 'Avisos de tus clubes';
  @override
  String get notifyTrainingReminders => 'Recordatorios de entreno'; // propuesto
  @override
  String get notifySocial => 'Me gusta, comentarios y seguidores'; // propuesto
  @override
  String get notifyChallenges => 'Avisos de tus retos'; // propuesto
  @override
  String get notifyCoach => 'Mensajes del coach'; // propuesto
  @override
  String get quietHoursLabel => 'Horario de silencio'; // propuesto
  @override
  String get quietHoursHint =>
      'En ese horario no sonarán avisos ni recordatorios.'; // propuesto
  @override
  String get quietHoursFrom => 'Desde'; // propuesto
  @override
  String get quietHoursTo => 'Hasta'; // propuesto
  @override
  String get quietHoursInvalid => 'Escribe una hora válida (HH:MM).'; // propuesto
  @override
  String get quietHoursSame =>
      'El inicio y el final no pueden ser la misma hora.'; // propuesto
  @override
  String get pushDeniedNotice =>
      'Las notificaciones están desactivadas en tu teléfono. Actívalas en '
      'Ajustes › ELSA 360 › Notificaciones.'; // propuesto
  @override
  String get pushOpenSettings => 'Abrir ajustes'; // propuesto
  @override
  String get pushOffNotice =>
      'Aún no activaste las notificaciones en este teléfono.'; // propuesto

  // ── Notificaciones (Penpot · 13) ──────────────────────────────────────
  @override
  String get pushTitle => 'Activar notificaciones';
  @override
  String get pushBody =>
      'Recibe actualizaciones en tiempo real sobre tu entrenamiento, mensajes '
      'del coach y actividad de la comunidad.';
  @override
  String get pushError =>
      'No pudimos activar las notificaciones. Revisa el permiso en los '
      'ajustes del teléfono.';
  @override
  String get pushGranted => 'Notificaciones activadas'; // propuesto
  @override
  String get notificationsMarkAll => 'Marcar todas';
  @override
  String get notificationNew => 'Nueva';
  @override
  String get notificationAccept => 'Aceptar';
  @override
  String get notificationDecline => 'Rechazar';
  @override
  String get notificationAccepted => 'Aceptada'; // propuesto
  @override
  String get notificationDeclined => 'Rechazada'; // propuesto
  @override
  String get notificationUnavailable => 'Este contenido ya no está disponible'; // propuesto
  @override
  String get notificationDelete => 'Borrar'; // propuesto
  @override
  String get notificationDeleted => 'Notificación borrada'; // propuesto
  @override
  String get notificationsEmptyTitle => 'No tienes notificaciones'; // propuesto
  @override
  String get notificationsEmptyBody =>
      'Aquí verás la actividad de tu comunidad, tus clubes, eventos y '
      'retos.'; // propuesto
  @override
  String get notificationsError => 'No pudimos cargar tus notificaciones.'; // propuesto
  @override
  String get notificationsErrorBody => 'Inténtalo de nuevo en unos segundos.'; // propuesto
  @override
  String get notificationsOffline =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.'; // propuesto
  @override
  String get notificationsMoreError => 'No pudimos cargar más notificaciones.'; // propuesto
  @override
  String get notificationsMarkAllFailed =>
      'No pudimos marcarlas como leídas. Inténtalo de nuevo.'; // propuesto
  @override
  String get notificationsDeleteFailed => 'No pudimos borrar la notificación.'; // propuesto
  @override
  String get notificationsActionFailed =>
      'No pudimos responder. Inténtalo de nuevo.'; // propuesto
  @override
  String get notificationsReadFailed => 'No pudimos marcarla como leída.'; // propuesto
  @override
  String get notificationsToday => 'Hoy'; // propuesto
  @override
  String get notificationsYesterday => 'Ayer'; // propuesto
  @override
  String get notificationsThisWeek => 'Esta semana'; // propuesto
  @override
  String get notificationsEarlier => 'Anteriores'; // propuesto
  @override
  String get notificationAgeNow => 'Ahora'; // propuesto
  @override
  String notificationAgeMinutes(int minutes) => 'hace $minutes min';
  @override
  String notificationAgeHours(int hours) => 'hace $hours h';
  @override
  String notificationAgeDays(int days) =>
      days == 1 ? 'hace 1 día' : 'hace $days días'; // propuesto
  @override
  String notificationAgeDate(DateTime at) =>
      '${at.day} ${_monthsShort[at.month - 1]}'; // propuesto
  @override
  String notificationUnreadLabel(String title) => 'Nueva. $title'; // propuesto
  @override
  String notifyPostLiked(String actor, int others) => switch (others) {
    0 => '$actor le dio me gusta a tu publicación',
    1 => '$actor y 1 más le dieron me gusta a tu publicación',
    _ => '$actor y $others más le dieron me gusta a tu publicación',
  }; // propuesto
  @override
  String notifyPostCommented(String actor) => '$actor comentó tu publicación'; // propuesto
  @override
  String notifyNewFollower(String actor) => '$actor empezó a seguirte'; // propuesto
  @override
  String get notifyClubJoinRequestTitle => 'Solicitud de unión al club';
  @override
  String notifyClubJoinRequest(String actor, String club) =>
      '$actor quiere unirse a $club';
  @override
  String notifyClubRequestAccepted(String club) => 'Ya eres parte de $club'; // propuesto
  @override
  String notifyClubRoleChanged(String club, {required bool admin}) => admin
      ? 'Ahora administras $club' // propuesto
      : 'Ya no administras $club'; // propuesto
  @override
  String notifyClubMessage(String actor, String club) =>
      '$actor escribió en $club'; // propuesto
  @override
  String notifyClubEventCreatedTitle(String club) => 'Nueva rodada en $club';
  @override
  String notifyClubEventCreated(String club, String event, DateTime? at) =>
      '$club ha programado: ${notifyEventLine(event, at)}';
  @override
  String notifyEventInvite(String actor) => '$actor te invitó a un evento';
  @override
  String notifyEventLine(String event, DateTime? at) =>
      at == null ? event : '$event — ${at.day} ${_monthsShort[at.month - 1]}';
  @override
  String get notifyEventRegistered => 'Tu inscripción está confirmada'; // propuesto
  @override
  String get notifyEventWaitlistPromoted => '¡Se liberó un cupo!'; // propuesto
  @override
  String notifyEventWaitlistPromotedBody(String event) =>
      'Saliste de la lista de espera de $event.'; // propuesto
  @override
  String notifyEventCancelled(String event) => 'Se canceló $event'; // propuesto
  @override
  String get notifyEventCancelledBody => 'Toca para ver el motivo.'; // propuesto
  @override
  String notifyEventReminder(String event) => 'Recuerda: $event'; // propuesto
  @override
  String notifyEventReminderBody(DateTime at) => 'Empieza ${eventDayTime(at)}'; // propuesto
  @override
  String notifyChallengeStarted(String name) => 'Empezó el reto $name'; // propuesto
  @override
  String notifyChallengeEndingSoon(String name) =>
      'El reto $name termina pronto'; // propuesto
  @override
  String notifyDaysLeft(int days) => switch (days) {
    <= 0 => 'Termina hoy',
    1 => 'Queda 1 día',
    _ => 'Quedan $days días',
  }; // propuesto
  @override
  String notifyChallengeGoalReached(String name) =>
      '¡Cumpliste la meta de $name!'; // propuesto
  @override
  String notifyClubChallengeCreated(String club) => 'Nuevo reto en $club'; // propuesto
  @override
  String notifySessionToday(String name) => 'Tu sesión de hoy: $name'; // propuesto
  @override
  String get notifySessionTodayBody => 'Toca para ver los bloques y tus zonas.'; // propuesto
  @override
  String get notifyCoachMessage => 'Tu coach te escribió'; // propuesto
  @override
  String get notifyProTrialEnding => // propuesto
      'Tu prueba de ELSA Pro está por terminar';
  @override
  String get notifyProPaymentConfirmed => // propuesto
      'Confirmamos tu pago de ELSA Pro';
  @override
  String get notifyProPaymentConfirmedBody => // propuesto
      'Ya tienes todas las funciones Pro.';
  @override
  String get notifyProRenewalFailed => // propuesto
      'No pudimos renovar tu plan Pro';
  @override
  String get notifyProRenewalFailedBody => // propuesto
      'Actualiza tu método de pago para no perder tus funciones Pro.';
  @override
  String get notifyClubPointsExpiring => // propuesto
      'Tienes puntos por vencer';
  @override
  String get notifyClubPointsExpiringBody => // propuesto
      'Úsalos en la tienda ELSA antes de que venzan.';
  @override
  String get notifyClubLevelUp => // propuesto
      '¡Subiste de nivel en el Club ELSA!';
  @override
  String get notifyClubLevelUpBody => // propuesto
      'Mira los beneficios de tu nuevo nivel.';
  @override
  String get notifyClubOrderShipped => // propuesto
      'Tu pedido va en camino';
  @override
  String get notifyClubOrderShippedBody => // propuesto
      'Toca para ver la guía de envío.';
  @override
  String get notifyClubReturnApproved => // propuesto
      'Aprobamos tu devolución';
  @override
  String get notifyClubReturnApprovedBody => // propuesto
      'Tus puntos volvieron a tu saldo con su vencimiento.';
  @override
  String get privacyProfileLabel => 'Perfil';
  @override
  List<String> get privacyProfileOptions => const [
    'Público',
    'Solo seguidores',
  ];
  @override
  String get privacyActivitiesLabel =>
      'Visibilidad por defecto de tus actividades';
  @override
  List<String> get privacyActivityOptions => const [
    'Todos',
    'Seguidores',
    'Solo yo',
  ];
  @override
  String get mapPrivacyZone => 'Zona de privacidad del mapa';
  @override
  String get enabled => 'Activada';
  @override
  String get disabled => 'Desactivada';
  @override
  String get privacyMinorNotice =>
      'Por tu edad, tu perfil solo lo ven tus seguidores.';

  // ── Coach IA ──────────────────────────────────────────────────────────
  @override
  String get coachTeamTitle => 'Tu equipo';
  @override
  String get coachConversations => 'Conversaciones';
  @override
  String get coachRoleCoach => 'Coach IA';
  @override
  String get coachRoleNutritionist => 'Nutricionista IA';
  @override
  String get coachRoleWellbeing => 'Bienestar IA';
  @override
  String coachChatTitle(String name, String role) => '$name · $role';
  @override
  String coachInputPlaceholder(String name) => 'Pregúntale a $name...';
  @override
  String get coachSend => 'Enviar'; // propuesto
  @override
  String get coachStop => 'Detener'; // propuesto
  @override
  String get coachMoreOptions => 'Más opciones'; // propuesto
  @override
  String get coachChangeStyle => 'Cambiar estilo'; // propuesto
  @override
  String get coachDeleteHistory => 'Borrar historial'; // propuesto
  @override
  String get coachStyleTitle => 'Elige tu estilo de coaching';
  @override
  String get coachStyleSubtitle => 'Tu coach se adapta a ti';
  @override
  String get coachStyleMotivator => 'Motivador';
  @override
  String get coachStyleMotivatorBody => 'Te celebro cada logro';
  @override
  String get coachStyleTechnical => 'Técnico';
  @override
  String get coachStyleTechnicalBody => 'Datos y métricas, sin rodeos';
  @override
  String get coachStyleFriendly => 'Amigable';
  @override
  String get coachStyleFriendlyBody => 'Como un amigo que entrena contigo';
  @override
  String get coachStyleStrict => 'Estricto';
  @override
  String get coachStyleStrictBody => 'Te empujo a dar tu mejor versión';
  @override
  String get coachStyleConfirm => 'Confirmar estilo';
  @override
  String get coachSendFailed => 'No pudimos enviar tu mensaje.';
  @override
  String get coachResend => 'Reenviar';
  @override
  String get coachUnavailable => 'El coach no está disponible ahora.';
  @override
  String get coachQuotaFree => 'Usaste tu mensaje de hoy';
  @override
  String coachQuotaPremium(int limit) => 'Usaste tus $limit mensajes de hoy';
  @override
  String get coachQuotaBack => 'Vuelves a tener mañana a las 12:00 a. m.';
  @override
  String get coachProposalSoften => 'Suavizar';
  @override
  String get coachProposalMove => 'Mover sesión'; // propuesto
  @override
  String get coachProposalRest => 'Descansar'; // propuesto
  @override
  String get coachPlannedLoad => 'Carga planificada';
  @override
  String get coachProposedLoad => 'Carga propuesta';
  @override
  String get coachProposedDuration => 'Duración propuesta'; // propuesto
  @override
  String get coachNewDay => 'Nuevo día'; // propuesto
  @override
  String coachTss(int tss) => 'TSS $tss';
  @override
  String get coachConfirm => 'Confirmar';
  @override
  String get coachApplied => 'Cambio ya aplicado';
  @override
  String get coachRejected => 'Propuesta descartada'; // propuesto
  @override
  String get coachApplyFailed =>
      'No se pudo aplicar la acción. Inténtalo de nuevo.';
  @override
  String get coachSoftened => 'Sesión suavizada con éxito';
  @override
  String get coachMoved => 'Sesión movida con éxito'; // propuesto
  @override
  String get coachRested => 'Descanso agregado a tu plan'; // propuesto
  @override
  String get coachDeleteTitle => '¿Borrar el historial del coach?';
  @override
  String get coachDeleteBody =>
      'Se borra todo el historial con este agente y los recuerdos que '
      'nacieron de él. Esta acción no se puede deshacer.';
  @override
  String get coachDeleteConfirm => 'Sí, borrar';
  @override
  String get coachDeleteFailed =>
      'No pudimos borrar el historial. Inténtalo de nuevo.';
  @override
  String get coachHistoryDeleted => 'Historial borrado'; // propuesto
  @override
  String get coachHealthDisclaimer =>
      'ELSA no reemplaza a un profesional de la salud. Ante dolor o '
      'síntomas, consulta a un médico.'; // propuesto
  @override
  String get coachRecipesTitle => 'Recetas a tu medida';
  @override
  String get coachRecipesBody =>
      'Con Pro el coach te propone recetas según tus objetivos y lo que '
      'ya comiste. Registrar tus comidas sigue siendo gratis.';
  @override
  String get coachPlanFree => 'Freemium';
  @override
  String get coachPlanPremium => 'Pro';
  @override
  String get coachRecipesFree => 'Registras tus comidas.';
  @override
  String get coachRecipesPremium => 'Recetas a tu medida.';
  @override
  String get coachPremiumStarted => 'Ya eres Pro: tienes 15 mensajes al día.'; // propuesto
  @override
  String get coachLoadFailed => 'No pudimos cargar la conversación.'; // propuesto
  @override
  String coachTooLong(int max) => 'Máximo $max caracteres.'; // propuesto
  @override
  String get coachDuration => 'Duración'; // propuesto
  @override
  String get coachZone => 'Zona'; // propuesto
  @override
  String coachZoneValue(int zone) => 'Z$zone';
  @override
  String get coachLoad => 'Carga'; // propuesto
  @override
  String coachTime(DateTime at) {
    final h12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    return '$h12:${at.minute.toString().padLeft(2, '0')}';
  }

  @override
  String get coachTyping => 'El coach está escribiendo'; // propuesto

  // ── Feed social (Penpot · 09) ─────────────────────────────────────────
  @override
  String get feedFilterLabel => 'Filtros del feed'; // propuesto
  @override
  String get feedFilterAll => 'Todos';
  @override
  String get feedFilterClubs => 'Mis clubes';
  @override
  String get feedFilterCycling => 'Ciclismo';
  @override
  String get feedFilterRunning => 'Running';
  @override
  String get feedRouteMap => 'Mapa de ruta';
  @override
  String get feedHeartRate => 'Frecuencia cardiaca';
  @override
  String get feedDistance => 'Distancia';
  @override
  String get feedTime => 'Tiempo';
  @override
  String get feedTrimps => 'TRIMPS';
  @override
  String get feedTss => 'TSS'; // propuesto
  @override
  String get feedElevation => 'Desnivel';
  @override
  String get feedPace => 'Ritmo';
  @override
  String feedPaceValue(int secondsPerKm) =>
      '${secondsPerKm ~/ 60}:'
      '${(secondsPerKm % 60).toString().padLeft(2, '0')} /km';
  @override
  String get feedFirstLike => 'Sé el primero en dar me gusta';
  @override
  String get feedErrorMessage => 'Revisa tu conexión e inténtalo de nuevo.';
  @override
  String get feedNoFollowingTitle => 'Sin actividades de seguidos';
  @override
  String get feedNoFollowingBody => 'Sigue deportistas para ver su actividad';
  @override
  String get feedQuietTitle => 'Tus deportistas aún no tienen actividades';
  @override
  String get feedQuietBody =>
      'Sigue a otros deportistas para ver aquí sus actividades.';
  @override
  String get feedFilterEmptyTitle => 'No hay actividades con este filtro'; // propuesto
  @override
  String get feedFilterEmptyBody => 'Prueba con otro filtro.'; // propuesto
  @override
  String get feedMineEmptyTitle => 'Aún no has compartido actividades'; // propuesto
  @override
  String get feedMineEmptyBody => 'Comparte una sesión hecha para verla aquí.'; // propuesto
  @override
  String get feedMoreError => 'No pudimos cargar más.'; // propuesto
  @override
  String get feedEnd => 'Ya viste todo.'; // propuesto
  @override
  String get feedRefreshFailed => 'No pudimos actualizar. Revisa tu conexión.'; // propuesto
  @override
  String get feedPhotoLabel => 'Foto de la actividad'; // propuesto
  @override
  String get feedPhotoError => 'No se pudo cargar la foto'; // propuesto
  @override
  String get feedAchievement => 'Logro'; // propuesto
  @override
  String feedLikes(int count, {required bool liked}) =>
      '${count == 1 ? '1 me gusta' : '${_thousands(count)} me gusta'}'
      '${liked ? ', te gusta' : ''}'; // propuesto
  @override
  String feedComments(int count) =>
      count == 1 ? '1 comentario' : '${_thousands(count)} comentarios'; // propuesto
  @override
  String get feedShare => 'Compartir'; // propuesto
  @override
  String get discoverTitle => 'Descubrir deportistas';
  @override
  String get discoverSearch => 'Buscar deportistas';
  @override
  String get discoverEmptyTitle => 'No encontramos deportistas'; // propuesto
  @override
  String get discoverEmptyBody => 'Prueba con otro nombre.'; // propuesto
  @override
  String get discoverNoneTitle => 'No hay sugerencias por ahora'; // propuesto
  @override
  String get discoverNoneBody => 'Busca a alguien por su nombre.'; // propuesto
  @override
  String get discoverError => 'No se pudieron cargar los deportistas'; // propuesto
  @override
  String get follow => 'Seguir';
  @override
  String get followingLabel => 'Siguiendo';
  @override
  String followPerson(String name) => 'Seguir a $name'; // propuesto
  @override
  String followingPerson(String name) => 'Siguiendo a $name'; // propuesto
  @override
  String unfollowTitle(String name) => '¿Dejar de seguir a $name?'; // propuesto
  @override
  String get unfollowBody => 'Sus actividades ya no saldrán en tu feed.'; // propuesto
  @override
  String get unfollowConfirm => 'Dejar de seguir'; // propuesto
  @override
  String get followFailed =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.'; // propuesto
  @override
  String get visibilityTitle => '¿Quién ve esta actividad?';
  @override
  String get visibilityEveryoneBody =>
      'Cualquier persona en ELSA360 puede ver esta actividad.';
  @override
  String get visibilityFollowersBody => 'Solo las personas que te siguen.';
  @override
  String get visibilityOnlyMeBody => 'Nadie más puede verla.';
  @override
  String get visibilityUseDefault => 'Usar la de mi perfil'; // propuesto
  @override
  String get visibilitySaved => 'Visibilidad guardada'; // propuesto
  @override
  String get moreOptions => 'Más opciones'; // propuesto
  @override
  String get postTitle => 'Publicación'; // propuesto
  @override
  String get postError => 'No se pudo cargar la publicación'; // propuesto
  @override
  String get postGoneTitle => 'Esta publicación ya no está disponible'; // propuesto
  @override
  String get postGoneBody =>
      'Puede que la hayan borrado o que ya no puedas verla.'; // propuesto
  @override
  String get commentsTitle => 'Comentarios'; // propuesto
  @override
  String get commentsEmpty => 'Aún no hay comentarios. Escribe el primero.'; // propuesto
  @override
  String get commentsError => 'No pudimos cargar los comentarios.'; // propuesto
  @override
  String get commentsMore => 'Ver más comentarios'; // propuesto
  @override
  String get commentPlaceholder => 'Escribe un comentario'; // propuesto
  @override
  String get commentSend => 'Enviar comentario'; // propuesto
  @override
  String get commentFailed => 'No pudimos enviar tu comentario.'; // propuesto
  @override
  String get commentDelete => 'Eliminar'; // propuesto
  @override
  String get commentDeleteTitle => '¿Eliminar tu comentario?'; // propuesto
  @override
  String get commentDeleteFailed => 'No pudimos eliminar el comentario.'; // propuesto
  @override
  String get cantUndo => 'Esta acción no se puede deshacer.'; // propuesto
  @override
  String get undo => 'Deshacer'; // propuesto
  @override
  String get postHide => 'Ocultar'; // propuesto
  @override
  String get postHidden => 'No verás más esta publicación'; // propuesto
  @override
  String get postReport => 'Reportar'; // propuesto
  @override
  String get postVisibility => 'Quién la ve'; // propuesto
  @override
  String get postDelete => 'Eliminar'; // propuesto
  @override
  String get postDeleteTitle => '¿Eliminar esta publicación?'; // propuesto
  @override
  String get postDeleteConfirm => 'Sí, eliminar'; // propuesto
  @override
  String get postDeleted => 'Publicación eliminada'; // propuesto
  @override
  String get postDeleteFailed => 'No pudimos eliminar la publicación.'; // propuesto
  @override
  String get likeFailed => 'No pudimos guardar tu me gusta.'; // propuesto
  @override
  String get actionFailed => 'No pudimos hacerlo. Inténtalo de nuevo.'; // propuesto
  @override
  String get reportTitle => '¿Por qué la reportas?'; // propuesto
  @override
  String get reportBody => 'La persona no sabrá que fuiste tú.'; // propuesto
  @override
  String get reportSpam => 'Es spam'; // propuesto
  @override
  String get reportHarassment => 'Acoso o insultos'; // propuesto
  @override
  String get reportInappropriate => 'Contenido inapropiado'; // propuesto
  @override
  String get reportFalse => 'Información falsa'; // propuesto
  @override
  String get reportOther => 'Otro motivo'; // propuesto
  @override
  String get reportSend => 'Enviar reporte'; // propuesto
  @override
  String get reported => 'Gracias. Vamos a revisarla.'; // propuesto
  @override
  String blockPerson(String name) => 'Bloquear a $name'; // propuesto
  @override
  String blockTitle(String name) => '¿Bloquear a $name?'; // propuesto
  @override
  String get blockBody =>
      'No verás nada de esta persona y ella no verá nada tuyo.'; // propuesto
  @override
  String get blockConfirm => 'Sí, bloquear'; // propuesto
  @override
  String get blocked => 'Bloqueaste a esta persona'; // propuesto
  @override
  String get athleteTitle => 'Perfil'; // propuesto
  @override
  String get athleteError => 'No se pudo cargar el perfil'; // propuesto
  @override
  String get athleteGoneTitle => 'Este perfil no está disponible'; // propuesto
  @override
  String get athleteGoneBody => 'Puede que ya no exista.'; // propuesto
  @override
  String get athletePrivateTitle => 'Perfil solo para seguidores'; // propuesto
  @override
  String athletePrivateBody(String name) =>
      'Sigue a $name para ver sus actividades.'; // propuesto
  @override
  String get athleteNoPosts => 'Aún no tiene actividades'; // propuesto
  @override
  String get athleteNoPostsBody => 'Cuando comparta una, la verás aquí.'; // propuesto
  @override
  String get composeActivityTitle => 'Compartir actividad'; // propuesto
  @override
  String get composeTextTitle => 'Nueva publicación'; // propuesto
  @override
  String get composeNameLabel => 'Título'; // propuesto
  @override
  String get composeNameHint => 'Ej.: Rodada de la mañana'; // propuesto
  @override
  String get composeTextLabel => 'Texto'; // propuesto
  @override
  String get composeTextOptional => 'Texto (opcional)'; // propuesto
  @override
  String get composeTextHint => 'Cuenta cómo te fue'; // propuesto
  @override
  String get composeAddPhoto => 'Agregar foto'; // propuesto
  @override
  String get composePublish => 'Publicar'; // propuesto
  @override
  String get composePublished => 'Publicado en tu feed'; // propuesto
  @override
  String get composeLoadError => 'No se pudo abrir la actividad'; // propuesto
  @override
  String get composeFailed =>
      'No pudimos publicar. Revisa tu conexión e inténtalo de nuevo.'; // propuesto
  @override
  String get composeAlreadyShared => 'Ya lo compartiste en tu feed.'; // propuesto
  @override
  String get composeEntry => 'Publicar en el feed'; // propuesto
  @override
  String tooLong(int max) => 'Máximo $max caracteres.'; // propuesto
  /// «hace 2 h» y «hace 1 d» son de Penpot; lo demás, propuesto.
  @override
  String socialWhen(DateTime at, DateTime now) {
    final ago = now.difference(at);
    if (ago.inMinutes < 1) return 'ahora';
    if (ago.inHours < 1) return 'hace ${ago.inMinutes} min';
    if (ago.inDays < 1) return 'hace ${ago.inHours} h';
    if (ago.inDays < 7) return 'hace ${ago.inDays} d';
    final day = '${at.day} ${_monthsShort[at.month - 1]}';
    return at.year == now.year ? day : '$day ${at.year}';
  }

  // ── Clubes (Penpot · 10) ──────────────────────────────────────────────
  @override
  String get homeClubsTitle => 'Tus clubes';
  @override
  String get homeClubsAll => 'Ver todos los clubes';
  @override
  String get homeChallengesTitle => 'Retos';
  @override
  String get homeNoClubs => 'Aún no estás en un club';
  @override
  String get homeSuggestedClubs => 'Ver clubes sugeridos';
  @override
  String get clubsMine => 'Mis clubes';
  @override
  String get clubsSuggested => 'Clubes sugeridos';
  @override
  String get clubsSearch => 'Buscar clubes'; // propuesto
  @override
  String get clubsCreate => 'Crear club'; // propuesto
  @override
  String get clubsError => 'No se pudieron cargar los clubes'; // propuesto
  @override
  String get clubsErrorBody => 'Revisa tu conexión e inténtalo de nuevo.'; // propuesto
  @override
  String get clubsSearchHint => 'Busca por nombre o ciudad'; // propuesto
  @override
  String get clubsSearchEmpty => 'Sin resultados'; // propuesto
  @override
  String get clubsSearchEmptyBody => 'Prueba con otro nombre u otro deporte.'; // propuesto
  @override
  String get clubsMoreError => 'No pudimos cargar más.'; // propuesto
  @override
  String get clubPublic => 'Público';
  @override
  String get clubPrivate => 'Privado';
  @override
  String get clubMember => 'Miembro';
  @override
  String get clubAdmin => 'Administrador';
  @override
  String get clubEvents => 'Eventos';
  @override
  String get clubChallenges => 'Retos';
  @override
  String get clubChat => 'Chat';
  @override
  String get clubHighlights => 'Destacados';
  @override
  String get clubSections => 'Secciones del club'; // propuesto
  @override
  String get clubLeave => 'Salir del Club';
  @override
  String get clubJoin => 'Unirme';
  @override
  String get clubRequest => 'Solicitar';
  @override
  String get clubSoleAdminBody =>
      'Eres el único administrador. Asigna a otra persona antes de salir.';
  @override
  String get clubAssignAdmin => 'Asignar administrador';
  @override
  String get clubErrorTitle => 'Algo salió mal';
  @override
  String get clubErrorBody => 'No pudimos cargar el club. Inténtalo de nuevo.';
  @override
  String get clubGoneTitle => 'Este club ya no está disponible'; // propuesto
  @override
  String get clubGoneBody => 'Puede que lo hayan eliminado.'; // propuesto
  @override
  String get clubSectionError => 'No se pudo cargar esta sección'; // propuesto
  @override
  String get clubNoEvents => 'No hay eventos del club aún';
  @override
  String get clubNoEventsBody =>
      'Cuando el administrador cree uno, aparecerá aquí.';
  @override
  String get clubNoEventsAdmin => 'Crea el primer evento para tu club.';
  @override
  String get clubNoChallenges => 'No hay retos del club aún';
  @override
  String get clubNoChallengesBody =>
      'Cuando el administrador cree uno, aparecerá aquí.';
  @override
  String get clubNoChallengesAdmin => 'Crea el primer reto para tu club.';
  @override
  String get clubNoHighlights => 'No hay destacados aún'; // propuesto
  @override
  String get clubNoHighlightsBody =>
      'Cuando el administrador publique uno, aparecerá aquí.'; // propuesto
  @override
  String get clubNoHighlightsAdmin => 'Publica el primero para tu club.'; // propuesto
  @override
  String get clubCreateEvent => 'Crear evento';
  @override
  String get clubCreateChallenge => 'Crear reto';
  @override
  String get clubNewHighlight => 'Nuevo destacado';
  @override
  String get clubPinned => 'Fijado';
  @override
  String get clubPhoto => 'Foto del club'; // propuesto
  @override
  String get clubRouteMap => 'Mapa de ruta';
  @override
  String get clubAccept => 'Aceptar';
  @override
  String get clubReject => 'Rechazar';
  @override
  String get clubCancelRequest => 'Cancelar solicitud'; // propuesto
  @override
  String get clubChatMembersOnly => 'El chat es solo para miembros del club.'; // propuesto
  @override
  String get clubMembersTitle => 'Miembros'; // propuesto
  @override
  String get clubInvite => 'Invitar'; // propuesto
  @override
  String get clubEdit => 'Editar club'; // propuesto
  @override
  String get clubDelete => 'Eliminar club'; // propuesto
  @override
  String get clubLeaveBody => 'Dejarás de ver su chat y sus beneficios.'; // propuesto
  @override
  String get clubLeaveConfirm => 'Salir'; // propuesto
  @override
  String get clubRejectConfirm => 'Rechazar';
  @override
  String get clubDeleteBody =>
      'Se borran sus eventos, retos y chat para todos. No se puede deshacer.'; // propuesto
  @override
  String get clubDeleteConfirm => 'Eliminar'; // propuesto
  @override
  String get clubMembersSearch => 'Buscar miembros'; // propuesto
  @override
  String get clubMembersError => 'No se pudieron cargar los miembros'; // propuesto
  @override
  String get clubMembersEmpty => 'Nadie con ese nombre'; // propuesto
  @override
  String get clubMembersEmptyBody => 'Revisa cómo lo escribiste.'; // propuesto
  @override
  String get clubYou => 'Tú'; // propuesto
  @override
  String get clubMakeAdmin => 'Hacer administrador'; // propuesto
  @override
  String get clubRemoveAdmin => 'Quitar rol de administrador'; // propuesto
  @override
  String get clubRemoveMember => 'Expulsar del club'; // propuesto
  @override
  String get clubMakeAdminBody =>
      'Podrá aceptar solicitudes, crear eventos y retos, y editar el club.'; // propuesto
  @override
  String get clubRemoveAdminBody => 'Seguirá en el club como miembro.'; // propuesto
  @override
  String get clubRemoveBody => 'Dejará de ver el contenido del club.'; // propuesto
  @override
  String get clubConfirm => 'Confirmar'; // propuesto
  @override
  String get clubRemoveConfirm => 'Expulsar'; // propuesto
  @override
  String get clubRequestCancelled => 'Solicitud cancelada'; // propuesto
  @override
  String get clubDeleted => 'Club eliminado'; // propuesto
  @override
  String get clubInvited => 'Enlace de invitación copiado'; // propuesto
  @override
  String get clubOffline => 'Sin conexión. No se guardó el cambio.'; // propuesto
  @override
  String get clubForbidden => 'Tu rol no permite hacer esto.'; // propuesto
  @override
  String get clubActionFailed =>
      'No pudimos guardar el cambio. Inténtalo de nuevo.'; // propuesto
  @override
  String get clubEditTitle => 'Editar club'; // propuesto
  @override
  String get clubName => 'Nombre';
  @override
  String get clubNameHint => 'Ej.: Grupeta La Calera'; // propuesto
  @override
  String get clubDescription => 'Descripción';
  @override
  String get clubDescriptionHint =>
      'Ej.: Rodamos los domingos desde el Parque Simón Bolívar.'; // propuesto
  @override
  String get clubCity => 'Ciudad'; // propuesto
  @override
  String get clubCityHint => 'Ej.: Bogotá'; // propuesto
  @override
  String get clubSportLabel => 'Deporte'; // propuesto
  @override
  String get clubAccess => 'Acceso'; // propuesto
  @override
  String get clubAccessPublicBody =>
      'Cualquiera puede unirse y ver lo que publica el club.'; // propuesto
  @override
  String get clubAccessPrivateBody =>
      'Un administrador aprueba cada solicitud.'; // propuesto
  @override
  String get clubAddLogo => 'Agregar logo'; // propuesto
  @override
  String get clubChangeLogo => 'Cambiar logo'; // propuesto
  @override
  String get clubCreateSubmit => 'Crear';
  @override
  String get clubCreated => 'Club creado'; // propuesto
  @override
  String get clubSaved => 'Cambios guardados'; // propuesto
  @override
  String get clubFormFailed =>
      'No pudimos guardar el club. Inténtalo de nuevo.'; // propuesto
  @override
  String get clubNameTaken => 'Ya hay un club con ese nombre.'; // propuesto
  @override
  String get clubGoing => 'Voy';
  @override
  String get clubNotGoing => 'No voy';
  @override
  String get clubAttendance => 'Tu respuesta'; // propuesto
  @override
  String get clubFinished => 'Terminado';
  @override
  String get clubEventTitle => 'Evento'; // propuesto
  @override
  String get clubChallengeTitle => 'Reto'; // propuesto
  @override
  String get clubItemGone => 'Ya no está disponible'; // propuesto
  @override
  String get clubItemError => 'No se pudo abrir'; // propuesto
  @override
  String get clubChallengeDates => 'Fechas';
  @override
  String get clubChallengeGoal => 'Meta';
  @override
  String get clubChallengeLeft => 'Días restantes';
  @override
  String get clubChallengeElapsed => 'Tiempo transcurrido';
  @override
  String get clubChallengeMine => 'Tu avance';
  @override
  String get clubChallengeGroup => 'Avance del grupo';
  @override
  String get clubParticipate => 'Participar';
  @override
  String get clubTime => 'Tiempo';
  @override
  String get clubDistance => 'Distancia';
  @override
  String get clubElevation => 'Elevación';
  @override
  String get clubChatHint => 'Escribe un mensaje...';
  @override
  String get clubChatEmpty => 'Aún no hay mensajes'; // propuesto
  @override
  String get clubChatEmptyBody => 'Escribe el primero.'; // propuesto
  @override
  String get clubChatError => 'No se pudo cargar el chat'; // propuesto
  @override
  String get clubChatLeft => 'Saliste del club';
  @override
  String get clubMessageFailed => 'No se envió'; // propuesto
  @override
  String get clubMessageSending => 'Enviando'; // propuesto
  @override
  String get clubEventNameHint => 'Ej.: Rodada de los domingos';
  @override
  String get clubDate => 'Fecha';
  @override
  String get clubDateHint => 'DD/MM/AAAA, HH:MM';
  @override
  String get clubPlace => 'Lugar';
  @override
  String get clubPlaceHint => 'Ej.: Parque Simón Bolívar, Bogotá';
  @override
  String get clubEventDescriptionHint =>
      'Ej.: Salida en grupo a ritmo controlado.';
  @override
  String get clubChallengeDescriptionHint =>
      'Ej.: Sumemos 5.000 km entre todos antes de fin de año.';
  @override
  String get clubRange => 'Inicio y fin';
  @override
  String get clubRangeHint => 'DD/MM/AAAA a DD/MM/AAAA';
  @override
  String get clubMetricLabel => 'Qué se suma'; // propuesto
  @override
  String get clubText => 'Texto';
  @override
  String get clubPhotoKind => 'Foto';
  @override
  String get clubRouteKind => 'Ruta';
  @override
  String get clubHighlightKindLabel => 'Tipo de destacado'; // propuesto
  @override
  String get clubTextHint => 'Ej.: Este domingo salimos 6:00 a. m. en punto.';
  @override
  String get clubPinTop => 'Fijar arriba';
  @override
  String get clubPinOrder => 'Orden de los fijos: el más reciente arriba';
  @override
  String get clubPublish => 'Publicar';
  @override
  String get clubPickPhoto => 'Elegir foto'; // propuesto
  @override
  String get clubPickRoute => 'Elegir ruta'; // propuesto
  @override
  String get clubEventCreated => 'Evento creado'; // propuesto
  @override
  String get clubChallengeCreated => 'Reto creado'; // propuesto
  @override
  String get clubHighlightPublished => 'Destacado publicado'; // propuesto
  @override
  String get clubContentFailed => 'No pudimos publicarlo. Inténtalo de nuevo.'; // propuesto
  @override
  String get clubBenefitOpen => 'Abrir beneficio';
  @override
  String get clubBenefitUnlocked => 'Desbloqueado';
  @override
  String get clubBenefitLocked => 'Bloqueado';
  @override
  String get clubBenefitRedeemed => 'Redimido';
  @override
  String get clubBenefitSoldOut => 'cupo agotado';
  @override
  String get clubBenefitError => 'No se pudo cargar tu participación'; // propuesto
  @override
  String get clubQr => 'QR de redención';
  @override
  String get clubQrBody => 'Muestra este código en la tienda';
  @override
  String get clubInvalidDate => 'Esa fecha no existe. Revisa el formato.'; // propuesto
  @override
  String get clubPastDate => 'Elige una fecha que no haya pasado.'; // propuesto
  @override
  String get clubEndBeforeStart => 'El fin debe ser después del inicio.'; // propuesto
  @override
  String get clubInvalidGoal => 'Escribe un número mayor que 0.'; // propuesto
  @override
  String get clubPickPhotoError => 'Elige una foto.'; // propuesto
  @override
  String get clubPickRouteError => 'Elige una ruta.'; // propuesto
  @override
  String clubSport({required bool running}) =>
      running ? feedFilterRunning : feedFilterCycling;
  @override
  String clubMembers(int count) =>
      count == 1 ? '1 miembro' : '${_thousands(count)} miembros';
  @override
  String clubRequestSent(String club) =>
      'El administrador debe aprobar tu solicitud para unirte a $club.';
  @override
  String clubRequestRejected(String club) =>
      'El administrador no aprobó tu solicitud para unirte a $club. '
      'Puedes volver a solicitar.'; // propuesto
  @override
  String clubRequests(int count) => 'Solicitudes pendientes ($count)';
  @override
  String clubRejectTitle(String name) => '¿Rechazar a $name?'; // propuesto
  @override
  String get clubRejectBody => 'Podrá volver a solicitar más adelante.'; // propuesto
  @override
  String clubLeaveTitle(String club) => '¿Salir de $club?'; // propuesto
  @override
  String clubDeleteTitle(String club) => '¿Eliminar $club?'; // propuesto
  @override
  String clubMakeAdminTitle(String name) => '¿Hacer administrador a $name?'; // propuesto
  @override
  String clubRemoveAdminTitle(String name) => '¿Quitar el rol a $name?'; // propuesto
  @override
  String clubRemoveTitle(String name) => '¿Expulsar a $name?'; // propuesto
  @override
  String clubMemberOptions(String name) => 'Opciones de $name'; // propuesto
  @override
  String clubJoined(String club) => 'Ya haces parte de $club'; // propuesto
  @override
  String clubLeft(String club) => 'Saliste de $club'; // propuesto
  @override
  String clubMadeAdmin(String name) => '$name ahora es administrador'; // propuesto
  @override
  String clubMadeMember(String name) => '$name ahora es miembro'; // propuesto
  @override
  String clubMemberRemoved(String name) => '$name ya no está en el club'; // propuesto
  @override
  String clubRequestAccepted(String name) => '$name ya hace parte del club'; // propuesto
  @override
  String clubRequestDeclined(String name) => 'Rechazaste a $name'; // propuesto
  @override
  String tooShort(int min) => 'Mínimo $min caracteres.'; // propuesto
  @override
  String clubEventRow(DateTime at, String place) =>
      '${_clubDay(at)} · ${place.split(',').first}';
  @override
  String clubEventMoment(DateTime at) =>
      '${_clubDay(at)}, ${coachTime(at)} ${at.hour < 12 ? 'a. m.' : 'p. m.'}';
  @override
  String clubDateRange(DateTime from, DateTime to) =>
      '${from.day} ${_monthsShort[from.month - 1]} – '
      '${to.day} ${_monthsShort[to.month - 1]}';
  @override
  String clubAmount(int value, {required bool hours, required bool meters}) =>
      '${_thousands(value)} ${hours ? 'h' : (meters ? 'm' : 'km')}';
  @override
  String clubChallengeName(String amount, {required bool running}) =>
      '${running ? 'Correr' : 'Rodar'} $amount';
  @override
  String clubGoal(String amount) => 'Meta: $amount';
  @override
  String clubGoalDetail(String metric, String amount) => '$metric · $amount';
  @override
  String clubDaysLeft(int days, {required bool over}) =>
      over ? '0 d' : 'Termina en $days\u00A0d';
  @override
  String clubParticipationRow(int events, int benefits) => [
    events == 1 ? '1 evento' : '$events eventos',
    if (benefits > 0)
      benefits == 1
          ? '1 beneficio disponible'
          : '$benefits beneficios disponibles',
  ].join(' · ');
  @override
  String clubParticipation(int events, String club) => switch (events) {
    0 => 'Aún no has participado en eventos del $club',
    1 => 'Has participado en 1 evento del $club',
    _ => 'Has participado en $events eventos del $club',
  };
  @override
  String clubBenefitBody(int events, DateTime until) =>
      'Por tus ${events == 1 ? '1 evento' : '$events eventos'} con el club · '
      'vence el ${mediumDate(until)}';
  @override
  String clubGoalHint({required bool hours, required bool meters}) =>
      'Ej.: ${clubAmount(hours ? 200 : 5000, hours: hours, meters: meters)}';

  // ── Retos (Penpot · 11) ───────────────────────────────────────────────
  @override
  String get composeAchievementTitle => 'Compartir logro'; // propuesto
  @override
  String get homeChallengesAll => 'Ver todos los retos'; // propuesto
  @override
  String get communitySections => 'Secciones de Comunidad'; // propuesto
  @override
  String get communityClubs => 'Clubes'; // propuesto
  @override
  String get communityChallenges => 'Retos'; // propuesto
  @override
  String get challengeFilters => 'Filtros de retos'; // propuesto
  @override
  String get challengeSport => 'Deporte';
  @override
  String get challengeSort => 'Ordenar';
  @override
  String get challengeMine => 'Mis retos';
  @override
  String get challengeAvailable => 'Disponibles';
  @override
  String get challengeFinishedFilter => 'Finalizados';
  @override
  String get challengeMetricFilter => 'Tipo de meta';
  @override
  String get challengeApply => 'Aplicar';
  @override
  String get challengeClearFilters => 'Limpiar filtros';
  @override
  String get challengeSortForYou => 'Para ti';
  @override
  String get challengeSortEnding => 'Termina pronto';
  @override
  String get challengeSortPopular => 'Más participantes';
  @override
  String get challengeOutingsType => 'Salidas'; // propuesto
  @override
  String get challengeEmptyFilters => 'Ningún reto coincide con estos filtros.';
  @override
  String get challengeEmpty => 'Aún no hay retos'; // propuesto
  @override
  String get challengeEmptyBody => 'Cuando haya uno nuevo, lo verás aquí.'; // propuesto
  @override
  String get challengeEmptyMine => 'Aún no participas en ningún reto'; // propuesto
  @override
  String get challengeEmptyMineBody =>
      'Mira los disponibles y únete al que quieras.'; // propuesto
  @override
  String get challengeSeeAvailable => 'Ver disponibles'; // propuesto
  @override
  String get challengeListError => 'No se pudieron cargar los retos'; // propuesto
  @override
  String get challengePickClub => '¿Para qué club es el reto?'; // propuesto
  @override
  String get challengeEnrollPick => '¿Qué club quieres inscribir?'; // propuesto
  @override
  String get challengeParticipants => 'Participantes';
  @override
  String get challengeLeft => 'Días restantes';
  @override
  String get challengePaceTitle => 'Ritmo y señal';
  @override
  String get challengeReachable => 'alcanzable';
  @override
  String get challengeDemanding =>
      'Es una meta muy exigente para los días que quedan';
  @override
  String get challengeMyProgress => 'Tu progreso';
  @override
  String get challengeTabs => 'Secciones del reto'; // propuesto
  @override
  String get challengeRanking => 'Ranking';
  @override
  String get challengeClubs => 'Clubes';
  @override
  String get challengeInfo => 'Info';
  @override
  String get challengeJoined => 'Participando';
  @override
  String get challengeLeave => 'Salir del Reto';
  @override
  String get challengeLeaveTitle => '¿Salir del reto?'; // propuesto
  @override
  String get challengeLeaveBody =>
      'Perderás lo que llevas. Si vuelves a unirte, contará desde ese día.'; // propuesto
  @override
  String get challengeLeaveConfirm => 'Salir'; // propuesto
  @override
  String get challengeFinishedBadge => 'Finalizado';
  @override
  String get challengeClosedBadge => 'Cerrado'; // propuesto
  @override
  String get challengeFullBadge => 'Cupo lleno'; // propuesto
  @override
  String get challengeFullNotice => 'Este reto ya no tiene cupo.'; // propuesto
  @override
  String get challengeMembersOnly =>
      'Únete al club para participar en este reto.'; // propuesto
  @override
  String get challengeReadOnly =>
      'Solo lectura: no puedes unirte ni registrar avance.';
  @override
  String get challengeBeFirst =>
      '¡Puedes ser el primero en este reto si comienzas hoy!';
  @override
  String get challengeReached => '¡Meta cumplida!'; // propuesto
  @override
  String get challengeReachedBadge => 'Meta cumplida'; // propuesto
  @override
  String get challengeCelebrationImage => 'Trofeo: cumpliste la meta'; // propuesto
  @override
  String get challengeShare => 'Compartir en el feed'; // propuesto
  @override
  String get challengeSeeRanking => 'Ver ranking'; // propuesto
  @override
  String get challengeRules => 'Reglas';
  @override
  String get challengeWhatCounts => 'Qué cuenta';
  @override
  String get challengeWhichActivities => 'Qué actividades valen';
  @override
  String get challengeTie => 'Desempate';
  @override
  String get challengeTieValue => 'Quien llegó primero a la meta';
  @override
  String get challengeSource =>
      'Fuente de datos: Garmin, Strava, Wahoo y Polar';
  @override
  String get challengeDatesRule =>
      'Regla de fechas: cuentan las actividades desde el día en que te unes';
  @override
  String get challengeSync => 'Sincronizar actividades';
  @override
  String get challengeSyncUpToDate => 'Tus actividades ya están al día'; // propuesto
  @override
  String get challengeSyncFailed =>
      'No pudimos sincronizar. Inténtalo de nuevo.'; // propuesto
  @override
  String get challengeAnonymous => 'Deportista';
  @override
  String get challengeRankingEmpty =>
      'Aún no hay participantes. ¡Sé el primero!';
  @override
  String get challengeRankingError => 'No se pudo cargar el ranking'; // propuesto
  @override
  String get challengeRankingLimited =>
      'Con el plan Freemium ves los 10 primeros y tu posición.'; // propuesto
  @override
  String get challengeRankingAll => 'Ver el ranking completo'; // propuesto
  @override
  String get challengeMyPosition => 'Tu posición'; // propuesto
  @override
  String get challengeClubsEmpty => 'Ningún club inscrito aún';
  @override
  String get challengeClubsError => 'No se pudieron cargar los clubes'; // propuesto
  @override
  String get challengeEnroll => 'Inscribir mi club';
  @override
  String get challengeEdit => 'Editar reto'; // propuesto
  @override
  String get challengeClose => 'Cerrar reto'; // propuesto
  @override
  String get challengeCloseTitle => '¿Cerrar el reto?'; // propuesto
  @override
  String get challengeCloseBody =>
      'Termina hoy para todos y no se puede volver a abrir.'; // propuesto
  @override
  String get challengeCloseConfirm => 'Cerrar reto'; // propuesto
  @override
  String get challengeEditLocked =>
      'El reto ya empezó: solo puedes cambiar la descripción y alargar el final.'; // propuesto
  @override
  String get challengeStartLocked => 'El reto ya empezó: no cambies el inicio.'; // propuesto
  @override
  String get challengeEndShortened =>
      'El reto ya empezó: solo puedes alargar el final.'; // propuesto
  @override
  String get challengeSaved => 'Cambios guardados'; // propuesto
  @override
  String get challengeSaveFailed =>
      'No pudimos guardar el reto. Inténtalo de nuevo.'; // propuesto
  @override
  String get challengeJoinedToast => 'Ya participas en el reto'; // propuesto
  @override
  String get challengeLeftToast => 'Saliste del reto'; // propuesto
  @override
  String get challengeClosedToast => 'Reto cerrado'; // propuesto
  @override
  String get challengeOffline => 'Sin conexión. No se guardó el cambio.'; // propuesto
  @override
  String get challengeFullToast => 'El reto se llenó antes de que te unieras.'; // propuesto
  @override
  String get challengeOverToast => 'Este reto ya terminó.'; // propuesto
  @override
  String get challengeForbidden => 'Tu rol no permite hacer esto.'; // propuesto
  @override
  String get challengeActionFailed => 'No pudimos hacerlo. Inténtalo de nuevo.'; // propuesto
  @override
  String challengeFilterCount(String label, int count) =>
      count == 0 ? label : '$label · $count';
  @override
  String challengeSportOption(String sport, int count) => '$sport ($count)';
  @override
  String challengeEmptySport(String sport) => 'Aún no hay retos de $sport';
  @override
  String challengeOutings(int count) =>
      count == 1 ? '1 salida' : '$count salidas';
  @override
  String challengeOutingsName(int count, int minKm) =>
      '${challengeOutings(count)} de $minKm km o más';
  @override
  String challengeOutingsRule(int minKm) => 'Salidas de $minKm km o más'; // propuesto
  @override
  String challengeElevationName(String amount) => '$amount de desnivel';
  @override
  String challengePeople(int count) =>
      count == 1 ? '1 participante' : '${_thousands(count)} participantes';
  @override
  String challengePeopleOf(int count, int capacity) =>
      '$count de ${_thousands(capacity)} cupos'; // propuesto
  @override
  String challengeEndsIn(int days) =>
      days == 0 ? 'Termina hoy' : 'Termina en $days\u00A0d';
  @override
  String challengeStartsIn(int days) => 'Empieza en $days\u00A0d'; // propuesto
  @override
  String challengeZeroDays() => '0 días';
  @override
  String challengeNeedEvery(int days) =>
      days == 1 ? 'Necesitas 1 cada día' : 'Necesitas 1 cada $days días';
  @override
  String challengeNeedPerDay(String amount) => 'Necesitas ~$amount por día';
  @override
  String challengeValue(double value) => _decimal((value * 10).round() / 10);
  @override
  String challengeProgressOf(double value, String goal) =>
      '${challengeValue(value)} de $goal';
  @override
  String challengeFinishedOn(DateTime day) =>
      'Reto finalizado el ${dayMonth(day)}';
  @override
  String challengeClosedOn(DateTime day) => 'Reto cerrado el ${dayMonth(day)}'; // propuesto
  @override
  String challengeUpcoming(DateTime day) =>
      'Empieza el ${dayMonth(day)}. Si te unes ya, cuenta desde ese día.'; // propuesto
  @override
  String challengeActivities({required bool running, required bool indoor}) =>
      running
      ? 'Running en ruta${indoor ? ' y banda' : ''}'
      : 'Ciclismo de ruta${indoor ? ' y rodillo' : ''}';
  @override
  String challengePoints({required bool hours, required bool meters}) =>
      'Cómo se dan los puntos: 1 punto por '
      '${hours ? 'hora' : (meters ? 'metro de desnivel' : 'kilómetro')}';
  @override
  String challengeSynced(int count) => count == 1
      ? 'Llegó 1 actividad nueva'
      : 'Llegaron $count actividades nuevas'; // propuesto
  @override
  String challengeMe(String name) => '$name (tú)';
  @override
  String challengeCelebrationBody(String challenge, String total) =>
      'Completaste «$challenge». Llevas $total.'; // propuesto
  @override
  String challengeShareTitle(String challenge) => 'Cumplí el reto «$challenge»'; // propuesto
  @override
  String challengeEnrolled(String club) => '$club ya está en el reto'; // propuesto

  // ── Eventos y salidas (Penpot · 12) ───────────────────────────────────
  @override
  String get eventsTitle => 'Eventos';
  @override
  String get communityEvents => 'Eventos'; // propuesto
  @override
  String get eventTitle => 'Evento'; // propuesto
  @override
  String get eventPastTitle => 'Eventos pasados';
  @override
  String get eventSeePast => 'Ver eventos pasados';
  @override
  String get eventTabs => 'Tus eventos o descubrir'; // propuesto
  @override
  String get eventMine => 'Mis eventos';
  @override
  String eventMineCount(int count) => 'Mis eventos · $count';
  @override
  String get eventDiscover => 'Descubrir';
  @override
  String get eventCreate => 'Crear evento';
  @override
  String get eventSearch => 'Buscar eventos…';
  @override
  String get eventFilters => 'Filtros de eventos'; // propuesto
  @override
  String get eventSport => 'Deporte';
  @override
  String get eventLocation => 'Ubicación';
  @override
  String get eventDateFilter => 'Fecha';
  @override
  String get eventSort => 'Ordenar';
  @override
  String get eventSortBy => 'Ordenar por';
  @override
  String get eventSoonest => 'Más próximo';
  @override
  String get eventPopular => 'Más inscritos';
  @override
  String get eventClearAll => 'Limpiar todo';
  @override
  String eventOptionCount(String label, int count) => '$label · $count';
  @override
  String eventDateRange(DateTime? from, DateTime? to) {
    String d(DateTime x) => '${x.day} ${_monthsShort[x.month - 1]}';
    if (from != null && to != null) return '${d(from)} – ${d(to)}';
    if (from != null) return 'Desde ${d(from)}'; // propuesto
    return 'Hasta ${d(to!)}'; // propuesto
  }

  @override
  String eventCountSorted(int count, String sort) =>
      '${count == 1 ? '1 evento' : '${_thousands(count)} eventos'} · $sort';
  @override
  String eventMonthHeader(DateTime month, int count) =>
      '${_cap(_months[month.month - 1])} ${month.year} · $count';
  @override
  String get eventFrom => 'Desde';
  @override
  String get eventTo => 'Hasta';
  @override
  String get eventDays30 => '30 días';
  @override
  String get eventMonths3 => '3 meses';
  @override
  String get eventMonths6 => '6 meses';
  @override
  String get eventSearchCity => 'Buscar ciudad…';
  @override
  String get eventNearMe => 'Cerca de mí'; // propuesto
  @override
  String get eventSportCycling => 'Ciclismo';
  @override
  String get eventSportRunning => 'Running';
  @override
  String get eventSportSwimming => 'Natación';
  @override
  String get eventSportMtb => 'MTB';
  @override
  String get eventLevelBeginner => 'Principiante';
  @override
  String get eventLevelIntermediate => 'Intermedio';
  @override
  String get eventLevelAdvanced => 'Avanzado';
  @override
  String eventDayTime(DateTime at) =>
      '${_clubDay(at)}${at.year == DateTime.now().year ? '' : ' ${at.year}'}'
      ' · ${coachTime(at)}';
  @override
  String eventRow(DateTime at, String place) =>
      '${eventDayTime(at)} · ${place.split(',').first}'; // propuesto
  @override
  String eventInDays(int days) => days == 1 ? 'Mañana' : 'En $days días'; // «Mañana» propuesto
  @override
  String get eventPlacePending => 'punto por confirmar';
  @override
  String eventKm(double km) => '${_decimal((km * 10).round() / 10)} km';
  @override
  String eventRegistered(int count) =>
      count == 1 ? '1 inscrito' : '${_thousands(count)} inscritos';
  @override
  String eventRegisteredOf(int count, int capacity) =>
      '${_thousands(count)} / ${_thousands(capacity)}';
  @override
  String get eventUnlimited => 'Cupos ilimitados';
  @override
  String eventMoney(int amount) => '\$ ${_thousands(amount)}';
  @override
  String get eventFree => 'Gratis';
  @override
  String get eventOfficial => 'OFICIAL';
  @override
  String get eventRegisteredBadge => 'Inscrito';
  @override
  String get eventRequestedBadge => 'Solicitud enviada'; // propuesto
  @override
  String eventWaitlistBadge(int position) => 'En espera · $position.º'; // propuesto
  @override
  String get eventFull => 'Cupo lleno';
  @override
  String get eventCancelled => 'Cancelado';
  @override
  String get eventFinished => 'Finalizado';
  @override
  String get eventLive => 'En curso';
  @override
  String get eventToday => 'Hoy';
  @override
  String get eventOrganizerBadge => 'Organizo'; // propuesto
  @override
  String get eventPrivate => 'Privado'; // propuesto
  @override
  String get eventProFree => 'Gratis por ser Pro';
  @override
  String get eventJoinShort => 'Inscribirme';
  @override
  String get eventSeePhotos => 'Ver fotos';
  @override
  String get eventEmpty => 'Aún no hay eventos'; // propuesto
  @override
  String get eventEmptyBody =>
      'Cuando haya salidas cerca de ti, las verás aquí.'; // propuesto
  @override
  String get eventEmptyFilters => 'Ningún evento coincide con estos filtros.';
  @override
  String get eventEmptyFiltersBody => 'Prueba con otras fechas o deportes.'; // propuesto
  @override
  String get eventEmptyMine => 'Aún no tienes eventos'; // propuesto
  @override
  String get eventEmptyMineBody => 'Inscríbete a una salida y aparecerá aquí.'; // propuesto
  @override
  String get eventEmptyPast => 'Aún no tienes eventos pasados'; // propuesto
  @override
  String get eventEmptyPastBody => 'Los eventos a los que vayas quedarán aquí.'; // propuesto
  @override
  String get eventDiscoverAction => 'Descubrir eventos'; // propuesto
  @override
  String get eventListError => 'No pudimos cargar los eventos'; // propuesto

  // Detalle (EVT-006, EVT-010).
  @override
  String get eventSections => 'Secciones del evento'; // propuesto
  @override
  String get eventInfo => 'Info';
  @override
  String get eventParticipants => 'Participantes';
  @override
  String eventOrganizedBy(String name) => 'Organiza: $name';
  @override
  String eventZoneTime(DateTime localStart, int offsetMinutes) {
    final sign = offsetMinutes < 0 ? '−' : '+';
    final abs = offsetMinutes.abs();
    final h = abs ~/ 60;
    final m = abs % 60;
    final zone =
        'UTC$sign$h${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
    return 'En el lugar: ${coachTime(localStart)} ($zone)'; // propuesto
  }

  @override
  String eventCancelledBecause(String reason) => 'Evento cancelado · $reason';
  @override
  String get eventCancelledNotice => 'Evento cancelado'; // propuesto
  @override
  String eventExternalNotice(String host) =>
      'La inscripción se hace en $host. Usa el correo de tu cuenta ELSA para '
      'que tu inscripción aparezca aquí.';
  @override
  String eventProDiscount(int percent) =>
      'Con ELSA Pro tienes $percent % de descuento';
  @override
  String get eventDistanceLabel => 'Distancia';
  @override
  String eventDistance(double km) => eventKm(km);
  @override
  String get eventDirections => 'Cómo llegar'; // propuesto
  @override
  String get eventRouteMap => 'Mapa de ruta';
  @override
  String get eventCost => 'Costo';
  @override
  String eventPriceWithPro(String price, String withPro) =>
      '$withPro con Pro (antes $price)'; // propuesto
  @override
  String get eventDeadline => 'Fecha límite';
  @override
  String eventDeadlineValue(DateTime at) =>
      '${_clubDay(at)}, ${coachTime(at)} ${at.hour < 12 ? 'a. m.' : 'p. m.'}';
  @override
  String get eventRules => 'Reglas';
  @override
  String eventAllies(String clubs) => 'Clubes aliados · $clubs';
  @override
  String eventSponsors(String names) => 'Patrocinan · $names'; // propuesto
  @override
  String eventWaitlistCount(int count) => count == 1
      ? '1 persona en lista de espera'
      : '$count personas en lista de espera'; // propuesto
  @override
  String eventWaitlistPosition(int position) =>
      'Estás en lista de espera: puesto $position. Si alguien cancela, te '
      'inscribimos y te avisamos.'; // propuesto
  @override
  String get eventConfirmAttendance => '¿Vas a ir?'; // propuesto
  @override
  String get eventGoing => 'Voy'; // propuesto
  @override
  String get eventNotGoing => 'No voy'; // propuesto
  @override
  String get eventAddCalendar => 'Agregar al calendario'; // propuesto
  @override
  String get eventRemindMe => 'Recordarme'; // propuesto
  @override
  String get eventTicketNotice =>
      'Tu entrada con QR está en Mis QRs. Muéstrala en la puerta.'; // propuesto
  @override
  String get eventSeeTickets => 'Ver mis QRs';
  @override
  String get eventShareActivity => 'Compartir'; // propuesto
  @override
  String get eventRecordActivity => 'Registrar como actividad'; // propuesto
  @override
  String get eventParticipantsPrivate => 'Solo los inscritos ven quién va.'; // propuesto
  @override
  String get eventNoParticipants => 'Aún no hay inscritos'; // propuesto
  @override
  String get eventNoParticipantsBody => 'Sé la primera persona en inscribirte.'; // propuesto
  @override
  String get eventParticipantsError => 'No pudimos cargar los participantes'; // propuesto
  @override
  String eventSpotsLeft(int count) =>
      count == 1 ? 'Queda 1 cupo' : 'Quedan ${_thousands(count)} cupos'; // propuesto
  @override
  String get eventLoadError => 'No pudimos cargar el evento'; // propuesto
  @override
  String get eventGone => 'Este evento ya no está disponible'; // propuesto
  @override
  String get eventGoneBody => 'Puede que lo hayan borrado o que sea privado.'; // propuesto
  @override
  String get eventEdit => 'Editar evento'; // propuesto
  @override
  String get eventManage => 'Gestionar'; // propuesto
  @override
  String get eventCancelAction => 'Cancelar evento'; // propuesto
  @override
  String get eventShare => 'Compartir';
  @override
  String eventShareTitle(String name) => 'Voy a $name'; // propuesto
  @override
  String eventShareDoneTitle(String name) => 'Fui a $name'; // propuesto
  @override
  String get eventShareFeed => 'Publicar en el feed'; // propuesto
  @override
  String get eventCopyLink => 'Copiar enlace'; // propuesto
  @override
  String get eventShareOutside => 'Compartir fuera de ELSA'; // propuesto
  @override
  String get eventLinkCopied => 'Enlace copiado'; // propuesto

  // Acciones del detalle.
  @override
  String get eventJoin => 'Inscribirme';
  @override
  String get eventJoinFree => 'Inscribirme gratis';
  @override
  String eventPay(String price) => 'Pagar evento · $price';
  @override
  String get eventJoinExternal => 'Inscribirme en la web'; // propuesto
  @override
  String get eventRequestJoin => 'Solicitar unirme'; // propuesto
  @override
  String get eventRequestSent => 'Solicitud enviada'; // propuesto
  @override
  String get eventJoinWaitlist => 'Unirme a la lista de espera'; // propuesto
  @override
  String get eventJoinWaitlistButton => 'Unirme a la lista de espera'; // propuesto
  @override
  String get eventFullButton => 'Cupo lleno';
  @override
  String get eventWriteOrganizer => 'Escribir al organizador'; // propuesto
  @override
  String get eventRegistrationClosed => 'Inscripciones cerradas'; // propuesto
  @override
  String get eventCancelledButton => 'Evento cancelado'; // propuesto
  @override
  String get eventStarted => 'El evento ya empezó'; // propuesto
  @override
  String get eventLeave => 'Cancelar inscripción';
  @override
  String get eventLeaveWaitlist => 'Salir de la lista de espera'; // propuesto
  @override
  String get eventLeaveTitle => '¿Cancelar inscripción?';
  @override
  String get eventLeaveWaitlistTitle => '¿Salir de la lista de espera?'; // propuesto
  @override
  String get eventConfirm => 'Confirmar';
  @override
  String get eventValidateEntries => 'Validar entradas';
  @override
  String get eventCancelTitle => '¿Cancelar el evento?'; // propuesto
  @override
  String get eventCancelBody =>
      'Avisaremos a los inscritos. Esta acción no se puede deshacer.'; // propuesto
  @override
  String get eventCancelReason => 'Motivo'; // propuesto
  @override
  String get eventCancelReasonHint => 'Ej: Por lluvia fuerte en la vía'; // propuesto
  @override
  String get eventCancelConfirm => 'Cancelar evento'; // propuesto
  @override
  String get eventKeep => 'Mantener'; // propuesto
  @override
  String eventRemoveTitle(String name) => '¿Quitar a $name?'; // propuesto
  @override
  String get eventRemoveBody => 'Dejará de estar inscrito y le avisaremos.'; // propuesto
  @override
  String get eventRemoveConfirm => 'Quitar'; // propuesto

  // Avisos.
  @override
  String get eventJoined => 'Listo, ya estás inscrito'; // propuesto
  @override
  String get eventWaitlisted => 'Quedaste en la lista de espera'; // propuesto
  @override
  String get eventRequested => 'Le enviamos tu solicitud al organizador'; // propuesto
  @override
  String get eventLeftToast => 'Cancelaste tu inscripción'; // propuesto
  @override
  String get eventCancelledToast => 'Cancelaste el evento'; // propuesto
  @override
  String get eventAttendeeRegistered => 'Asistente inscrito'; // propuesto
  @override
  String get eventAttendeeRemoved => 'Quitaste al asistente'; // propuesto
  @override
  String get eventActivityRecorded =>
      'Registramos la actividad y suma a tus retos'; // propuesto
  @override
  String get eventCalendarAdded => 'Lo agregamos a tu calendario'; // propuesto
  @override
  String get eventReminderSet => 'Te lo recordaremos'; // propuesto
  @override
  String get eventOffline =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.'; // propuesto
  @override
  String get eventFullToast =>
      'Se llenó el cupo. Puedes unirte a la lista de espera.'; // propuesto
  @override
  String get eventClosedToast => 'Las inscripciones ya cerraron'; // propuesto
  @override
  String get eventForbidden => 'No tienes permiso para hacer esto'; // propuesto
  @override
  String get eventMissingData =>
      'Completa tus datos para inscribirte a un evento oficial.'; // propuesto
  @override
  String get eventInvalidAttendee =>
      'Revisa el correo o el nombre del asistente.'; // propuesto
  @override
  String get eventActionFailed => 'No pudimos hacerlo. Inténtalo de nuevo.'; // propuesto
  @override
  String get eventPlanLimit =>
      'Con el plan Freemium puedes tener 1 evento propio activo.'; // propuesto
  @override
  String get eventSaveFailed => 'No pudimos guardar el evento'; // propuesto

  // Sorteo (EVT-032).
  @override
  String eventRaffleActive(DateTime closesAt) =>
      'Sorteo · cierra el ${eventDeadlineValue(closesAt)}'; // propuesto
  @override
  String get eventRaffleIn => 'Estás participando'; // propuesto
  @override
  String get eventRaffleInBody => 'Ya estás en el sorteo por estar inscrito.'; // propuesto
  @override
  String get eventRaffleOut => 'No participas en este sorteo'; // propuesto
  @override
  String get eventRaffleWomenOnly => 'Este sorteo es solo para mujeres.'; // propuesto
  @override
  String get eventRaffleJoinToEnter =>
      'Inscríbete al evento para entrar al sorteo.'; // propuesto
  @override
  String eventRafflePrize(String prize) => 'Premio: $prize'; // propuesto
  @override
  String eventRaffleChance(int participants, int percent) =>
      '${participants == 1 ? '1 participante' : '${_thousands(participants)} participantes'}'
      ' · $percent % de probabilidad'; // propuesto
  @override
  String get eventRaffleFinished => 'Sorteo realizado'; // propuesto
  @override
  String get eventRaffleDone => 'Realizado con acta'; // propuesto
  @override
  String get eventRaffleWinners => 'Ganadores'; // propuesto
  @override
  String eventRaffleWinner(int position, String name, String prize) =>
      '$position. $name · $prize'; // propuesto
  @override
  String eventRaffleSeed(String seed) => 'Semilla del acta: $seed'; // propuesto

  // Confirmar inscripción (EVT-011).
  @override
  String get eventConfirmData => 'Confirma tus datos';
  @override
  String get eventConfirmDataBody =>
      'Revisa que tus datos sigan al día antes de inscribirte.';
  @override
  String get eventDataDocument => 'Documento';
  @override
  String get eventDataBlood => 'Tipo de sangre';
  @override
  String get eventDataPhone => 'Número de contacto';
  @override
  String get eventDataEmergency => 'Contacto de emergencia';
  @override
  String get eventDataMissing => 'Sin dato'; // propuesto
  @override
  String get eventContinue => 'Continuar';
  @override
  String get eventUpdateData => 'Actualizar datos';

  // Pago (EVT-008).
  @override
  String get eventPayTitle => 'Pago del evento';
  @override
  String get eventPayChecking => 'Revisando tu pago';
  @override
  String get eventPayCheckingBody =>
      'Un momento, estamos consultando el estado con Wompi.';
  @override
  String get eventPayApproved => '¡Pago aprobado!';
  @override
  String get eventPayApprovedBody =>
      'Ya estás inscrito y en el chat del evento. Te enviamos la confirmación '
      'por correo.';
  @override
  String get eventPayProcessing => 'Tu pago está en proceso';
  @override
  String get eventPayProcessingBody =>
      'Wompi aún no lo confirma. Te inscribimos apenas se apruebe; puedes '
      'cerrar esta ventana.';
  @override
  String get eventPayIncomplete => 'Completa tu pago';
  @override
  String get eventPayIncompleteBody =>
      'Tu cupo está reservado por unos minutos. Si cerraste la pasarela sin '
      'pagar, puedes abrirla de nuevo.';
  @override
  String get eventPayReopen => 'Abrir el pago de nuevo';
  @override
  String get eventPayDeclined => 'El pago no fue aprobado';
  @override
  String get eventPayDeclinedBody =>
      'No se hizo ningún cobro. Puedes intentarlo de nuevo con otro medio de '
      'pago.';
  @override
  String get eventPayRetry => 'Intentar de nuevo';

  // Crear y editar (EVT-004, EVT-005).
  @override
  String get eventSteps => 'Pasos para crear el evento'; // propuesto
  @override
  String eventStep(int step, int total) => 'Paso $step de $total';
  @override
  String get eventStepData => 'Datos';
  @override
  String get eventStepSponsors => 'Patrocinio';
  @override
  String get eventStepInvite => 'Invitar';
  @override
  String get eventName => 'Nombre del evento';
  @override
  String get eventNameHint => 'Ej: Subida a La Calera';
  @override
  String get eventLevel => 'Nivel';
  @override
  String get eventDateLabel => 'Fecha';
  @override
  String get eventTimeLabel => 'Hora';
  @override
  String get eventPlace => 'Punto de salida';
  @override
  String get eventPlaceHint => 'Ej: Parque Simón Bolívar, Bogotá';
  @override
  String get eventDistanceHint => 'Ej: 42';
  @override
  String get eventCapacityField => 'Cupos máximos';
  @override
  String get eventDescriptionHint => 'Cuenta la ruta, el ritmo y qué llevar.'; // propuesto
  @override
  String get eventAddRule => 'Añadir regla...';
  @override
  String eventRemoveRule(String rule) => 'Quitar la regla «$rule»'; // propuesto
  @override
  String get eventRepeat => 'Repetir salida';
  @override
  String get eventRepeatWeeks => 'Cada semana, durante'; // propuesto
  @override
  String eventWeeks(int weeks) => weeks == 1 ? '1 semana' : '$weeks semanas'; // propuesto
  @override
  String eventRepeatSummary(int count, DateTime last) =>
      '${count == 1 ? 'Se crea 1 salida' : 'Se crean $count salidas'}, '
      'la última el ${_clubDay(last)}'; // propuesto
  @override
  String get eventAddPhotos => 'Agregar fotos';
  @override
  String get eventAlliesLabel => 'Clubes aliados';
  @override
  String get eventElsaRole =>
      'Como staff de ELSA puedes cobrar el evento, dar descuento Pro y pedir '
      'entrada con QR.'; // propuesto
  @override
  String get eventPrice => 'Precio del evento (COP)';
  @override
  String get eventPriceHint => 'Dejar vacío o 0 si el evento es gratis';
  @override
  String get eventProDiscountLabel => 'Descuento Pro (%)';
  @override
  String get eventProDiscountHint => '100 = gratis';
  @override
  String get eventExternalLink => 'Enlace de inscripción externo';
  @override
  String get eventQrEntry => 'Entrada con QR';
  @override
  String get eventParticipantsOnly => 'Inscritos solo para inscritos';
  @override
  String get eventSponsorsTitle => 'Patrocinadores (máx. 5)';
  @override
  String get eventSponsorsHint => 'PNG transparente, ~400x400 px.';
  @override
  String get eventSponsorName => 'Nombre del patrocinador'; // propuesto
  @override
  String get eventSponsorNameHint => 'Ej: Café Andino'; // propuesto
  @override
  String get eventAddSponsor => 'Agregar patrocinador';
  @override
  String get eventRemoveSponsor => 'Eliminar';
  @override
  String eventSponsorFormats(int mb) => 'JPG, PNG o WEBP de hasta $mb MB'; // propuesto
  @override
  String get eventImageFormat => 'Formato no permitido (usa JPG, PNG o WEBP)';
  @override
  String get eventImageSize => 'La imagen supera 2 MB';
  @override
  String get eventInviteTitle => 'Invitar seguidores';
  @override
  String eventInviteBody(String name) =>
      'Selecciona a los deportistas que quieres invitar a tu evento "$name"';
  @override
  String get eventSearchAthlete => 'Buscar deportista...';
  @override
  String get eventNoAthletes => 'No encontramos deportistas'; // propuesto
  @override
  String eventInviteCount(int count) => 'INVITAR ($count)';
  @override
  String get eventSkip => 'OMITIR';
  @override
  String get eventNext => 'Siguiente';
  @override
  String get eventCreated => 'Evento creado'; // propuesto
  @override
  String get eventSaved => 'Cambios guardados'; // propuesto
  @override
  String get eventInviteFailed =>
      'El evento quedó creado, pero no pudimos enviar las invitaciones.'; // propuesto
  @override
  String get eventTooLong => 'Es demasiado largo'; // propuesto
  @override
  String get eventInvalidDate => 'Usa el formato DD/MM/AAAA'; // propuesto
  @override
  String get eventInvalidTime => 'Usa el formato HH:MM'; // propuesto
  @override
  String get eventPastDate => 'Elige una fecha y hora futuras'; // propuesto
  @override
  String get eventInvalidNumber => 'Escribe un número válido'; // propuesto
  @override
  String get eventTooMany => 'Llegaste al máximo'; // propuesto
  @override
  String get eventInvalidUrl => 'Escribe un enlace que empiece por https://'; // propuesto
  @override
  String get eventInvalidEmail => 'Escribe un correo válido'; // propuesto

  // Gestión: pagos, inscribir asistente y recordatorios (EVT-014 a 016).
  @override
  String get eventPayments => 'Pagos';
  @override
  String eventPaymentsSummary(
    int approved,
    String total,
    int pending,
    int review,
  ) =>
      '${approved == 1 ? '1 aprobado' : '$approved aprobados'} · $total · '
      '${pending == 1 ? '1 pendiente' : '$pending pendientes'} · '
      '$review en revisión';
  @override
  String get eventCheckWompi => 'Consultar en Wompi';
  @override
  String get eventPaymentsError => 'No pudimos cargar los pagos'; // propuesto
  @override
  String get eventPaymentApproved => 'Aprobado';
  @override
  String get eventPaymentPending => 'Pendiente';
  @override
  String get eventPaymentExpired => 'Vencido';
  @override
  String get eventPaymentReview => 'En revisión';
  @override
  String eventRegisteredBy(String name) => 'Registró: $name';
  @override
  String eventProDiscountAmount(String amount) => 'Descuento Pro: $amount';
  @override
  String get eventRegisterAttendee => 'Inscribir asistente';
  @override
  String get eventRegisterAttendeeBody =>
      'Para quien pagó en efectivo o tiene cortesía. Si no tiene cuenta en '
      'ELSA, escribe su correo. Queda registrado quién lo inscribió.';
  @override
  String get eventAttendeeContact => 'Correo'; // propuesto
  @override
  String get eventAttendeeContactHint => 'Busca por nombre o escribe un correo';
  @override
  String eventRegisterWithEmail(String email) =>
      'Inscribir con el correo $email';
  @override
  String get eventAttendeeName => 'Nombre (opcional)';
  @override
  String get eventAttendeeMethod => 'Método';
  @override
  String get eventPaidCash => 'Pagó en efectivo';
  @override
  String get eventCourtesy => 'Cortesía';
  @override
  String get eventRegisterAction => 'Inscribir';
  @override
  String get eventReminders => 'Recordatorios';
  @override
  String eventReminderStats(int sent, int openedPercent, int failed) =>
      '${_thousands(sent)} enviados · Abiertos $openedPercent% · '
      'Fallidos $failed';
  @override
  String get eventRemindersError => 'No pudimos cargar los recordatorios'; // propuesto
  @override
  String eventDoorOpensAt(DateTime at) =>
      'Validar entradas se abre a las ${coachTime(at)}'; // propuesto

  // Validar entradas (EVT-022, EVT-026).
  @override
  String get eventStaff => 'Staff';
  @override
  String get eventPickDoor => 'Elige el evento cuyas entradas vas a validar.';
  @override
  String get eventNoDoorEvents => 'Hoy no hay eventos por validar'; // propuesto
  @override
  String get eventNoDoorEventsBody =>
      'Aquí aparecen los eventos con entrada QR desde 2 horas antes.'; // propuesto
  @override
  String get eventDoorHint => 'Lee los QR de las entradas en la puerta.';
  @override
  String get eventDoorOffline => 'Sin señal: validando con la lista guardada';
  @override
  String get eventDoorError => 'No pudimos cargar la lista'; // propuesto
  @override
  String eventCheckedIn(int done, int total) => 'Ingresaron $done de $total';
  @override
  String get eventAimCamera => 'Apunta la cámara al QR de la entrada.';
  @override
  String get eventScan => 'Leer QR'; // propuesto
  @override
  String get eventScanUnavailable =>
      'La cámara llegará muy pronto. Busca por documento o correo.'; // propuesto
  @override
  String get eventNoQr => 'Sin QR';
  @override
  String get eventSearchDoor => 'Buscar por documento o correo';
  @override
  String get eventManualCheckIn => 'Marcar ingreso manual';
  @override
  String eventEnteredShort(DateTime at) => 'Entró ${coachTime(at)}';
  @override
  String get eventCheckValid => 'VÁLIDO';
  @override
  String get eventCheckUsed => 'YA USADO';
  @override
  String get eventCheckInvalid => 'NO VÁLIDO';
  @override
  String get eventCheckNotFound => 'NO ENCONTRADA';
  @override
  String get eventCheckNoQr => 'SIN QR';
  @override
  String get eventCheckInvalidBody => 'Canceló su inscripción';
  @override
  String get eventCheckNotFoundBody =>
      'Este QR no es una entrada de este evento.';
  @override
  String get eventCheckNoQrBody => 'Este evento no usa entrada con QR.';
  @override
  String eventEntryAt(DateTime at) =>
      'Entrada registrada a las ${coachTime(at)}';
  @override
  String eventEnteredAt(DateTime at) => 'Entró a las ${coachTime(at)}';
  @override
  String eventValidatedBy(String name) => 'La validó $name';
  @override
  String eventDoor(String door) => 'Puerta: $door';
  @override
  String get eventReadNext => 'Leer la siguiente';

  // Mis QRs (EVT-024, EVT-025).
  @override
  String get eventTickets => 'Mis QRs';
  @override
  String eventTicketsCurrent(int count) => 'Vigentes ($count)';
  @override
  String get eventTicketsHistory => 'Historial';
  @override
  String get eventTicketsOffline =>
      'Sin conexión: tus entradas siguen disponibles para mostrar en la puerta.';
  @override
  String get eventTicketsError => 'No pudimos cargar tus entradas'; // propuesto
  @override
  String get eventNoTickets => 'Aún no tienes entradas'; // propuesto
  @override
  String get eventNoHistory => 'Aún no tienes entradas usadas'; // propuesto
  @override
  String get eventNoTicketsBody =>
      'Cuando te inscribas a un evento con QR, tu entrada aparecerá aquí.'; // propuesto
  @override
  String get eventTicketFree => 'Evento gratis';
  @override
  String get eventTicketOnline => 'Pago en línea';
  @override
  String get eventTicketCash => 'Pago en efectivo'; // propuesto
  @override
  String get eventTicketCourtesy => 'Cortesía'; // propuesto
  @override
  String get eventShowQr => 'Mostrar QR';
  @override
  String get eventTicketUsed => 'USADA';
  @override
  String get eventTicketVoid => 'ANULADA'; // propuesto
  @override
  String eventTicketUsedOn(DateTime at) =>
      'Usada el ${_clubDay(at)}, ${coachTime(at)} '
      '${at.hour < 12 ? 'a. m.' : 'p. m.'}';
  @override
  String get eventTicketCancelled => 'El evento se canceló';
  @override
  String get eventTicketTitle => 'QR de la entrada';
  @override
  String eventTicketQrLabel(String code) => 'Código QR de la entrada $code'; // propuesto
  @override
  String get eventPaymentPendingNotice => // propuesto
      'Tu pago está en proceso. Te inscribimos en cuanto se confirme.';
  @override
  String get eventPaymentFailedNotice => // propuesto
      'Tu pago no fue aprobado. Aún no estás inscrito; puedes intentarlo de nuevo.';
  @override
  String get eventShowAtDoor => 'Muéstralo en la puerta del evento.';

  // ── Pagos y suscripción ───────────────────────────────────────────────
  @override
  String get proName => 'ELSA Pro';
  @override
  String get proBadge => 'Pro';
  @override
  String get tierFreemium => 'Freemium';
  @override
  String get tierPro => 'Pro';
  @override
  String get wantPro => 'Quiero ser Pro';
  @override
  String get seeAllPro => 'Ver todo lo que incluye Pro';
  @override
  String proChipTrial(int days) =>
      days == 1 ? 'Pro · 1 día' : 'Pro · $days días';
  @override
  String proChipEnding(int days) =>
      days == 1 ? 'Pro · 1 día' : 'Pro · $days días';
  @override
  String get proChipPro => 'PRO';
  @override
  String proChipRenewing(int days) =>
      days == 1 ? 'Renueva en 1 día' : 'Renueva en $days días';
  @override
  String proWindowTrialTitle(int days) =>
      days == 1 ? 'Queda 1 día de Pro' : 'Quedan $days días de Pro';
  @override
  String get proWindowTrialBody =>
      'Durante tu prueba tienes todo esto. Cuando termine, sigues en Freemium.';
  @override
  String proWindowKeepTrial(int days) =>
      days == 1 ? 'Seguir con mi día' : 'Seguir con mis $days días';
  @override
  String proWindowEndingTitle(int days) =>
      days == 1 ? 'Tu Pro termina en 1 día' : 'Tu Pro termina en $days días';
  @override
  String get proWindowEndingBody =>
      'Cuando termine vuelves a Freemium. Renueva para seguir con todo esto.';
  @override
  String get proRenew => 'Renovar Pro';
  @override
  String proWindowRenewingTitle(int days) => days == 1
      ? 'Tu Pro se renueva en 1 día'
      : 'Tu Pro se renueva en $days días';
  @override
  String get proWindowRenewingBody =>
      'Se renueva solo con tu medio de pago: no tienes que hacer nada.';
  @override
  String proTrialEndingTitle(int days) =>
      days == 1 ? 'Te queda 1 día de Pro' : 'Te quedan $days días de Pro';
  @override
  String get proChoosePlan => 'Elige tu plan';
  @override
  String proContinuePrice(String price) => 'Continuar · $price';
  @override
  String proPricePerYear(String price) => '$price al año';
  @override
  String get proPendingPaymentNotice =>
      'Tu pago está en proceso. Cuando se confirme, se activa tu plan; lo '
      'verás en Mi plan.';
  @override
  String get proHeadline =>
      'Entrena hacia tu fecha con un coach que se ajusta a ti';
  @override
  String get proStatusFreemium => 'Estás en Freemium';
  @override
  String proStatusTrial(int days) =>
      days == 1 ? 'Te queda 1 día de Pro' : 'Te quedan $days días de Pro';
  @override
  String get proStatusPro => 'Eres Pro';
  @override
  String get proBenefitDate => 'Un plan hacia tu fecha';
  @override
  String get proBenefitAdaptive => 'Personalizado y que se ajusta';
  @override
  String get proBenefitCommunity => 'Acompañamiento y comunidad';
  @override
  String get proBenefitAccessible => 'Accesible';
  @override
  String get proBenefitAvailable => 'Disponible cuando lo necesitas';
  @override
  String get proCompareTitle => 'Freemium y Pro'; // propuesto
  @override
  String get proNutritionFreeNote => 'Durante 2 meses desde tu registro';
  @override
  String get proOffline =>
      'Sin conexión. Revisa tu internet e inténtalo de nuevo.'; // propuesto
  @override
  String get proRowTitleTrainingPlans => 'Planes de entreno';
  @override
  String get proRowTitleRacePlans => 'Planes de carrera';
  @override
  String get proRowTitleInstantFeedback => 'Feedback de tus entrenos';
  @override
  String get proRowTitleCoachMessages => 'Coach de entreno';
  @override
  String get proRowTitleMonthlyReport => 'Informe mensual de tu progreso';
  @override
  String get proRowTitleNutritionCoach => 'Coach de nutrición y bienestar';
  @override
  String get proRowTitleClubs => 'Clubes';
  @override
  String get proRowTitleRaces => 'Carreras';
  @override
  String get proRowTitleEvents => 'Eventos';
  @override
  String get proRowTitlePlanAdjustments => // propuesto
      'Mueve tus entrenos';
  @override
  String get proRowTitleSendToDevice => 'Envía tus entrenos al dispositivo';
  @override
  String get proRowTitleFullRanking => // propuesto
      'Ranking completo';
  @override
  String get proRowTitleProPricing => // propuesto
      'Precio Pro en eventos';
  @override
  String get proRowFreeTrainingPlans => 'Un plan a la vez.';
  @override
  String get proRowFreeRacePlans => 'No incluye.';
  @override
  String get proRowFreeInstantFeedback => 'Llega a las 6 horas de terminar.';
  @override
  String get proRowFreeCoachMessages => '1 mensaje al día.';
  @override
  String get proRowFreeMonthlyReport => 'No incluye.';
  @override
  String get proRowFreeNutritionCoach =>
      'Durante el periodo de tu 1er plan de entreno.';
  @override
  String get proRowFreeClubs => 'Hasta 5 clubes.';
  @override
  String get proRowFreeRaces => 'Solo 1 carrera.';
  @override
  String get proRowFreeEvents => 'Un evento activo a la vez.';
  @override
  String get proRowFreePlanAdjustments => // propuesto
      'Tu plan sigue igual.';
  @override
  String get proRowFreeSendToDevice => // propuesto
      'No incluye.';
  @override
  String get proRowFreeFullRanking => // propuesto
      'Los 10 primeros y tu posición.';
  @override
  String get proRowFreeProPricing => // propuesto
      'Precio normal.';
  @override
  String get proRowProTrainingPlans => 'Planes ilimitados.';
  @override
  String get proRowProRacePlans => 'Planes de carrera ilimitados.';
  @override
  String get proRowProInstantFeedback => 'Inmediato, apenas terminas.';
  @override
  String get proRowProCoachMessages => '15 mensajes al día.';
  @override
  String get proRowProMonthlyReport =>
      'Totales, comparación, análisis y recomendaciones del mes.';
  @override
  String get proRowProNutritionCoach => 'Abierto siempre para ti.';
  @override
  String get proRowProClubs => 'Clubes ilimitados.';
  @override
  String get proRowProRaces => 'Carreras ilimitadas.';
  @override
  String get proRowProEvents => 'Eventos ilimitados y a la vez.';
  @override
  String get proRowProPlanAdjustments => // propuesto
      'Mueves sesiones y el plan se reajusta.';
  @override
  String get proRowProSendToDevice => // propuesto
      'Envías rutas y sesiones a tu reloj.';
  @override
  String get proRowProFullRanking => // propuesto
      'Todo el ranking.';
  @override
  String get proRowProProPricing => // propuesto
      'Precio con descuento.';
  @override
  String get proFreeForAllTitle => 'Gratis para todos, siempre';
  @override
  List<String> get proFreeForAll => const [
    'Conectar tu reloj y sincronizar tus actividades',
    'Retos, clubes y rodadas de la comunidad',
    'Seguir a otros atletas',
    'Registrar tus comidas',
  ];
  @override
  String proFromPerMonth(String price) =>
      'Desde $price al mes con el plan anual';
  @override
  String get proWallTitleTrainingPlans => // propuesto
      'Más planes de entreno';
  @override
  String get proWallTitleRacePlans => // propuesto
      'Tu plan de carrera completo';
  @override
  String get proWallTitleInstantFeedback => // propuesto
      'Feedback al instante';
  @override
  String get proWallTitleCoachMessages => 'Habla más con tu coach';
  @override
  String get proWallTitleMonthlyReport => // propuesto
      'Tu informe del mes';
  @override
  String get proWallTitleNutritionCoach => // propuesto
      'Sigue con tu coach de nutrición';
  @override
  String get proWallTitleClubs => // propuesto
      'Únete a todos los clubes';
  @override
  String get proWallTitleRaces => // propuesto
      'Prepárate para más carreras';
  @override
  String get proWallTitleEvents => // propuesto
      'Crea más eventos';
  @override
  String get proWallTitlePlanAdjustments => // propuesto
      'Mueve tus entrenos';
  @override
  String get proWallTitleSendToDevice => 'Envía tus entrenos al dispositivo';
  @override
  String get proWallTitleFullRanking => // propuesto
      'Mira el ranking completo';
  @override
  String get proWallTitleProPricing => // propuesto
      'Precio Pro en eventos';
  @override
  String get proWallMessageTrainingPlans => // propuesto
      'En Freemium tienes un plan a la vez.';
  @override
  String get proWallMessageRacePlans => // propuesto
      'Con Pro tu plan de carrera incluye hidratación y nutrición.';
  @override
  String get proWallMessageInstantFeedback => // propuesto
      'Con Pro el feedback llega apenas terminas.';
  @override
  String get proWallMessageCoachMessages =>
      'Ya usaste tu mensaje de hoy. Con Pro tienes 15 al día.';
  @override
  String get proWallMessageMonthlyReport => // propuesto
      'Con Pro recibes totales, comparación, análisis y recomendaciones '
      'del mes.';
  @override
  String get proWallMessageNutritionCoach => // propuesto
      'Tu periodo de coach de nutrición terminó. Con Pro está abierto '
      'siempre.';
  @override
  String get proWallMessageClubs => // propuesto
      'En Freemium puedes estar en 5 clubes, contando las solicitudes '
      'pendientes.';
  @override
  String get proWallMessageRaces => // propuesto
      'En Freemium te preparas para una carrera a la vez.';
  @override
  String get proWallMessageEvents => // propuesto
      'En Freemium puedes tener 1 evento propio activo.';
  @override
  String get proWallMessagePlanAdjustments => // propuesto
      'Con Pro cambias de fecha cualquier entreno y el plan se reajusta '
      'según tu cumplimiento.';
  @override
  String get proWallMessageSendToDevice =>
      'Manda rutas y sesiones a tu Garmin, Wahoo o Karoo con Pro.';
  @override
  String get proWallMessageFullRanking => // propuesto
      'En Freemium ves los 10 primeros y tu posición.';
  @override
  String get proWallMessageProPricing => // propuesto
      'Con Pro pagas menos en los eventos con descuento.';
  @override
  String get proTrial14Title => 'Prueba Pro de 14 días';
  @override
  String get proTrial14Body =>
      'Empieza 14 días de Pro sin tarjeta. No pagas nada hoy.';
  @override
  String get proTrial14Start => 'Empezar 14 días gratis';
  @override
  String get proTrial14Started => 'Listo: tienes 14 días de Pro.'; // propuesto
  @override
  String get proUnlocked => 'Ya eres Pro: sigue donde ibas.'; // propuesto
  @override
  String get proCheckoutTitle => 'ELSA Pro';
  @override
  String proStep(int step, int total) => 'Paso $step de $total';
  @override
  String get proChooseHowTitle => 'Elige cómo continuar';
  @override
  String get proOptionSubscribe => 'Inscribir mi medio de pago';
  @override
  String get proOptionSubscribeBody =>
      'Elige tu plan; se renueva solo con medio de pago inscrito.';
  @override
  String get proOptionOneTime => 'Pagar un plan ahora';
  @override
  String get proOptionOneTimeBody =>
      'Elige tu plan y págalo ahora. Pago único: no se renueva solo.';
  @override
  String get proOptionExtend => 'Extender mi prueba';
  @override
  String get proOptionExtendBody =>
      'Extiende tu prueba hasta 14 días inscribiendo tu medio de pago.';
  @override
  String get proTrialDaysTitle => 'Días gratis';
  @override
  String proTrialDaysUsed(int used, int total) => 'Usaste $used de $total';
  @override
  String proTrialDaysLeft(int days) =>
      days == 1 ? 'Te queda 1 día gratis.' : 'Te quedan $days días gratis.';
  @override
  String get proChoosePlanTitle => 'Elige tu plan';
  @override
  String get planMonthly => 'Mensual';
  @override
  String get planQuarterly => 'Trimestral';
  @override
  String get planSemiannual => 'Semestral';
  @override
  String get planAnnual => 'Anual';
  @override
  String planEvery(int days) => 'cada $days días';
  @override
  String planPerMonth(String price) => 'equivale a $price/mes';
  @override
  String get unitMonth => 'mes';
  @override
  String get unitQuarter => 'trimestre'; // propuesto
  @override
  String get unitSemester => 'semestre'; // propuesto
  @override
  String get unitYear => 'año';
  @override
  String get proHaveCode => '¿Tienes un código de descuento?';
  @override
  String get proCodeLabel => 'CÓDIGO DE DESCUENTO';
  @override
  String get proApplyCode => 'Aplicar'; // propuesto
  @override
  String get proCodeInvalid => 'Código no válido, no se aplica descuento.';
  @override
  String proCodeApplied(String code) => 'Descuento $code';
  @override
  String get proRemoveCode => 'Quitar';
  @override
  String proPriceTodayWithCode(String price) => '$price hoy con tu código';
  @override
  String get proNoPaymentToday => 'No necesitas realizar un pago hoy';
  @override
  String get proNoPaymentTodayBody =>
      'Sin medio de pago, tu membresía no se renueva sola: termina con este '
      'ciclo. Puedes agregar uno cuando quieras.';
  @override
  String get proActivate => 'Activar membresía';
  @override
  String proContinueWithPrice(String price, String unit) =>
      'Continuar · $price / $unit';
  @override
  String get proCancelAnytime => 'Cancelas cuando quieras';
  @override
  String get proOneTimeNote => 'Pago único: no se renueva solo.';
  @override
  String get proChange => 'Cambiar';
  @override
  String get proUsdNotice =>
      'Pagarás en dólares (USD) en la página segura de Stripe.';
  @override
  String get proGoToPayment => 'Continuar al pago';
  @override
  String get proGatewayFailed =>
      'No pudimos abrir la pasarela de pago. Inténtalo en un momento.';
  @override
  List<String> get proLegal => const [
    // propuesto: textos legales de la suscripción; falta que los revise
    // legal (y los que pidan App Store y Google Play si se vende en ellas).
    'El cobro se hace a tu medio de pago al confirmar la compra.', // propuesto
    'Con medio inscrito, la membresía se renueva sola al final de cada '
        'ciclo por el mismo valor, salvo que canceles la renovación en Mi '
        'plan antes del cobro.', // propuesto
    'Si cancelas, conservas Pro hasta el final del periodo pagado; no hay '
        'reembolsos por días sin usar.', // propuesto
  ];
  @override
  String get proMethodTitle => '¿Con qué pagas?';
  @override
  String get proMethodCard => 'Tarjeta';
  @override
  String get proMethodNequi => 'Nequi';
  @override
  String get proNequiNumber => 'NÚMERO DE NEQUI';
  @override
  String get proNequiHint => 'Diez dígitos, empieza por 3.';
  @override
  String get proNequiInvalid =>
      'Escribe los diez dígitos de tu Nequi; empieza por 3.'; // propuesto
  @override
  String get proAcceptPrefix => 'He leido y acepto:';
  @override
  String get proRegulation => 'reglamento';
  @override
  String get proDataPolicy => 'autorización de datos personales';
  @override
  String get proProcessedBy => 'Procesado por';
  @override
  String get proSendToNequi => 'Enviar solicitud a Nequi';
  @override
  String get proCardNumber => 'NÚMERO DE LA TARJETA';
  @override
  String get proCardHolder => 'NOMBRE COMO APARECE EN LA TARJETA';
  @override
  String get proCardExpiry => 'FECHA DE VENCIMIENTO';
  @override
  String get proCardExpiryHint => 'MM/AA';
  @override
  String get proCardCvc => 'CÓDIGO DE SEGURIDAD CVC';
  @override
  String get proCardInvalid => 'Revisa el número de la tarjeta.'; // propuesto
  @override
  String get proCardExpiryInvalid =>
      'Revisa la fecha: MM/AA y que no haya pasado.'; // propuesto
  @override
  String get proCardCvcInvalid => 'Son los 3 o 4 dígitos del respaldo.'; // propuesto
  @override
  String get proRequired => 'Este dato es obligatorio.'; // propuesto
  @override
  String get proCardNotice =>
      'Tus datos van directo a la pasarela; ELSA nunca ve el número de tu '
      'tarjeta.';
  @override
  String get proRegisterCard => 'Registrar la tarjeta';
  @override
  String get proContractsError =>
      'No pudimos cargar los contratos. Sin ellos no podemos registrar tu '
      'medio de pago.';
  @override
  String get proNequiWaitTitle => 'Apruébalo en tu app de Nequi';
  @override
  String get proNequiWaitBody =>
      'Te enviamos una solicitud a Nequi. Ábrela, apruébala y vuelve aquí.';
  @override
  List<String> get proNequiSteps => const [
    'Abre la app de Nequi',
    'Toca la solicitud de ELSA',
    'Apruébala y vuelve a esta pantalla',
  ];
  @override
  String get proNequiApproved => 'Ya la aprobé';
  @override
  String get proUseOtherMethod => 'Usar otro medio';
  @override
  String get proNequiStillPending =>
      'Aún no vemos la aprobación. Revisa tu app de Nequi.'; // propuesto
  @override
  String get proReviewTitle => 'Revisa y paga';
  @override
  String get proSummaryPlan => 'Plan';
  @override
  String get proSummaryMethod => 'Medio de pago';
  @override
  String proSummaryMembership(String plan) => 'Membresía $plan';
  @override
  String get proSummaryToday => 'Se cobra hoy';
  @override
  String proRenewsFor(String price, int days) =>
      'Se renueva por $price cada $days días. Cancelas cuando quieras.';
  @override
  String proAuthorize(String plan, String method) =>
      'Autorizo a ELSA a cobrar automáticamente mi membresía '
      '$plan a $method en cada renovación, hasta que '
      'la cancele.';
  @override
  String proPay(String price) => 'Pagar $price';
  @override
  String get proSecurePayment => 'Pago seguro con';
  @override
  String get proExtendTitle => 'Extiende tu prueba';
  @override
  String get proExtendHeadlineGift => 'Obtén hasta 14 días de Pro';
  @override
  String get proExtendHeadlineExpired => 'Obtén 7 días de Pro desde hoy';
  @override
  String get proWhichPlan => '¿Con qué plan sigues?';
  @override
  String proExtendTerms(
    DateTime endsAt,
    DateTime chargeFrom,
    String price,
    String plan,
    String unit,
  ) =>
      'Tu prueba termina el ${dayMonth(endsAt)}. En sus últimas 24 horas, a '
      'partir del ${dayMonth(chargeFrom)}, te cobraremos $price (IVA '
      'incluido) por el plan Pro $plan, que se renueva cada $unit, salvo que canceles antes en Mi '
      'plan.';
  @override
  String get proWhichMethod => '¿Con qué medio?';
  @override
  String get proNoMethod => 'Agregar'; // propuesto
  @override
  String proExtendAccept(String price, String unit, String method) =>
      'Acepto: a partir del último día de tus días gratis, ELSA cobrará '
      '$price cada $unit con $method hasta que canceles. '
      'Si cancelas en Mi plan antes de ese cobro, conservas Pro hasta el fin '
      'de la prueba y no se te cobra nada.';
  @override
  String get proExtendAction => 'Extender mi prueba';
  @override
  String get proPriceChanged =>
      'El precio de ese plan cambió. Revisa el nuevo monto y vuelve a aceptar.';
  @override
  String get proResultActiveTitle => 'Listo, ya eres Pro';
  @override
  String get proResultActiveBody => 'Tu membresía quedó activa.';
  @override
  String proResultActiveOneTime(String plan) =>
      'Tu plan Pro $plan quedó activo desde hoy.';
  @override
  String get proResultQueuedTitle => 'Tu plan queda en cola';
  @override
  String get proResultQueuedBody =>
      'Empieza cuando terminen tus días de prueba o la membresía que tienes '
      'ahora. No pierdes ningún día.';
  @override
  String get proResultValidatingTitle => 'Validando tu pago';
  @override
  String proResultValidatingBody(String plan) =>
      'Estamos validando tu pago. Una vez confirmado, te activaremos el plan '
      'Pro $plan.';
  @override
  String get proResultDeclinedTitle => 'El cobro no se pudo completar';
  @override
  String get proResultDeclinedBody =>
      'El banco no autorizó el pago y no se te cobró nada. Puedes intentarlo '
      'con otro medio.';
  @override
  String get proResultFailedTitle => 'El pago no se completó';
  @override
  String get proResultFailedBody =>
      'No se te cobró nada. Puedes intentarlo de nuevo con el mismo plan y '
      'código.';
  @override
  String get proResultCancelledTitle => 'Cancelaste el pago'; // propuesto
  @override
  String get proResultCancelledBody =>
      'No se te cobró nada. Puedes intentarlo cuando quieras.'; // propuesto
  @override
  String get proResultMethodUpdated => 'Listo: actualizamos tu medio de pago.'; // propuesto
  @override
  String get proVerifying => 'Confirmando tu plan…'; // propuesto
  @override
  String get proTryOtherMethod => 'Probar con otro medio';
  @override
  String get proTryAgain => 'Intentar de nuevo';
  @override
  String get proBackHome => 'Volver al inicio';
  @override
  String get proSaveFailed =>
      'No pudimos completar la solicitud. Inténtalo de nuevo.'; // propuesto
  @override
  String get myPlanTitle => 'Mi plan';
  @override
  String get myPlanEntry => 'Mi plan'; // propuesto (fila en Perfil)
  @override
  String get myPlanYourPlan => 'Tu plan';
  @override
  String myPlanName(String? plan) => plan == null ? 'Pro' : 'Pro $plan';
  @override
  String get myPlanTrialName => 'Pro · prueba';
  @override
  String get myPlanNextCharge => 'Próximo cobro';
  @override
  String get myPlanMethod => 'Medio de pago';
  @override
  String get myPlanAutoRenew => 'Renovación automática';
  @override
  String get myPlanActive => 'Activa';
  @override
  String get myPlanInactive => 'Cancelada'; // propuesto
  @override
  String get myPlanUpdateMethod => 'Actualizar método de pago';
  @override
  String get myPlanChangePlan => 'Cambiar de plan';
  @override
  String get myPlanCancelRenewal => 'Cancelar la renovación';
  @override
  String myPlanCancelNote(DateTime until, bool trial) => trial
      ? 'Si cancelas, sigues en Pro hasta el ${longDate(until)} y no se te '
            'cobra nada.'
      : 'Si cancelas, sigues en Pro hasta el ${longDate(until)} y no se te '
            'cobra de nuevo.';
  @override
  String myPlanTrialExtended(DateTime until) =>
      'Listo: tu prueba sigue hasta el ${longDate(until)}.';
  @override
  String myPlanScheduled(String plan, DateTime from) =>
      'Tu cambio a Pro $plan aplica desde el '
      '${longDate(from)}.';
  @override
  String myPlanEnding(DateTime until) =>
      'Tu Pro termina el ${longDate(until)} y no se renueva.';
  @override
  String myPlanTrialLeft(int days) =>
      days == 1 ? 'Te queda 1 día' : 'Te quedan $days días';
  @override
  String myPlanTrialEnds(DateTime until) =>
      'Termina el ${longDate(until)}. Después sigues en Freemium, sin cobros.';
  @override
  String get myPlanFreemiumBody =>
      'Con Pro tu plan se reajusta según tu cumplimiento y hablas más con tu '
      'coach.';
  @override
  String myPlanQueuedPaid(DateTime ends, String next) =>
      'Tu Pro anual termina el ${longDate(ends)}. Ese día empieza tu Pro '
      '$next, ya pagado.';
  @override
  String myPlanQueuedGift(DateTime ends, DateTime until) =>
      'Tu Pro termina el ${longDate(ends)}. Ese día empiezan tus días de Pro '
      'de regalo, hasta el ${longDate(until)}.';
  @override
  String get myPlanChangeLater =>
      'Podrás cambiar de plan cuando empiece tu Pro mensual';
  @override
  String myPlanGrace(DateTime until) =>
      'No pudimos cobrar tu renovación. Sigues en Pro hasta el '
      '${longDate(until)}.';
  @override
  String get myPlanTrialNoMethod => 'No se pide en la prueba';
  @override
  String myPlanTrial14Note(DateTime until) =>
      'Tus días de prueba terminan el ${shortDate(until)}. Elige un plan '
      'para seguir con Pro.';
  @override
  String get myPlanEndsLabel => 'Termina';
  @override
  String get myPlanError => 'No pudimos cargar tu plan.'; // propuesto
  @override
  String get myPlanRedeem => 'Canjear un código';
  @override
  String get myPlanRestore => 'Restaurar suscripción';
  @override
  String get myPlanCancelled => 'Listo: cancelaste la renovación.'; // propuesto
  @override
  String get myPlanChanged => 'Listo: cambiaste el plan de tu próximo cobro.'; // propuesto
  @override
  String myPlanChangeBody(DateTime at) =>
      'Elige el plan de tu próximo cobro, el ${longDate(at)}. Hoy no se te '
      'cobra nada y tu plan actual sigue hasta esa fecha.';
  @override
  String get myPlanYourCurrent => 'Tu plan';
  @override
  String myPlanNextChargeLine(DateTime at, String price) =>
      'Próximo cobro: ${longDate(at)} · $price';
  @override
  String myPlanChangeTo(String plan) => 'Cambiar a Pro $plan';
  @override
  String get myPlanSamePlan => 'Ese ya es el plan de tu próximo cobro.';
  @override
  String get myPlanCancelTitle => '¿Cancelar la renovación?';
  @override
  String myPlanCancelMessage(DateTime until) =>
      'Sigues en Pro hasta el ${longDate(until)}. Después vuelves a Freemium '
      'y no se te cobra de nuevo.';
  @override
  String get myPlanKeepPro => 'No, seguir con Pro';
  @override
  String get myPlanYesCancel => 'Sí, cancelar';
  @override
  String get giftTitle => 'Canjear un código';
  @override
  String get giftCode => 'CÓDIGO';
  @override
  String get giftRedeem => 'Canjear';
  @override
  String get giftInvalid => 'Este código no existe o ya no está vigente.';
  @override
  String get giftUsed => 'Esta cuenta o este dispositivo ya usó un regalo.';
  @override
  String giftDone(DateTime until) =>
      'Listo: tienes Pro hasta el ${dayMonth(until)}.';
  @override
  String get restoreTitle => 'Restaurar suscripción';
  @override
  String get restoreHeadline => 'Recupera tu plan Pro';
  @override
  String get restoreBody =>
      'Si ya pagaste Pro en App Store o Google Play, recupéralo aquí.';
  @override
  String get restoreAction => 'Restaurar suscripción';
  @override
  String get restoreDone => 'Listo: recuperamos tu plan Pro.'; // propuesto
  @override
  String get restoreNothing =>
      'No encontramos compras de Pro en esta cuenta de la tienda.'; // propuesto
  @override
  String get restoreError =>
      'No pudimos conectar con la tienda. Inténtalo de nuevo.'; // propuesto

  /// «dom 13 dic».
  static String _clubDay(DateTime d) =>
      '${_weekdaysShort[d.weekday - 1]} ${d.day} ${_monthsShort[d.month - 1]}';

  // ── Club ELSA (Penpot · 18) ──
  @override
  String get proRowTitleClubBenefits => 'Club ELSA';
  @override
  String get proRowFreeClubBenefits => 'Canjes hasta \$ 20.000 por compra';
  @override
  String get proRowProClubBenefits => // propuesto
      'Beneficios de nivel y canjes hasta \$ 200.000';
  @override
  String get proWallTitleClubBenefits => // propuesto
      'Disfruta todo el Club ELSA';
  @override
  String get proWallMessageClubBenefits => // propuesto
      'Con Pro tienes los beneficios de tu nivel: descuentos en la tienda, salidas gratis y bonos de carrera.';
  @override
  String get navClub => 'Club ELSA';
  @override
  String get clubElsaTitle => 'Club ELSA';
  @override
  String get clubElsaSpendable => 'Puntos para gastar';
  @override
  String clubElsaPointsWord(int n) => n == 1 ? 'punto' : 'puntos';
  @override
  String clubElsaNumber(int n) => _thousands(n);
  @override
  String clubElsaPoints(int n) =>
      '${_thousands(n)} ${n == 1 ? 'punto' : 'puntos'}';
  @override
  String clubElsaSigned(int n) => n > 0 ? '+${_thousands(n)}' : _thousands(n);
  @override
  String clubElsaEquivalent(int money) => 'Equivalen a \$ ${_thousands(money)}';
  @override
  String clubElsaBrandSummary(int points) => // propuesto
      'Más ${_thousands(points)} en saldos de marca';
  @override
  String clubElsaLevel(int n) => 'Nivel $n';
  @override
  String clubElsaLevelPoints(int n) => '${_thousands(n)} puntos de nivel';
  @override
  String clubElsaMissingFor(int missing, int next) =>
      'Te faltan ${_thousands(missing)} ${missing == 1 ? 'punto' : 'puntos'} para el nivel $next.';
  @override
  String get clubElsaMaxLevel => // propuesto
      'Llegaste al nivel máximo del Club.';
  @override
  String get clubElsaMaxBadge => 'Máximo';
  @override
  String get clubElsaProBadge => 'Pro';
  @override
  String get clubElsaBenefitsOfYourLevel => 'Beneficios de tu nivel';
  @override
  String clubElsaBenefitsOfLevel(int n) => 'Beneficios del nivel $n';
  @override
  String clubElsaReachLevel(int n) => 'Cumple retos para llegar al nivel $n.';
  @override
  String get clubElsaOnlyPro => 'Solo para Pro';
  @override
  String get clubElsaFreemiumCap =>
      'Puedes canjear puntos hasta \$20.000 por compra.';
  @override
  String get clubElsaKnowPro => 'Conocer Pro';
  @override
  String clubElsaBenefitCoachChats(int n) => // propuesto
      'Hasta $n chats al mes con tu coach';
  @override
  String get clubElsaBenefitFreeRide => 'Una salida gratis cada 3 meses';
  @override
  String clubElsaBenefitDiscount(int pct) =>
      '$pct % de descuento en la tienda ELSA';
  @override
  String get clubElsaBenefitRedeem => 'Canjea tus puntos en la tienda';
  @override
  String clubElsaBenefitRaceBonus(int amount) =>
      'Bono de carrera de \$ ${_thousands(amount)} cada 6 meses';
  @override
  String get clubElsaBenefitWeeklyReport => 'Reporte semanal de tu avance';
  @override
  String get clubElsaNoBenefits => // propuesto
      'El nivel 1 aún no tiene beneficios.';
  @override
  String get clubElsaSeeHistory => 'Ver historial';
  @override
  String get clubElsaRanking => 'Ranking';
  @override
  String get clubElsaStore => 'Tienda';
  @override
  String get clubElsaLevelBenefits => 'Beneficios de nivel';
  @override
  String get clubElsaMissedPoints => 'Puntos que dejaste de ganar';
  @override
  String get clubElsaMyOrders => // propuesto
      'Mis pedidos';
  @override
  String get clubElsaInvite => // propuesto
      'Invita a tus amigos';
  @override
  String get clubElsaRaceBonus => 'Bono de carrera';
  @override
  String get clubElsaEmptyTitle => 'Aún no tienes puntos';
  @override
  String get clubElsaEmptyMessage => 'Cumple un reto para ganar los primeros.';
  @override
  String get clubElsaSeeChallenges => 'Ver retos';
  @override
  String get clubElsaErrorTitle => 'Algo salió mal';
  @override
  String get clubElsaErrorMessage => 'No pudimos cargar tu resumen del Club.';
  @override
  String get clubElsaStoreSoon => 'Próximamente a redimir en la tienda ELSA';
  @override
  String get clubElsaStoreSoonMessage =>
      'Mientras la tienda no esté activa no se puede canjear.';
  @override
  String clubElsaExpiringNotice(int points, int days) =>
      '${_thousands(points)} ${points == 1 ? 'punto vence' : 'puntos vencen'} ${_inDays(days)}. Úsalos en la tienda.';
  @override
  String get clubElsaGoToStore => 'Ir a la tienda';
  @override
  String clubElsaEarned(int n) => // propuesto
      '+${_thousands(n)} ${n == 1 ? 'punto' : 'puntos'} en el Club ELSA';
  @override
  String clubElsaLevelUp(int level) => // propuesto
      '¡Subiste al nivel $level del Club ELSA!';
  @override
  String clubElsaSummaryLine(int level, int points) => // propuesto
      'Nivel $level · ${_thousands(points)} ${points == 1 ? 'punto' : 'puntos'} para gastar';
  @override
  String get clubElsaSeeClub => // propuesto
      'Ver mi Club';
  @override
  String get clubElsaHistoryTitle => 'Historial de puntos';
  @override
  String get clubElsaTabHistory => 'Historial';
  @override
  String get clubElsaTabExpiring => 'Por vencer';
  @override
  String get clubElsaFilterAll => 'Todos';
  @override
  String get clubElsaFilterEarned => 'Ganados';
  @override
  String get clubElsaFilterRedeemed => 'Canjeados';
  @override
  String get clubElsaKindReturned => // propuesto
      'Devueltos';
  @override
  String get clubElsaKindAdjusted => // propuesto
      'Ajuste de ELSA';
  @override
  String get clubElsaKindExpired => // propuesto
      'Vencidos';
  @override
  String clubElsaMovementDetail(DateTime at, String kind) =>
      '${mediumDate(at)} · $kind';
  @override
  String clubElsaSpendableFooter(int n) =>
      'Saldo para gastar: ${_thousands(n)} ${n == 1 ? 'punto' : 'puntos'}';
  @override
  String get clubElsaLoadMore => 'Cargar más';
  @override
  String get clubElsaLoadMoreFailed => // propuesto
      'No pudimos cargar más.';
  @override
  String get clubElsaFefo => 'Se consume primero el lote que vence antes.';
  @override
  String clubElsaDaysLeft(int days) => days <= 0
      ? 'Vence hoy'
      : days == 1
      ? 'Falta 1 día'
      : 'Faltan $days días';
  @override
  String clubElsaExpiresOn(DateTime at) => 'Vence el ${mediumDate(at)}';
  @override
  String get clubElsaNoMovementsTitle => 'Sin movimientos';
  @override
  String get clubElsaNoMovementsMessage => // propuesto
      'Aquí verás los puntos que ganes y canjees.';
  @override
  String get clubElsaNoLotsTitle => 'No tienes puntos por vencer';
  @override
  String get clubElsaNoLotsMessage => // propuesto
      'Cuando ganes puntos verás aquí cuándo vence cada lote.';
  @override
  String get clubElsaOfflineTitle => 'Sin conexión';
  @override
  String get clubElsaOfflineMessage =>
      'Revisa tu conexión e inténtalo de nuevo.';
  @override
  String get clubElsaBrandBalances => 'Saldos por marca';
  @override
  String get clubElsaBrandNote => // propuesto
      'Los puntos de una marca solo se usan en sus productos y vencen a los 12 meses.';
  @override
  String get clubElsaNoBrandsTitle => // propuesto
      'No tienes saldos de marca';
  @override
  String get clubElsaNoBrandsMessage => // propuesto
      'Cumple retos de las marcas aliadas para ganarlos.';
  @override
  String get clubElsaRankingTitle => 'Ranking del Club';
  @override
  String get clubElsaYourPosition => 'Tu posición';
  @override
  String clubElsaPosition(int n) => 'Puesto $n';
  @override
  String clubElsaRankingValue(int points, int level) => // propuesto
      '${_thousands(points)} pts · Nivel $level';
  @override
  String get clubElsaRankingLimited => 'Con Pro ves el ranking completo';
  @override
  String get clubElsaRankingEmptyTitle => // propuesto
      'Aún no hay ranking';
  @override
  String get clubElsaRankingEmptyMessage =>
      '¡Puedes entrar al ranking del Club con tu primer reto!';
  @override
  String get clubElsaRankingNoMe => 'No pudimos cargar tu posición.';
  @override
  String get clubElsaRankingError => // propuesto
      'No pudimos cargar el ranking.';
  @override
  String clubElsaMonth(DateTime month) =>
      '${_cap(_months[month.month - 1])} ${month.year}';
  @override
  String clubElsaMissedTotal(int n) =>
      'Dejaste de ganar ${_thousands(n)} ${n == 1 ? 'punto' : 'puntos'}';
  @override
  String clubElsaMissedEarned(int n) => // propuesto
      'Ganaste ${_thousands(n)} ${n == 1 ? 'punto' : 'puntos'} con retos';
  @override
  String clubElsaMissedReached(DateTime? at) =>
      at == null ? 'Cumplido' : 'Cumplido el ${dayMonth(at)}';
  @override
  String clubElsaMissedKm(int done, int target) => '$done de $target km';
  @override
  String clubElsaMissedActivities(int done, int target) =>
      '$done de $target actividades';
  @override
  String clubElsaMissedPercent(int done, int target) => '$done % de $target %';
  @override
  String clubElsaMissedPending(DateTime month, DateTime ready) =>
      'Calculamos los puntos que dejaste de ganar al cierre de cada mes. Tu cálculo de ${_months[month.month - 1]} estará listo el ${dayMonth(ready)}.';
  @override
  String get clubElsaSeeMyHistory => 'Ver mi historial';
  @override
  String clubElsaSeeMonth(DateTime month) =>
      'Ver el cálculo de ${_months[month.month - 1]}';
  @override
  String get clubElsaMissedNone => // propuesto
      'Cumpliste todos los retos del mes.';
  @override
  String get clubElsaStatusActive => 'Activo';
  @override
  String get clubElsaStatusClaim => 'Reclamar';
  @override
  String get clubElsaStatusSoon => 'Pronto';
  @override
  String get clubElsaStatusSee => 'Ver';
  @override
  String get clubElsaStatusClaimed => // propuesto
      'Reclamada';
  @override
  String get clubElsaYourLevel => 'Tu nivel';
  @override
  String clubElsaFromPoints(int n) => // propuesto
      'Desde ${_thousands(n)} puntos de nivel';
  @override
  String get clubElsaFreeRideTitle => // propuesto
      'Tu salida gratis';
  @override
  String get clubElsaFreeRideMessage => // propuesto
      'Muestra este código al inscribirte en una salida ELSA.';
  @override
  String clubElsaAvailableUntil(DateTime at) => // propuesto
      'Disponible hasta el ${mediumDate(at)}';
  @override
  String clubElsaNextFreeRide(DateTime at) => // propuesto
      'La próxima estará disponible el ${mediumDate(at)}';
  @override
  String get clubElsaCopyCode => 'Copiar código';
  @override
  String get clubElsaCodeCopied => // propuesto
      'Código copiado';
  @override
  String clubElsaBonusIntro(int amount) =>
      'Elige la carrera para tu bono de \$ ${_thousands(amount)}.';
  @override
  String clubElsaBonusCost(int cost) => 'Cuesta ${_thousands(cost)} puntos';
  @override
  String clubElsaBonusRedeem(int cost) =>
      'Canjear por ${_thousands(cost)} puntos';
  @override
  String get clubElsaBonusConfirmTitle => '¿Canjear el bono?';
  @override
  String clubElsaBonusConfirmMessage(String race, int cost) => // propuesto
      'Usaremos ${_thousands(cost)} de tus puntos para el bono de $race. Una vez emitido, los puntos no se devuelven.';
  @override
  String get clubElsaConfirmRedeem => 'Sí, canjear';
  @override
  String get clubElsaBonusCode => 'Tu código';
  @override
  String clubElsaBonusFor(String race) => 'Bono para $race';
  @override
  String clubElsaValidUntil(DateTime at) => 'Válido hasta el ${mediumDate(at)}';
  @override
  String clubElsaNextBonus(DateTime at) => // propuesto
      'Puedes pedir otro bono desde el ${mediumDate(at)}';
  @override
  String get clubElsaBonusSoldOut => 'Se acabó el cupo de bonos de este mes';
  @override
  String clubElsaBonusSoldOutMessage(DateTime at) =>
      'Vuelve a intentarlo desde el ${mediumDate(at)}.';
  @override
  String get clubElsaBonusLocked => // propuesto
      'El bono de carrera llega con el nivel 3 y Pro.';
  @override
  String get clubElsaRaceDateLabel => // propuesto
      'Fecha';
  @override
  String get clubElsaTabInvite => 'Invitar';
  @override
  String get clubElsaTabMyReferrals => 'Mis referidos';
  @override
  String get clubElsaReferralCardTitle => 'Gana puntos con tus amigos';
  @override
  String get clubElsaReferralMessage =>
      'Tu amigo se registra con tu enlace y tú ganas puntos cuando paga su plan.';
  @override
  String get clubElsaPlanMonthly => 'Plan mensual';
  @override
  String get clubElsaPlanQuarterly => 'Plan trimestral';
  @override
  String get clubElsaPlanSemiannual => 'Plan semestral';
  @override
  String get clubElsaPlanAnnual => 'Plan anual';
  @override
  String get clubElsaShareLink => 'Compartir enlace';
  @override
  String get clubElsaCopy => // propuesto
      'Copiar';
  @override
  String get clubElsaLinkCopied => // propuesto
      'Enlace copiado';
  @override
  String clubElsaShareText(String link) => // propuesto
      'Entrena conmigo en ELSA 360: $link';
  @override
  String clubElsaReferralsSummary(int paid, int points) =>
      '${paid == 1 ? '1 amigo pagó' : '$paid amigos pagaron'} · +${_thousands(points)} puntos';
  @override
  String clubElsaRegisteredOn(DateTime at) => 'Se registró el ${dayMonth(at)}';
  @override
  String get clubElsaReferralPending => // propuesto
      'Aún no paga';
  @override
  String get clubElsaNoReferralsTitle => 'Aún no tienes referidos';
  @override
  String get clubElsaNoReferralsMessage =>
      'Comparte tu enlace y gana puntos cuando tus amigos paguen.';
  @override
  String get storeTitle => 'Tienda ELSA';
  @override
  String storePlanLine(bool pro, int level, int discount) => pro
      ? 'Tu plan: Pro, nivel $level. Descuento de nivel: $discount %'
      : 'Tu plan: Freemium, nivel $level.';
  @override
  String get storeAll => 'Todo';
  @override
  String get storeRides => 'Rodadas';
  @override
  String get storeRuns => 'Trotadas';
  @override
  String get storeExperiences => 'Experiencias';
  @override
  String get storeJersey => 'Jersey';
  @override
  String get storeAllies => // propuesto
      'Aliados';
  @override
  String storePayUpTo(int pct) => 'Puedes pagar hasta $pct % con tus puntos';
  @override
  String storeSeeCart(int count) =>
      count == 0 ? 'Ver mi carrito' : 'Ver mi carrito ($count)';
  @override
  String get storeSoldOut => // propuesto
      'Agotado';
  @override
  String get storeDisabledTitle => 'La tienda no está disponible';
  @override
  String get storeDisabledMessage =>
      'Próximamente podrás canjear tus puntos en la tienda ELSA.';
  @override
  String get storeEmpty => // propuesto
      'No hay productos en esta categoría.';
  @override
  String get storeError => // propuesto
      'No pudimos cargar la tienda.';
  @override
  String storePointsUpTo(int points) => // propuesto
      'Hasta ${_thousands(points)} puntos';
  @override
  String storeDiscount(int pct) => '-$pct %';
  @override
  String get storeListPrice => 'Precio de lista';
  @override
  String storeLevelDiscount(int pct) => 'Descuento de nivel ($pct %)';
  @override
  String get storeYourPrice => 'Tu precio';
  @override
  String storeCanPayWithPoints(int money, int pct, int points) =>
      'Con puntos puedes pagar hasta \$ ${_thousands(money)} ($pct %), o ${_thousands(points)} puntos.';
  @override
  String get storeSize => 'Talla';
  @override
  String get storeSizeRequired => // propuesto
      'Elige una talla.';
  @override
  String get storeShipping =>
      'Envío a todo el país. Devolución hasta 5 días después de recibirlo.';
  @override
  String get storeNoShipping => // propuesto
      'Te enviamos el cupo por correo: no tiene envío.';
  @override
  String get storeAddToCart => 'Agregar al carrito';
  @override
  String get storeAdded => // propuesto
      'Agregado al carrito';
  @override
  String get storeSeeCartShort => // propuesto
      'Ver carrito';
  @override
  String storeBrandPoints(String brand) => // propuesto
      'Puedes usar tus puntos de $brand en este producto.';
  @override
  String get storeProPrice => // propuesto
      'Con Pro pagas menos.';
  @override
  String get storeDescription => // propuesto
      'Descripción';
  @override
  String get cartTitle => 'Mi carrito';
  @override
  String get cartEmptyTitle => // propuesto
      'Tu carrito está vacío';
  @override
  String get cartEmptyMessage => // propuesto
      'Agrega productos de la tienda.';
  @override
  String get cartUsePoints => 'Usar mis puntos';
  @override
  String cartCap(int points) =>
      'Tope en esta compra: ${_thousands(points)} puntos';
  @override
  String get cartSubtotal => 'Subtotal';
  @override
  String get cartPointsUsed => 'Puntos usados';
  @override
  String get cartBrandPointsUsed => // propuesto
      'Puntos de marca';
  @override
  String get cartTotal => 'Total a pagar';
  @override
  String cartPay(int money) => 'Pagar \$ ${_thousands(money)}';
  @override
  String get cartRedeem => // propuesto
      'Canjear con mis puntos';
  @override
  String get cartRemove => // propuesto
      'Quitar';
  @override
  String get cartClear => // propuesto
      'Vaciar carrito';
  @override
  String get cartClearTitle => // propuesto
      '¿Vaciar el carrito?';
  @override
  String get cartClearMessage => // propuesto
      'Quitaremos todos los productos. Tus puntos no se tocan.';
  @override
  String get cartClearYes => // propuesto
      'Sí, vaciar';
  @override
  String cartLineDetail(String? size, int quantity) => // propuesto
      [if (size != null) 'Talla $size', 'Cantidad: $quantity'].join(' · ');
  @override
  String get cartBlockLevel => // propuesto
      'Llega al nivel 2 para usar tus puntos.';
  @override
  String get cartBlockMinimum =>
      'Necesitas al menos 1.000 puntos para canjear.';
  @override
  String get cartBlockStore => 'La tienda aún no permite canjear.';
  @override
  String get cartConfirmTitle => // propuesto
      'Confirmar compra';
  @override
  String cartConfirmMessage(int points, int money) => // propuesto
  points == 0
      ? 'Pagas \$ ${_thousands(money)} en Wompi.'
      : 'Reservamos ${_thousands(points)} puntos por 30 minutos y pagas \$ ${_thousands(money)} en Wompi. Si el pago no se aprueba, tus puntos vuelven a tu saldo.';
  @override
  String cartConfirmPointsOnly(int points) => // propuesto
      'Usaremos ${_thousands(points)} puntos. Si cancelas el pedido, vuelven a tu saldo.';
  @override
  String get cartConfirmYes => // propuesto
      'Ir a pagar';
  @override
  String get cartPriceChanged => // propuesto
      'El precio cambió. Revisa el total antes de pagar.';
  @override
  String get cartPaidTitle => // propuesto
      '¡Pedido confirmado!';
  @override
  String cartPaidMessage(String number) => // propuesto
      'Tu pedido $number está pagado. Te avisaremos cuando salga.';
  @override
  String get cartSeeOrder => // propuesto
      'Ver pedido';
  @override
  String get cartPendingTitle => 'Pago pendiente';
  @override
  String cartReserved(int points) => 'Puntos reservados: ${_thousands(points)}';
  @override
  String get cartPayOnWeb => 'Pagar en la web';
  @override
  String get cartReservedNote =>
      'Los puntos quedan reservados 30 minutos mientras terminas el pago.';
  @override
  String get cartRejected => // propuesto
      'El pago fue rechazado. Tus puntos volvieron a tu saldo.';
  @override
  String get ordersTitle => 'Mis pedidos';
  @override
  String get ordersEmptyTitle => // propuesto
      'Aún no tienes pedidos';
  @override
  String get ordersEmptyMessage => // propuesto
      'Lo que compres en la tienda aparecerá aquí.';
  @override
  String orderNumber(String number) => 'Pedido $number';
  @override
  String get orderAwaitingPayment => // propuesto
      'Por pagar';
  @override
  String get orderPaymentPending => 'Pago pendiente';
  @override
  String get orderPaymentRejected => 'Pago rechazado';
  @override
  String get orderPaid => 'Pagado';
  @override
  String get orderShipped => 'En camino';
  @override
  String get orderDelivered => 'Entregado';
  @override
  String get orderReturnRequested => // propuesto
      'Devolución solicitada';
  @override
  String get orderReturned => 'Devuelto';
  @override
  String get orderCancelled => // propuesto
      'Cancelado';
  @override
  String orderSummary(DateTime at, int money) => // propuesto
      '${mediumDate(at)} · \$ ${_thousands(money)}';
  @override
  String get orderTitle => 'Detalle del pedido';
  @override
  String get orderProducts => 'Productos';
  @override
  String get orderShipping => 'Envío';
  @override
  String orderTracking(String carrier, String tracking) =>
      '$carrier · guía $tracking';
  @override
  String orderEstimated(DateTime at) => 'Llega hacia el ${mediumDate(at)}';
  @override
  String get orderStepPaid => 'Pagado';
  @override
  String get orderStepShipped => 'Enviado';
  @override
  String get orderStepDelivered => 'Entregado';
  @override
  String orderReturnUntil(DateTime at) =>
      'Puedes pedir devolución hasta el ${mediumDate(at)}.';
  @override
  String get orderRequestReturn => 'Pedir devolución';
  @override
  String get orderCancel => // propuesto
      'Cancelar pedido';
  @override
  String get orderCancelTitle => // propuesto
      '¿Cancelar el pedido?';
  @override
  String orderCancelMessage(int points) => // propuesto
  points == 0
      ? 'El pedido se cancela y no se cobra nada.'
      : 'Los ${_thousands(points)} puntos reservados vuelven a tu saldo con su vencimiento.';
  @override
  String get orderCancelYes => // propuesto
      'Sí, cancelar';
  @override
  String get orderKeep => // propuesto
      'No, volver';
  @override
  String get orderCancelledDone => // propuesto
      'Pedido cancelado. Tus puntos volvieron a tu saldo.';
  @override
  String get orderPaidDone => // propuesto
      'Pago aprobado.';
  @override
  String get orderReturnSent => // propuesto
      'Enviamos tu solicitud de devolución.';
  @override
  String get orderNotFound => // propuesto
      'No encontramos este pedido.';
  @override
  String get returnSizeDoesNotFit => 'La talla no me queda';
  @override
  String get returnDefective => 'Llegó con defectos';
  @override
  String get returnOther => 'Otro motivo';
  @override
  String get returnIntro => 'Cuéntanos por qué lo devuelves.';
  @override
  String get returnDetail => // propuesto
      'Cuéntanos más';
  @override
  String get returnDetailPlaceholder => // propuesto
      'Escribe aquí';
  @override
  String get returnSend => 'Enviar solicitud';
  @override
  String get returnReasonRequired => // propuesto
      'Elige un motivo.';
  @override
  String get returnDetailRequired => // propuesto
      'Cuéntanos el motivo.';
  @override
  String get returnDetailTooLong => // propuesto
      'Máximo 280 caracteres.';
  @override
  String get returnConfirmTitle => // propuesto
      '¿Enviar la solicitud?';
  @override
  String returnConfirmMessage(int points) => // propuesto
  points == 0
      ? 'Si ELSA la aprueba, te devolvemos el dinero.'
      : 'Si ELSA la aprueba, te devolvemos el dinero y los ${_thousands(points)} puntos vuelven a tu saldo con su vencimiento original. Los que ya vencieron no vuelven.';
  @override
  String get returnConfirmYes => // propuesto
      'Sí, enviar';
  @override
  String get clubElsaNotEligible => // propuesto
      'Tu plan o tu nivel aún no lo permiten.';
  @override
  String get clubElsaInsufficient => // propuesto
      'No te alcanzan los puntos.';
  @override
  String get clubElsaStoreDisabled => // propuesto
      'La tienda aún no permite canjear.';
  @override
  String get clubElsaOutOfStock => // propuesto
      'Este producto se agotó.';
  @override
  String get clubElsaQuotaExhausted => // propuesto
      'Se acabó el cupo de este mes.';
  @override
  String get clubElsaAlreadyClaimed => // propuesto
      'Ya lo usaste en este periodo.';
  @override
  String get clubElsaReturnClosed => // propuesto
      'Ya pasó el plazo de devolución.';
  @override
  String get clubElsaGatewayFailed => // propuesto
      'No pudimos abrir el pago. Inténtalo de nuevo.';
  @override
  String get clubElsaSaveFailed => // propuesto
      'No pudimos guardar. Inténtalo de nuevo.';
  @override
  String get clubElsaLoadFailed => // propuesto
      'No pudimos cargar. Inténtalo de nuevo.';

  /// «en 7 días», «mañana», «hoy».
  static String _inDays(int days) => days <= 0
      ? 'hoy'
      : days == 1
      ? 'mañana'
      : 'en $days días';

  static String _signed(int v) => v >= 0 ? '+$v' : '$v';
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
