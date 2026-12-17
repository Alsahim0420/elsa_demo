import 'package:material_ui/material_ui.dart';

import '../../features/billing/presentation/pages/checkout_page.dart';
import '../../features/billing/presentation/pages/my_plan_page.dart';
import '../../features/billing/presentation/pages/pro_page.dart';
import '../../features/billing/presentation/pages/redeem_gift_page.dart';
import '../../features/billing/presentation/pages/restore_page.dart';
import '../../features/challenges/presentation/pages/challenge_form_page.dart';
import '../../features/challenges/presentation/pages/challenge_page.dart';
import '../../features/clubs/presentation/pages/club_benefit_page.dart';
import '../../features/clubs/presentation/pages/club_chat_page.dart';
import '../../features/clubs/presentation/pages/club_content_form_page.dart';
import '../../features/clubs/presentation/pages/club_form_page.dart';
import '../../features/clubs/presentation/pages/club_members_page.dart';
import '../../features/clubs/presentation/pages/club_page.dart';
import '../../features/clubs/presentation/pages/club_search_page.dart';
import '../../features/coach/presentation/pages/coach_chat_page.dart';
import '../../features/auth/domain/entities/auth_session.dart';
import '../../features/auth/presentation/pages/account_deactivated_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/auth/presentation/pages/verify_account_page.dart';
import '../../features/auth/presentation/widgets/auth_loading_view.dart';
import '../../features/design_system/design_system_page.dart';
import '../../features/events/presentation/pages/event_check_in_page.dart';
import '../../features/events/presentation/pages/event_form_page.dart';
import '../../features/events/presentation/pages/event_manage_page.dart';
import '../../features/events/presentation/pages/event_page.dart';
import '../../features/events/presentation/pages/events_page.dart';
import '../../features/events/presentation/pages/tickets_page.dart';
import '../../features/goals/presentation/pages/goal_detail_page.dart';
import '../../features/goals/presentation/pages/own_race_page.dart';
import '../../features/goals/presentation/pages/race_plan_entry_page.dart';
import '../../features/goals/presentation/pages/race_plan_page.dart';
import '../../features/goals/presentation/pages/race_plan_setup_page.dart';
import '../../features/goals/presentation/pages/session_detail_page.dart';
import '../../features/home/presentation/pages/home_shell_page.dart';
import '../../features/integrations/presentation/pages/devices_page.dart';
import '../../features/integrations/presentation/pages/health_permission_page.dart';
import '../../features/integrations/presentation/pages/oauth_return_page.dart';
import '../../features/live_tracking/presentation/pages/tracking_page.dart';
import '../../features/onboarding/domain/entities/onboarding_progress.dart';
import '../../features/onboarding/presentation/pages/device_connect_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/availability_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/nutrition_page.dart';
import '../../features/profile/presentation/pages/personal_data_page.dart';
import '../../features/profile/presentation/pages/preferences_page.dart';
import '../../features/profile/presentation/pages/privacy_page.dart';
import '../../features/profile/presentation/pages/zones_page.dart';
import 'app_redirect.dart';
import '../../features/social/presentation/pages/athlete_page.dart';
import '../../features/social/presentation/pages/compose_post_page.dart';
import '../../features/social/presentation/pages/discover_page.dart';
import '../../features/social/presentation/pages/post_detail_page.dart';
import '../../features/social/presentation/pages/post_visibility_page.dart';
import '../../features/club_elsa/presentation/pages/cart_page.dart';
import '../../features/club_elsa/presentation/pages/club_ranking_page.dart';
import '../../features/club_elsa/presentation/pages/level_benefits_page.dart';
import '../../features/club_elsa/presentation/pages/missed_points_page.dart';
import '../../features/club_elsa/presentation/pages/order_page.dart';
import '../../features/club_elsa/presentation/pages/orders_page.dart';
import '../../features/club_elsa/presentation/pages/points_history_page.dart';
import '../../features/club_elsa/presentation/pages/product_page.dart';
import '../../features/club_elsa/presentation/pages/race_bonus_page.dart';
import '../../features/club_elsa/presentation/pages/referrals_page.dart';
import '../../features/club_elsa/presentation/pages/store_page.dart';
import 'app_routes.dart';

/// Construye las rutas aplicando [appRedirect] también a la navegación
/// directa (p. ej. `pushNamed('/inicio')` sin sesión lleva a Entrada).
class AppRouter {
  AppRouter({
    required this.status,
    required this.onboarding,
    required this.onToggleTheme,
  });

  /// Estado actual de la sesión.
  final AuthStatus Function() status;

  /// Estado actual del onboarding.
  final OnboardingStage Function() onboarding;
  final VoidCallback onToggleTheme;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final requested = settings.name ?? AppRoutes.splash;
    final target = appRedirect(status(), onboarding(), requested) ?? requested;
    final args = target == requested ? settings.arguments : null;
    return MaterialPageRoute<void>(
      settings: RouteSettings(name: target, arguments: args),
      builder: (_) => _page(target, args),
    );
  }

  Widget _page(String name, Object? args) => switch (name) {
    AppRoutes.login => LoginPage(
      args: args is LoginArgs ? args : const LoginArgs(),
    ),
    AppRoutes.register => RegisterPage(
      args: args is RegisterArgs ? args : const RegisterArgs(),
    ),
    AppRoutes.verify => const VerifyAccountPage(),
    AppRoutes.resetPassword => ResetPasswordPage(
      args: args is ResetPasswordArgs ? args : const ResetPasswordArgs(),
    ),
    AppRoutes.deactivated => const AccountDeactivatedPage(),
    AppRoutes.onboardingEntry => const OnboardingPage(),
    AppRoutes.devices => const DeviceConnectPage(),
    AppRoutes.home => HomeShellPage(
      args: args is HomeArgs ? args : const HomeArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.designSystem => DesignSystemPage(onToggleTheme: onToggleTheme),
    AppRoutes.goal when args is GoalArgs => GoalDetailPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.racePlanEntry => RacePlanEntryPage(onToggleTheme: onToggleTheme),
    AppRoutes.ownRace => OwnRacePage(onToggleTheme: onToggleTheme),
    AppRoutes.racePlanSetup when args is RacePlanArgs => RacePlanSetupPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.racePlan when args is RacePlanArgs => RacePlanPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.session when args is SessionArgs => SessionDetailPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.integrations => DevicesPage(onToggleTheme: onToggleTheme),
    AppRoutes.oauthReturn when args is OAuthReturnArgs => OAuthReturnPage(
      args: args,
    ),
    AppRoutes.healthPermission => HealthPermissionPage(
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.shareLocation => TrackingPage(onToggleTheme: onToggleTheme),
    AppRoutes.oauthReturn => DevicesPage(onToggleTheme: onToggleTheme),
    AppRoutes.editProfile => EditProfilePage(onToggleTheme: onToggleTheme),
    AppRoutes.personalData => PersonalDataPage(onToggleTheme: onToggleTheme),
    AppRoutes.trainingZones => ZonesPage(
      args: args is ZonesArgs ? args : const ZonesArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.availability => AvailabilityPage(onToggleTheme: onToggleTheme),
    AppRoutes.nutrition => NutritionPage(onToggleTheme: onToggleTheme),
    AppRoutes.preferences => PreferencesPage(onToggleTheme: onToggleTheme),
    AppRoutes.privacy => PrivacyPage(onToggleTheme: onToggleTheme),
    AppRoutes.coachChat => CoachChatPage(
      args: args is CoachChatArgs ? args : const CoachChatArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.discover => DiscoverPage(onToggleTheme: onToggleTheme),
    AppRoutes.post when args is PostArgs => PostDetailPage(args: args),
    AppRoutes.athlete when args is AthleteArgs => AthletePage(args: args),
    AppRoutes.composePost => ComposePostPage(
      args: args is ComposePostArgs ? args : const ComposePostArgs(),
    ),
    AppRoutes.postVisibility when args is PostVisibilityArgs =>
      PostVisibilityPage(args: args),
    AppRoutes.clubSearch => ClubSearchPage(onToggleTheme: onToggleTheme),
    AppRoutes.club when args is ClubArgs => ClubPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.clubForm => ClubFormPage(
      args: args is ClubFormArgs ? args : const ClubFormArgs(),
    ),
    AppRoutes.clubMembers when args is ClubArgs => ClubMembersPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.clubChat when args is ClubArgs => ClubChatPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.clubBenefit when args is ClubArgs => ClubBenefitPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.clubBenefitCode when args is ClubBenefitCodeArgs =>
      ClubBenefitCodePage(args: args, onToggleTheme: onToggleTheme),
    AppRoutes.events => EventsPage(
      args: args is EventsArgs ? args : const EventsArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.pastEvents => PastEventsPage(onToggleTheme: onToggleTheme),
    AppRoutes.event when args is EventArgs => EventPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.eventForm => EventFormPage(
      args: args is EventFormArgs ? args : const EventFormArgs(),
    ),
    AppRoutes.eventManage when args is EventArgs => EventManagePage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.checkIn => EventCheckInPage(
      args: args is CheckInArgs ? args : const CheckInArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.tickets => TicketsPage(onToggleTheme: onToggleTheme),
    AppRoutes.ticket when args is TicketArgs => TicketPage(args: args),
    AppRoutes.clubContentForm when args is ClubContentFormArgs =>
      ClubContentFormPage(args: args),
    AppRoutes.challenge when args is ChallengeArgs => ChallengePage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.challengeForm when args is ChallengeFormArgs => ChallengeFormPage(
      args: args,
    ),
    AppRoutes.pro => ProPage(
      args: args is ProArgs ? args : const ProArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.checkout => CheckoutPage(
      args: args is CheckoutArgs ? args : const CheckoutArgs(),
    ),
    AppRoutes.myPlan => MyPlanPage(onToggleTheme: onToggleTheme),
    AppRoutes.redeemGift => const RedeemGiftPage(),
    AppRoutes.restorePurchases => const RestorePage(),
    AppRoutes.clubPoints => PointsHistoryPage(
      args: args is ClubPointsArgs ? args : const ClubPointsArgs(),
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.clubBrands => BrandBalancesPage(onToggleTheme: onToggleTheme),
    AppRoutes.clubRanking => ClubRankingPage(onToggleTheme: onToggleTheme),
    AppRoutes.clubMissedPoints => MissedPointsPage(
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.clubBenefits => LevelBenefitsPage(onToggleTheme: onToggleTheme),
    AppRoutes.clubRaceBonus => RaceBonusPage(onToggleTheme: onToggleTheme),
    AppRoutes.clubReferrals => ReferralsPage(onToggleTheme: onToggleTheme),
    AppRoutes.store => StorePage(onToggleTheme: onToggleTheme),
    AppRoutes.product when args is ProductArgs => ProductPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.cart => CartPage(onToggleTheme: onToggleTheme),
    AppRoutes.orders => OrdersPage(onToggleTheme: onToggleTheme),
    AppRoutes.order when args is OrderArgs => OrderPage(
      args: args,
      onToggleTheme: onToggleTheme,
    ),
    AppRoutes.orderReturn when args is OrderArgs => OrderReturnPage(args: args),
    // Sin argumentos (p. ej. enlace roto): a Inicio.
    AppRoutes.club ||
    AppRoutes.clubMembers ||
    AppRoutes.clubChat ||
    AppRoutes.clubBenefit ||
    AppRoutes.clubBenefitCode ||
    AppRoutes.event ||
    AppRoutes.eventManage ||
    AppRoutes.ticket ||
    AppRoutes.clubContentForm ||
    AppRoutes.challenge ||
    AppRoutes.challengeForm ||
    AppRoutes.post ||
    AppRoutes.athlete ||
    AppRoutes.postVisibility ||
    AppRoutes.goal ||
    AppRoutes.racePlanSetup ||
    AppRoutes.racePlan ||
    AppRoutes.session ||
    AppRoutes.product ||
    AppRoutes.order ||
    AppRoutes.orderReturn => HomeShellPage(onToggleTheme: onToggleTheme),
    _ => const AuthLoadingView(),
  };
}

/// Recuerda la ruta con nombre que está arriba (las hojas y diálogos no
/// cuentan), para decidir la redirección cuando cambia la sesión.
class CurrentRouteObserver extends NavigatorObserver {
  String? current;

  void _set(Route<dynamic>? route) {
    if (route is PageRoute) current = route.settings.name;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _set(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _set(previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute && route.settings.name == current) {
      _set(previousRoute);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _set(newRoute);
}
