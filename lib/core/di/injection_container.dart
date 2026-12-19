import '../domain/person_ref.dart';

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../network/access_token_provider.dart';
import '../network/api_client.dart';
import '../storage/secure_hive.dart';
import '../../features/auth/data/datasources/api/api_auth_remote_data_source.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/cognito/cognito_access_token_provider.dart';

import '../../features/auth/domain/usecases/get_my_referral_code.dart';
import '../../features/billing/domain/entities/pro_feature.dart';
import '../../features/club_elsa/data/datasources/club_elsa_remote_data_source.dart';
import '../../features/club_elsa/data/datasources/fake_club_elsa_remote_data_source.dart';
import '../../features/club_elsa/data/repositories/club_elsa_repository_impl.dart';
import '../../features/club_elsa/domain/repositories/club_elsa_repository.dart';
import '../../features/club_elsa/domain/usecases/club_elsa_usecases.dart';
import '../../features/club_elsa/presentation/bloc/cart/cart_bloc.dart';
import '../../features/club_elsa/presentation/bloc/club_balance/club_balance_bloc.dart';
import '../../features/club_elsa/presentation/bloc/club_ranking/club_ranking_bloc.dart';
import '../../features/club_elsa/presentation/bloc/level_benefits/level_benefits_bloc.dart';
import '../../features/club_elsa/presentation/bloc/missed_points/missed_points_bloc.dart';
import '../../features/club_elsa/presentation/bloc/order/order_bloc.dart';
import '../../features/club_elsa/presentation/bloc/orders/orders_bloc.dart';
import '../../features/club_elsa/presentation/bloc/points_history/points_history_bloc.dart';
import '../../features/club_elsa/presentation/bloc/product/product_bloc.dart';
import '../../features/club_elsa/presentation/bloc/race_bonus/race_bonus_bloc.dart';
import '../../features/club_elsa/presentation/bloc/referrals/referrals_bloc.dart';
import '../../features/club_elsa/presentation/bloc/store_catalog/store_catalog_bloc.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/datasources/cognito/cognito_auth_client.dart';
import '../../features/auth/data/datasources/cognito/cognito_social_auth_data_source.dart';
import '../../features/auth/data/datasources/cognito/cognito_token_storage.dart';
import '../../features/auth/data/datasources/fake_auth_remote_data_source.dart';
import '../../features/auth/data/datasources/fake_social_auth_data_source.dart';
import '../../features/auth/data/datasources/social_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/accept_terms.dart';
import '../../features/auth/domain/usecases/confirm_password_reset.dart';
import '../../features/auth/domain/usecases/deactivate_account.dart';
import '../../features/auth/domain/usecases/delete_account.dart';
import '../../features/auth/domain/usecases/get_available_providers.dart';
import '../../features/auth/domain/usecases/lookup_referral.dart';
import '../../features/auth/domain/usecases/reactivate_account.dart';
import '../../features/auth/domain/usecases/request_password_reset.dart';
import '../../features/auth/domain/usecases/resend_verification_code.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/domain/usecases/sign_in_with_email.dart';
import '../../features/auth/domain/usecases/sign_in_with_provider.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/auth/domain/usecases/verify_email.dart';
import '../../features/auth/domain/usecases/watch_session.dart';
import '../../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../../features/auth/presentation/bloc/login/login_bloc.dart';
import '../../features/auth/presentation/bloc/password_reset/password_reset_bloc.dart';
import '../../features/auth/presentation/bloc/register/register_bloc.dart';
import '../../features/auth/presentation/bloc/terms/terms_bloc.dart';
import '../../features/auth/presentation/bloc/verify_account/verify_account_bloc.dart';
import '../../features/billing/data/datasources/billing_data_sources.dart';
import '../../features/billing/data/datasources/fake_billing_data_sources.dart';
import '../../features/billing/data/repositories/billing_repository_impl.dart';
import '../../features/billing/domain/repositories/billing_repository.dart';
import '../../features/billing/domain/usecases/billing_usecases.dart';
import '../../features/billing/presentation/bloc/checkout/checkout_bloc.dart';
import '../../features/billing/presentation/bloc/entitlements/entitlements_bloc.dart';
import '../../features/billing/presentation/bloc/my_plan/my_plan_bloc.dart';
import '../../features/billing/presentation/bloc/redeem_gift/redeem_gift_bloc.dart';
import '../../features/billing/presentation/bloc/restore/restore_bloc.dart';
import '../../features/challenges/data/datasources/challenges_local_data_source.dart';
import '../../features/challenges/data/datasources/challenges_remote_data_source.dart';
import '../../features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import '../../features/challenges/data/repositories/challenges_repository_impl.dart';
import '../../features/challenges/domain/repositories/challenges_repository.dart';
import '../../features/challenges/domain/usecases/close_challenge.dart';
import '../../features/challenges/domain/usecases/enroll_club.dart';
import '../../features/challenges/domain/usecases/get_active_challenges.dart';
import '../../features/challenges/domain/usecases/get_challenge.dart';
import '../../features/challenges/domain/usecases/get_challenge_clubs.dart';
import '../../features/challenges/domain/usecases/get_challenge_ranking.dart';
import '../../features/challenges/domain/usecases/get_challenges.dart';
import '../../features/challenges/domain/usecases/get_club_challenges.dart';
import '../../features/challenges/domain/usecases/get_my_challenges.dart';
import '../../features/challenges/domain/usecases/join_challenge.dart';
import '../../features/challenges/domain/usecases/leave_challenge.dart';
import '../../features/challenges/domain/usecases/mark_celebrated.dart';
import '../../features/challenges/domain/usecases/record_activity.dart';
import '../../features/challenges/domain/usecases/save_challenge.dart';
import '../../features/challenges/domain/usecases/watch_challenges.dart';
import '../../features/challenges/presentation/bloc/challenge_actions/challenge_actions_bloc.dart';
import '../../features/challenges/presentation/bloc/challenge_detail/challenge_detail_bloc.dart';
import '../../features/challenges/presentation/bloc/challenge_form/challenge_form_bloc.dart';
import '../../features/challenges/presentation/bloc/challenge_list/challenge_list_bloc.dart';
import '../../features/challenges/presentation/bloc/challenge_progress/challenge_progress_bloc.dart';
import '../../features/challenges/presentation/bloc/challenge_ranking/challenge_ranking_bloc.dart';
import '../../features/clubs/data/datasources/club_media_source.dart';
import '../../features/clubs/data/datasources/clubs_remote_data_source.dart';
import '../../features/clubs/data/datasources/fake_clubs_remote_data_source.dart';
import '../../features/clubs/data/repositories/clubs_repository_impl.dart';
import '../../features/clubs/domain/repositories/club_content_repository.dart';
import '../../features/clubs/domain/repositories/clubs_repository.dart';
import '../../features/clubs/domain/usecases/answer_join_request.dart';
import '../../features/clubs/domain/usecases/cancel_join_request.dart';
import '../../features/clubs/domain/usecases/change_member_role.dart';
import '../../features/clubs/domain/usecases/create_club.dart';
import '../../features/clubs/domain/usecases/delete_club.dart';
import '../../features/clubs/domain/usecases/get_club.dart';
import '../../features/clubs/domain/usecases/get_club_highlights.dart';
import '../../features/clubs/domain/usecases/get_club_members.dart';
import '../../features/clubs/domain/usecases/get_club_messages.dart';
import '../../features/clubs/domain/usecases/get_club_participation.dart';
import '../../features/clubs/domain/usecases/get_join_requests.dart';
import '../../features/clubs/domain/usecases/get_my_clubs.dart';
import '../../features/clubs/domain/usecases/get_suggested_clubs.dart';
import '../../features/clubs/domain/usecases/invite_to_club.dart';
import '../../features/clubs/domain/usecases/join_club.dart';
import '../../features/clubs/domain/usecases/leave_club.dart';
import '../../features/clubs/domain/usecases/pick_club_logo.dart';
import '../../features/clubs/domain/usecases/pick_club_media.dart';
import '../../features/clubs/domain/usecases/publish_club_highlight.dart';
import '../../features/clubs/domain/usecases/remove_club_member.dart';
import '../../features/clubs/domain/usecases/search_clubs.dart';
import '../../features/clubs/domain/usecases/send_club_message.dart';
import '../../features/clubs/domain/usecases/update_club.dart';
import '../../features/clubs/domain/usecases/watch_clubs.dart';
import '../../features/clubs/presentation/bloc/club_actions/club_actions_bloc.dart';
import '../../features/clubs/presentation/bloc/club_benefit/club_benefit_bloc.dart';
import '../../features/clubs/presentation/bloc/club_chat/club_chat_bloc.dart';
import '../../features/clubs/presentation/bloc/club_content_form/club_content_form_bloc.dart';
import '../../features/clubs/presentation/bloc/club_detail/club_detail_bloc.dart';
import '../../features/clubs/presentation/bloc/club_form/club_form_bloc.dart';
import '../../features/clubs/presentation/bloc/club_members/club_members_bloc.dart';
import '../../features/clubs/presentation/bloc/club_search/club_search_bloc.dart';
import '../../features/clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import '../../features/coach/data/datasources/coach_remote_data_source.dart';
import '../../features/coach/data/datasources/fake_coach_remote_data_source.dart';
import '../../features/coach/data/repositories/coach_repository_impl.dart';
import '../../features/coach/domain/repositories/coach_repository.dart';
import '../../features/coach/domain/usecases/accept_plan_proposal.dart';
import '../../features/coach/domain/usecases/cancel_coach_reply.dart';
import '../../features/coach/domain/usecases/choose_coach_style.dart';
import '../../features/coach/domain/usecases/clear_coach_history.dart';
import '../../features/coach/domain/usecases/get_coach_team.dart';
import '../../features/coach/domain/usecases/open_conversation.dart';
import '../../features/coach/domain/usecases/read_coach_context.dart';
import '../../features/coach/domain/usecases/reject_plan_proposal.dart';
import '../../features/coach/domain/usecases/retry_coach_message.dart';
import '../../features/coach/domain/usecases/send_coach_message.dart';
import '../../features/coach/presentation/bloc/coach_chat/coach_chat_bloc.dart';
import '../../features/coach/presentation/bloc/coach_team/coach_team_bloc.dart';
import '../../features/events/data/datasources/events_local_data_source.dart';
import '../../features/events/data/datasources/events_remote_data_source.dart';
import '../../features/events/data/datasources/fake_events_remote_data_source.dart';
import '../../features/events/data/datasources/unavailable_event_device.dart';
import '../../features/events/data/repositories/events_repository_impl.dart';
import '../../features/events/domain/repositories/event_device.dart';
import '../../features/events/domain/repositories/events_repository.dart';
import '../../features/events/domain/usecases/cancel_event.dart';
import '../../features/events/domain/usecases/device_actions.dart';
import '../../features/events/domain/usecases/get_club_events.dart';
import '../../features/events/domain/usecases/get_event.dart';
import '../../features/events/domain/usecases/get_event_viewer.dart';
import '../../features/events/domain/usecases/get_events.dart';
import '../../features/events/domain/usecases/get_participants.dart';
import '../../features/events/domain/usecases/invite_to_event.dart';
import '../../features/events/domain/usecases/join_event.dart';
import '../../features/events/domain/usecases/leave_event.dart';
import '../../features/events/domain/usecases/manage_event.dart';
import '../../features/events/domain/usecases/pay_event.dart';
import '../../features/events/domain/usecases/record_event_activity.dart';
import '../../features/events/domain/usecases/save_event.dart';
import '../../features/events/domain/usecases/set_event_attendance.dart';
import '../../features/events/domain/usecases/tickets.dart';
import '../../features/events/domain/usecases/watch_events.dart';
import '../../features/events/presentation/bloc/event_actions/event_actions_bloc.dart';
import '../../features/events/presentation/bloc/event_check_in/event_check_in_bloc.dart';
import '../../features/events/presentation/bloc/event_detail/event_detail_bloc.dart';
import '../../features/events/presentation/bloc/event_form/event_form_bloc.dart';
import '../../features/events/presentation/bloc/event_manage/event_manage_bloc.dart';
import '../../features/events/presentation/bloc/events/events_bloc.dart';
import '../../features/events/presentation/bloc/tickets/tickets_bloc.dart';
import '../../features/events/domain/usecases/decline_event_invite.dart';
import '../../features/notifications/data/datasources/fake_notifications_remote_data_source.dart';
import '../../features/notifications/data/datasources/local_reminders_data_source.dart';
import '../../features/notifications/data/datasources/notifications_local_data_source.dart';
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../../features/notifications/data/datasources/push_notifications_data_source.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/inbox.dart';
import '../../features/notifications/domain/usecases/notification_prefs.dart';
import '../../features/notifications/domain/usecases/push.dart';
import '../../features/notifications/domain/usecases/run_notification_action.dart';
import '../../features/notifications/domain/usecases/sync_reminders.dart';
import '../../features/notifications/domain/usecases/watch_first_activity.dart';
import '../../features/notifications/presentation/bloc/notification_permission/notification_permission_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications/notifications_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_inbox/notifications_inbox_bloc.dart';
import '../../features/goals/data/datasources/fake_goals_remote_data_source.dart';
import '../../features/goals/data/datasources/goals_athlete_data_source.dart';
import '../../features/goals/data/datasources/goals_remote_data_source.dart';
import '../../features/goals/data/datasources/gpx_file_source.dart';
import '../../features/goals/data/repositories/goals_repository_impl.dart';
import '../../features/goals/domain/repositories/goals_repository.dart';
import '../../features/goals/domain/usecases/adjust_session.dart';
import '../../features/goals/domain/usecases/change_race_date.dart';
import '../../features/goals/domain/usecases/create_goal.dart';
import '../../features/goals/domain/usecases/find_similar_goals.dart';
import '../../features/goals/domain/usecases/generate_race_plan.dart';
import '../../features/goals/domain/usecases/get_active_goal.dart';
import '../../features/goals/domain/usecases/get_athlete_weight.dart';
import '../../features/goals/domain/usecases/get_current_plan.dart';
import '../../features/goals/domain/usecases/get_goal.dart';
import '../../features/goals/domain/usecases/get_goal_ranking.dart';
import '../../features/goals/domain/usecases/get_race_plan.dart';
import '../../features/goals/domain/usecases/get_session.dart';
import '../../features/goals/domain/usecases/get_sessions_between.dart';
import '../../features/goals/domain/usecases/get_week_sessions.dart';
import '../../features/goals/domain/usecases/import_gpx.dart';
import '../../features/goals/domain/usecases/join_goal.dart';
import '../../features/goals/domain/usecases/mark_session_done.dart';
import '../../features/goals/domain/usecases/regenerate_race_plan.dart';
import '../../features/goals/domain/usecases/reschedule_session.dart';
import '../../features/goals/domain/usecases/save_own_race.dart';
import '../../features/goals/domain/usecases/search_goals.dart';
import '../../features/goals/domain/usecases/search_race_routes.dart';
import '../../features/goals/domain/usecases/send_session_to_device.dart';
import '../../features/goals/domain/usecases/skip_session.dart';
import '../../features/goals/domain/usecases/undo_session_done.dart';
import '../../features/goals/domain/usecases/watch_session_changes.dart';
import '../../features/goals/presentation/bloc/goal_detail/goal_detail_bloc.dart';
import '../../features/goals/presentation/bloc/goal_gate/goal_gate_bloc.dart';
import '../../features/goals/presentation/bloc/own_race/own_race_bloc.dart';
import '../../features/goals/presentation/bloc/race_plan/race_plan_bloc.dart';
import '../../features/goals/presentation/bloc/race_plan_setup/race_plan_setup_bloc.dart';
import '../../features/goals/presentation/bloc/session_detail/session_detail_bloc.dart';
import '../../features/goals/presentation/bloc/week_sessions/week_sessions_bloc.dart';
import '../../features/home/data/datasources/fake_home_remote_data_source.dart';
import '../../features/home/data/datasources/home_remote_data_source.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_home_highlights.dart';
import '../../features/home/domain/usecases/get_training_snapshot.dart';
import '../../features/home/presentation/bloc/home/home_bloc.dart';
import '../../features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import '../../features/integrations/data/datasources/health_data_source.dart';
import '../../features/integrations/data/datasources/integrations_remote_data_source.dart';
import '../../features/integrations/data/datasources/provider_auth_data_source.dart';
import '../../features/integrations/data/repositories/integrations_repository_impl.dart';
import '../../features/integrations/domain/entities/integration_provider.dart';
import '../../features/integrations/domain/repositories/integrations_repository.dart';
import '../../features/integrations/domain/usecases/connect_integration.dart';
import '../../features/integrations/domain/usecases/disconnect_integration.dart';
import '../../features/integrations/domain/usecases/get_connections.dart';
import '../../features/integrations/domain/usecases/open_integration_settings.dart';
import '../../features/integrations/domain/usecases/sync_integration.dart';
import '../../features/integrations/domain/usecases/watch_connections.dart';
import '../../features/integrations/domain/usecases/watch_new_activities.dart';
import '../../features/integrations/presentation/bloc/devices/devices_bloc.dart';
import '../../features/integrations/presentation/bloc/health_permission/health_permission_bloc.dart';
import '../../features/integrations/presentation/bloc/oauth_return/oauth_return_bloc.dart';
import '../../features/live_tracking/data/datasources/live_tracking_remote_data_source.dart';
import '../../features/live_tracking/data/datasources/location_data_source.dart';
import '../../features/live_tracking/data/repositories/tracking_repository_impl.dart';
import '../../features/live_tracking/domain/repositories/tracking_repository.dart';
import '../../features/live_tracking/domain/usecases/tracking_usecases.dart';
import '../../features/live_tracking/presentation/bloc/tracking/tracking_bloc.dart';
import '../../features/onboarding/data/datasources/fake_health_permission_service.dart';
import '../../features/onboarding/data/datasources/fake_onboarding_remote_data_source.dart';
import '../../features/onboarding/data/datasources/onboarding_local_data_source.dart';
import '../../features/onboarding/data/datasources/onboarding_remote_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/services/health_permission_service.dart';
import '../../features/onboarding/domain/usecases/clear_onboarding.dart';
import '../../features/onboarding/domain/usecases/complete_entry.dart';
import '../../features/onboarding/domain/usecases/create_training_plan.dart';
import '../../features/onboarding/domain/usecases/get_available_integrations.dart';
import '../../features/onboarding/domain/usecases/list_training_goals.dart';
import '../../features/onboarding/domain/usecases/load_onboarding.dart';
import '../../features/onboarding/domain/usecases/open_permission_settings.dart';
import '../../features/onboarding/domain/usecases/save_basic_profile.dart';
import '../../features/onboarding/domain/usecases/save_training_draft.dart';
import '../../features/onboarding/domain/usecases/set_integration.dart';
import '../../features/onboarding/domain/usecases/update_getting_started.dart';
import '../../features/onboarding/domain/usecases/watch_onboarding.dart';
import '../../features/onboarding/presentation/bloc/basic_data/basic_data_bloc.dart';
import '../../features/onboarding/presentation/bloc/device_connect/device_connect_bloc.dart';
import '../../features/onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_flow/onboarding_flow_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_gate/onboarding_gate_bloc.dart';
import '../../features/onboarding/presentation/bloc/training_wizard/training_wizard_bloc.dart';
import '../../features/profile/data/datasources/fake_profile_remote_data_source.dart';
import '../../features/profile/data/datasources/profile_photo_source.dart';
import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/entities/training_zones.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/change_profile_photo.dart';
import '../../features/profile/domain/usecases/get_profile.dart';
import '../../features/profile/domain/usecases/get_profile_summary.dart';
import '../../features/profile/domain/usecases/reset_zones.dart';
import '../../features/profile/domain/usecases/save_zones.dart';
import '../../features/profile/domain/usecases/update_availability.dart';
import '../../features/profile/domain/usecases/update_body_metrics.dart';
import '../../features/profile/domain/usecases/update_personal_data.dart';
import '../../features/profile/domain/usecases/update_preferences.dart';
import '../../features/profile/domain/usecases/update_privacy.dart';
import '../../features/profile/domain/usecases/watch_profile.dart';
import '../../features/profile/presentation/bloc/account/account_bloc.dart';
import '../../features/profile/presentation/bloc/availability/availability_bloc.dart';
import '../../features/profile/presentation/bloc/nutrition/nutrition_bloc.dart';
import '../../features/profile/presentation/bloc/personal_data/personal_data_bloc.dart';
import '../../features/profile/presentation/bloc/preferences/preferences_bloc.dart';
import '../../features/profile/presentation/bloc/privacy/privacy_bloc.dart';
import '../../features/profile/presentation/bloc/profile/profile_bloc.dart';
import '../../features/profile/presentation/bloc/zones/zones_bloc.dart';
import '../../features/social/data/datasources/fake_social_remote_data_source.dart';
import '../../features/social/data/datasources/post_photo_source.dart';
import '../../features/social/data/datasources/social_remote_data_source.dart';
import '../../features/social/data/repositories/social_repository_impl.dart';
import '../../features/social/domain/repositories/social_repository.dart';
import '../../features/social/domain/usecases/add_comment.dart';
import '../../features/social/domain/usecases/block_athlete.dart';
import '../../features/social/domain/usecases/change_post_visibility.dart';
import '../../features/social/domain/usecases/create_post.dart';
import '../../features/social/domain/usecases/delete_comment.dart';
import '../../features/social/domain/usecases/delete_post.dart';
import '../../features/social/domain/usecases/find_athletes.dart';
import '../../features/social/domain/usecases/get_athlete.dart';
import '../../features/social/domain/usecases/get_athlete_posts.dart';
import '../../features/social/domain/usecases/get_comments.dart';
import '../../features/social/domain/usecases/get_feed_page.dart';
import '../../features/social/domain/usecases/get_my_posts.dart';
import '../../features/social/domain/usecases/get_my_social_counts.dart';
import '../../features/social/domain/usecases/get_post.dart';
import '../../features/social/domain/usecases/pick_post_photo.dart';
import '../../features/social/domain/usecases/prepare_post.dart';
import '../../features/social/domain/usecases/report_post.dart';
import '../../features/social/domain/usecases/set_following.dart';
import '../../features/social/domain/usecases/set_post_hidden.dart';
import '../../features/social/domain/usecases/toggle_like.dart';
import '../../features/social/domain/usecases/watch_social.dart';
import '../../features/social/presentation/bloc/athlete/athlete_bloc.dart';
import '../../features/social/presentation/bloc/compose_post/compose_post_bloc.dart';
import '../../features/social/presentation/bloc/discover/discover_bloc.dart';
import '../../features/social/presentation/bloc/post_actions/post_actions_bloc.dart';
import '../../features/social/presentation/bloc/post_detail/post_detail_bloc.dart';
import '../../features/social/presentation/bloc/post_list/post_list_bloc.dart';
import '../../features/training/data/datasources/fake_training_remote_data_source.dart';
import '../../features/training/data/datasources/training_remote_data_source.dart';
import '../../features/training/data/repositories/training_repository_impl.dart';
import '../../features/training/domain/repositories/training_repository.dart';
import '../../features/training/domain/usecases/get_load_calendar.dart';
import '../../features/training/domain/usecases/get_performance_trend.dart';
import '../../features/training/domain/usecases/get_today_overview.dart';
import '../../features/training/domain/usecases/get_week_analysis.dart';
import '../../features/training/domain/usecases/save_recovery_metrics.dart';
import '../../features/training/presentation/bloc/training_today/training_today_bloc.dart';
import '../../features/training/presentation/bloc/training_week/training_week_bloc.dart';

/// Localizador de servicios de la app.
final sl = GetIt.instance;

/// Caja cifrada de Hive con la sesión y los tokens.
const authBoxName = 'auth';

/// Registra las dependencias según [config] (por defecto, el ambiente de
/// compilación). En tests se pasan fuentes de datos propias.
///
/// - Google y Apple: Cognito en `qa` y `prod`; simulados en `local`.
/// - Correo, registro, verificación, recuperación, términos, reactivar y
///   salir: API real (`ApiAuthRemoteDataSource`) en `dev`, `qa` y `prod`;
///   simulados en `local`. La sesión y los tokens se guardan en Hive cifrado
///   para abrir la app sin conexión (offline first).
/// - Onboarding: servidor y permiso de Apple Health simulados; el progreso
///   se guarda en el equipo con `flutter_secure_storage`.
/// - Objetivos y plan: servidor simulado; el GPX se elige con el selector
///   del sistema (`file_picker`). [racePlanLatency] simula lo que tarda
///   generar el plan de carrera (cero en pruebas). En la app la persona ya
///   está unida a «Maratón de Medellín» (como en Inicio de Penpot).
/// - Inicio: servidor simulado; usa objetivos para el entreno. Si la carga
///   pasa de [homeSlowAfter] muestra la demora (cero la desactiva).
/// - Entreno: servidor simulado para rendimiento, recuperación y zonas; el
///   plan y las sesiones vienen de objetivos.
/// - Integraciones: servidor, autorización web (OAuth) y Apple Health
///   simulados. Sincronizar completa sesiones del plan con los casos de uso
///   de objetivos.
/// - Compartir mi ubicación: servidor (envío por WhatsApp) y permiso de
///   ubicación simulados.
/// - Feed social: servidor simulado; lo que se comparte sale de las sesiones
///   de objetivos y la visibilidad inicial, del perfil. [socialDebounce] es
///   la espera al buscar deportistas.
/// - Retos: servidor simulado; suma las actividades que traen las
///   integraciones y las sesiones hechas de objetivos.
/// - Eventos: servidor simulado; las entradas y la lista de la puerta se
///   guardan en el equipo para usarlas sin señal. Mapas, calendario,
///   recordatorios, cámara, logos y compartir fuera dicen «Muy pronto»
///   ([UnavailableEventDevice]) hasta decidir los paquetes.
/// - Notificaciones: servidor, push y recordatorios simulados (sin
///   paquetes). Con [notificationArrivalAfter] llega una nueva sola, una vez,
///   para ver el aviso y la campana (`null` la apaga).
/// - Pagos y suscripción: backend, pasarelas (Wompi, Nequi, Stripe) y
///   tienda simulados, sin paquetes. En la app la persona está en su prueba
///   de 7 días con 5 por delante ([BillingScenario.trial]). [billingNow] es
///   el reloj de los derechos.
Future<void> initDependencies({
  AppConfig? config,
  AuthRemoteDataSource? authRemote,
  AuthLocalDataSource? authLocal,
  SocialAuthDataSource? socialAuth,
  OnboardingRemoteDataSource? onboardingRemote,
  OnboardingLocalDataSource? onboardingLocal,
  HealthPermissionService? healthPermissions,
  GoalsRemoteDataSource? goalsRemote,
  GpxFileSource? gpxFiles,
  Duration racePlanLatency = const Duration(milliseconds: 1500),
  HomeRemoteDataSource? homeRemote,
  Duration homeSlowAfter = const Duration(seconds: 6),
  TrainingRemoteDataSource? trainingRemote,
  ProfileRemoteDataSource? profileRemote,
  ProfilePhotoSource? profilePhotos,
  IntegrationsRemoteDataSource? integrationsRemote,
  ProviderAuthDataSource? providerAuth,
  HealthDataSource? healthData,
  LiveTrackingRemoteDataSource? trackingRemote,
  LocationDataSource? locationData,
  CoachRemoteDataSource? coachRemote,
  SocialRemoteDataSource? socialRemote,
  PostPhotoSource? postPhotos,
  Duration socialDebounce = const Duration(milliseconds: 350),
  ClubsRemoteDataSource? clubsRemote,
  ClubMediaSource? clubMedia,
  Duration clubsDebounce = const Duration(milliseconds: 350),
  ChallengesRemoteDataSource? challengesRemote,
  ChallengesLocalDataSource? challengesLocal,
  EventsRemoteDataSource? eventsRemote,
  EventsLocalDataSource? eventsLocal,
  EventDevice? eventDevice,
  NotificationsRemoteDataSource? notificationsRemote,
  PushNotificationsDataSource? pushNotifications,
  LocalRemindersDataSource? localReminders,
  NotificationsLocalDataSource? notificationsLocal,
  Duration? notificationArrivalAfter = const Duration(seconds: 20),
  BillingRemoteDataSource? billingRemote,
  ExternalPaymentsDataSource? externalPayments,
  StorePurchasesDataSource? storePurchases,
  DateTime Function()? billingNow,
  ClubElsaRemoteDataSource? clubElsaRemote,
  ReferralShare? referralShare,
}) async {
  await sl.reset();
  final appConfig = config ?? AppConfig.fromEnvironment();

  sl
    ..registerSingleton<AppConfig>(appConfig)
    ..registerLazySingleton<http.Client>(
      http.Client.new,
      dispose: (c) => c.close(),
    );

  // ── API y almacenamiento local ────────────────────────────────────────
  // En los ambientes reales: la API con el token de Cognito y Hive cifrado
  // (offline first). En `local` todo es simulado y en memoria.
  final real = appConfig.usesCognito;
  if (real) {
    sl
      ..registerLazySingleton(SecureHive.new)
      ..registerLazySingleton<CognitoTokenStorage>(
        () => HiveCognitoTokenStorage(
          () => sl<SecureHive>().box(authBoxName),
          legacy: SecureCognitoTokenStorage(),
        ),
      )
      ..registerLazySingleton(
        () => CognitoAuthClient(config: appConfig.cognito, client: sl()),
      )
      ..registerLazySingleton<AccessTokenProvider>(
        () => CognitoAccessTokenProvider(storage: sl(), client: sl()),
      );
  }
  sl.registerLazySingleton(
    () => ApiClient(
      config: appConfig,
      client: sl(),
      tokens: real ? sl<AccessTokenProvider>() : null,
    ),
  );

  // ── Auth · datos ──────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () =>
          authRemote ??
          (real
              ? ApiAuthRemoteDataSource(
                  api: sl(),
                  tokens: sl(),
                  cognito: sl(),
                  // Sin endpoints de referidos en el contrato v0.27.0.
                  referrals: FakeAuthRemoteDataSource(),
                )
              : FakeAuthRemoteDataSource()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () =>
          authLocal ??
          (real
              ? HiveAuthLocalDataSource(() => sl<SecureHive>().box(authBoxName))
              : InMemoryAuthLocalDataSource()),
    )
    ..registerLazySingleton<SocialAuthDataSource>(
      () =>
          socialAuth ??
          (real
              ? CognitoSocialAuthDataSource(
                  config: appConfig.cognito,
                  client: sl(),
                  storage: sl(),
                )
              : const FakeSocialAuthDataSource()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), social: sl(), local: sl()),
    )
    // ── Auth · dominio ──────────────────────────────────────────────────
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => WatchSession(sl()))
    ..registerLazySingleton(() => SignInWithEmail(sl()))
    ..registerLazySingleton(() => SignInWithProvider(sl()))
    ..registerLazySingleton(() => GetAvailableProviders(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => LookupReferral(sl()))
    ..registerLazySingleton(() => VerifyEmail(sl()))
    ..registerLazySingleton(() => ResendVerificationCode(sl()))
    ..registerLazySingleton(() => RequestPasswordReset(sl()))
    ..registerLazySingleton(() => ConfirmPasswordReset(sl()))
    ..registerLazySingleton(() => AcceptTerms(sl()))
    ..registerLazySingleton(() => ReactivateAccount(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    // ── Auth · presentación ─────────────────────────────────────────────
    // La sesión es global; los formularios, uno nuevo por pantalla.
    ..registerLazySingleton(
      () => AuthBloc(
        restoreSession: sl(),
        watchSession: sl(),
        signOut: sl(),
        reactivateAccount: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => LoginBloc(
        signInWithEmail: sl(),
        signInWithProvider: sl(),
        getAvailableProviders: sl(),
      ),
    )
    ..registerFactory(
      () => RegisterBloc(
        signUp: sl(),
        signInWithProvider: sl(),
        lookupReferral: sl(),
        getAvailableProviders: sl(),
      ),
    )
    ..registerFactory(
      () => VerifyAccountBloc(verifyEmail: sl(), resendVerificationCode: sl()),
    )
    ..registerFactory(
      () => PasswordResetBloc(
        requestPasswordReset: sl(),
        confirmPasswordReset: sl(),
      ),
    )
    ..registerFactory(() => TermsBloc(acceptTerms: sl()));

  // ── Perfil · datos y dominio (lo usan onboarding, objetivos, Entreno,
  // Inicio y seguimiento) ──────────────────────────────────────────────
  sl
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => profileRemote ?? FakeProfileRemoteDataSource(),
    )
    ..registerLazySingleton<ProfilePhotoSource>(
      () => profilePhotos ?? FakeProfilePhotoSource(),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(remote: sl(), photos: sl()),
    )
    ..registerLazySingleton(() => GetProfile(sl()))
    ..registerLazySingleton(() => WatchProfile(sl()))
    ..registerLazySingleton(() => GetProfileSummary(sl()))
    ..registerLazySingleton(() => UpdatePersonalData(sl()))
    ..registerLazySingleton(() => UpdateBodyMetrics(sl()))
    ..registerLazySingleton(() => UpdateAvailability(sl()))
    ..registerLazySingleton(() => UpdatePreferences(sl()))
    ..registerLazySingleton(() => UpdatePrivacy(sl()))
    ..registerLazySingleton(() => SaveZones(sl()))
    ..registerLazySingleton(() => ResetZones(sl()))
    ..registerLazySingleton(() => ChangeProfilePhoto(sl()))
    ..registerLazySingleton(() => DeactivateAccount(sl()))
    ..registerLazySingleton(() => DeleteAccount(sl()))
    ..registerFactory(
      () => ProfileBloc(
        getProfile: sl(),
        getSummary: sl(),
        getConnections: sl(),
        watchProfile: sl(),
        watchConnections: sl(),
        getCounts: sl(),
        watchSocial: sl(),
        getChallenges: sl(),
        watchChallenges: sl(),
      ),
    )
    ..registerFactory(
      () => PersonalDataBloc(getProfile: sl(), update: sl(), changePhoto: sl()),
    )
    ..registerFactory(
      () => ZonesBloc(getProfile: sl(), saveZones: sl(), resetZones: sl()),
    )
    ..registerFactory(() => AvailabilityBloc(getProfile: sl(), update: sl()))
    ..registerFactory(() => NutritionBloc(getProfile: sl(), update: sl()))
    ..registerFactory(() => PreferencesBloc(getProfile: sl(), update: sl()))
    ..registerFactory(() => PrivacyBloc(getProfile: sl(), update: sl()))
    ..registerFactory(
      () => AccountBloc(signOut: sl(), deactivate: sl(), delete: sl()),
    );

  // ── Pagos y suscripción (antes que lo que consulta los derechos) ──────
  final clock = billingNow ?? DateTime.now;
  sl
    ..registerLazySingleton<BillingRemoteDataSource>(
      () =>
          billingRemote ??
          FakeBillingRemoteDataSource(
            scenario: BillingScenario.trial,
            confirmPendingAfter: const Duration(seconds: 30),
          ),
    )
    ..registerLazySingleton<ExternalPaymentsDataSource>(
      () => externalPayments ?? FakeExternalPayments(),
    )
    ..registerLazySingleton<StorePurchasesDataSource>(
      () => storePurchases ?? FakeStorePurchases(),
    )
    ..registerLazySingleton<BillingRepository>(
      () => BillingRepositoryImpl(
        remote: sl(),
        external: sl(),
        store: sl(),
        viewer: _viewer,
      ),
    )
    ..registerLazySingleton(() => HasEntitlement(sl(), clock))
    ..registerLazySingleton(() => WatchEntitlements(sl(), clock))
    ..registerLazySingleton(() => WatchSubscription(sl()))
    ..registerLazySingleton(() => GetSubscription(sl()))
    ..registerLazySingleton(() => VerifyPurchase(sl()))
    ..registerLazySingleton(() => GetPlans(sl()))
    ..registerLazySingleton(() => ApplyCode(sl()))
    ..registerLazySingleton(() => GetPaymentContracts(sl()))
    ..registerLazySingleton(() => RegisterCard(sl()))
    ..registerLazySingleton(() => RequestNequi(sl()))
    ..registerLazySingleton(() => ConfirmNequi(sl()))
    ..registerLazySingleton(() => PurchasePlan(sl(), clock))
    ..registerLazySingleton(() => PayExternally(sl()))
    ..registerLazySingleton(() => StartTrial(sl()))
    ..registerLazySingleton(() => ChangePlan(sl()))
    ..registerLazySingleton(() => CancelRenewal(sl()))
    ..registerLazySingleton(() => RestorePurchases(sl()))
    ..registerLazySingleton(() => RedeemGift(sl()))
    // Uno solo: los derechos se ven en toda la app.
    ..registerLazySingleton(
      () => EntitlementsBloc(
        watch: sl(),
        getSubscription: sl(),
        startTrial: sl(),
        getPlans: sl(),
        now: clock,
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => CheckoutBloc(
        getPlans: sl(),
        watch: sl(),
        applyCode: sl(),
        getContracts: sl(),
        registerCard: sl(),
        requestNequi: sl(),
        confirmNequi: sl(),
        purchase: sl(),
        payExternally: sl(),
        verify: sl(),
        now: clock,
      ),
    )
    ..registerFactory(
      () => MyPlanBloc(
        watch: sl(),
        getSubscription: sl(),
        getPlans: sl(),
        changePlan: sl(),
        cancelRenewal: sl(),
        now: clock,
      ),
    )
    ..registerFactory(() => RestoreBloc(restore: sl()))
    ..registerFactory(() => RedeemGiftBloc(redeem: sl()));

  // ── Onboarding · datos ────────────────────────────────────────────────
  sl
    ..registerLazySingleton<OnboardingRemoteDataSource>(
      () => onboardingRemote ?? FakeOnboardingRemoteDataSource(),
    )
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => onboardingLocal ?? SecureOnboardingLocalDataSource(),
    )
    ..registerLazySingleton<HealthPermissionService>(
      () => healthPermissions ?? FakeHealthPermissionService(),
    )
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(
        remote: sl(),
        local: sl(),
        health: sl(),
        profile: sl(),
      ),
    )
    // ── Onboarding · dominio ────────────────────────────────────────────
    ..registerLazySingleton(() => LoadOnboarding(sl()))
    ..registerLazySingleton(() => WatchOnboarding(sl()))
    ..registerLazySingleton(() => ClearOnboarding(sl()))
    ..registerLazySingleton(() => CompleteEntry(sl()))
    ..registerLazySingleton(() => GetAvailableIntegrations(sl()))
    ..registerLazySingleton(() => SetIntegration(sl()))
    ..registerLazySingleton(() => OpenPermissionSettings(sl()))
    ..registerLazySingleton(() => SaveBasicProfile(sl()))
    ..registerLazySingleton(() => ListTrainingGoals(sl()))
    ..registerLazySingleton(() => SaveTrainingDraft(sl()))
    ..registerLazySingleton(() => CreateTrainingPlan(sl()))
    ..registerLazySingleton(() => UpdateGettingStarted(sl()))
    // ── Onboarding · presentación ───────────────────────────────────────
    // La puerta es global (decide la redirección); el resto, por pantalla.
    ..registerLazySingleton(
      () => OnboardingGateBloc(
        loadOnboarding: sl(),
        clearOnboarding: sl(),
        watchOnboarding: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => OnboardingFlowBloc(completeEntry: sl(), watchOnboarding: sl()),
    )
    ..registerFactory(
      () => DeviceConnectBloc(
        setIntegration: sl(),
        openPermissionSettings: sl(),
        getAvailableIntegrations: sl(),
        watchOnboarding: sl(),
      ),
    )
    ..registerFactory(
      () =>
          GettingStartedBloc(updateGettingStarted: sl(), watchOnboarding: sl()),
    )
    ..registerFactory(
      () => BasicDataBloc(saveBasicProfile: sl(), watchOnboarding: sl()),
    )
    ..registerFactory(
      () => TrainingWizardBloc(
        listTrainingGoals: sl(),
        saveTrainingDraft: sl(),
        saveBasicProfile: sl(),
        createTrainingPlan: sl(),
        watchOnboarding: sl(),
      ),
    );

  // ── Objetivos y plan · datos ──────────────────────────────────────────
  sl
    ..registerLazySingleton<GoalsRemoteDataSource>(() {
      final remote =
          goalsRemote ?? FakeGoalsRemoteDataSource(activeGoalId: 'g-medellin');
      // El simulador sabe si hay Pro por la suscripción, como el backend.
      if (remote is FakeGoalsRemoteDataSource) {
        remote.isPro = () => sl<HasEntitlement>().current.pro;
      }
      return remote;
    })
    ..registerLazySingleton<GpxFileSource>(
      () => gpxFiles ?? const FilePickerGpxFileSource(),
    )
    ..registerLazySingleton<GoalsAthleteDataSource>(
      () => OnboardingAthleteDataSource(sl(), sl()),
    )
    ..registerLazySingleton<GoalsRepository>(
      () => GoalsRepositoryImpl(remote: sl(), gpxFiles: sl(), athlete: sl()),
    )
    // ── Objetivos y plan · dominio ──────────────────────────────────────
    ..registerLazySingleton(() => SearchGoals(sl()))
    ..registerLazySingleton(() => GetGoal(sl()))
    ..registerLazySingleton(() => GetGoalRanking(sl()))
    ..registerLazySingleton(() => GetCurrentPlan(sl()))
    ..registerLazySingleton(() => GetActiveGoal(sl()))
    ..registerLazySingleton(() => JoinGoal(sl()))
    ..registerLazySingleton(() => FindSimilarGoals(sl()))
    ..registerLazySingleton(() => CreateGoal(sl()))
    ..registerLazySingleton(() => ImportGpx(sl()))
    ..registerLazySingleton(() => SearchRaceRoutes(sl()))
    ..registerLazySingleton(() => SaveOwnRace(sl()))
    ..registerLazySingleton(
      () => GenerateRacePlan(sl(), latency: racePlanLatency),
    )
    ..registerLazySingleton(() => GetRacePlan(sl()))
    ..registerLazySingleton(() => RegenerateRacePlan(sl()))
    ..registerLazySingleton(() => ChangeRaceDate(sl()))
    ..registerLazySingleton(() => GetWeekSessions(sl()))
    ..registerLazySingleton(() => GetSession(sl()))
    ..registerLazySingleton(() => MarkSessionDone(sl()))
    ..registerLazySingleton(() => UndoSessionDone(sl()))
    ..registerLazySingleton(() => SkipSession(sl()))
    ..registerLazySingleton(() => GetSessionsBetween(sl()))
    ..registerLazySingleton(() => WatchSessionChanges(sl()))
    ..registerLazySingleton(() => RescheduleSession(sl()))
    ..registerLazySingleton(() => AdjustSession(sl()))
    ..registerLazySingleton(() => SendSessionToDevice(sl()))
    ..registerLazySingleton(() => GetAthleteWeight(sl()))
    // ── Objetivos y plan · presentación ─────────────────────────────────
    ..registerFactory(
      () => GoalGateBloc(
        searchGoals: sl(),
        findSimilarGoals: sl(),
        createGoal: sl(),
        importGpx: sl(),
      ),
    )
    ..registerFactory(
      () => GoalDetailBloc(
        getGoal: sl(),
        getGoalRanking: sl(),
        getCurrentPlan: sl(),
        joinGoal: sl(),
      ),
    )
    ..registerFactory(
      () => OwnRaceBloc(
        searchRaceRoutes: sl(),
        importGpx: sl(),
        saveOwnRace: sl(),
        generateRacePlan: sl(),
        getAthleteWeight: sl(),
      ),
    )
    ..registerFactory(
      () => RacePlanSetupBloc(
        getGoal: sl(),
        getAthleteWeight: sl(),
        importGpx: sl(),
        generateRacePlan: sl(),
      ),
    )
    ..registerFactory(
      () => RacePlanBloc(
        getRacePlan: sl(),
        hasEntitlement: sl(),
        watchEntitlements: sl(),
        regenerateRacePlan: sl(),
        changeRaceDate: sl(),
      ),
    )
    ..registerFactory(
      () => SessionDetailBloc(
        getSession: sl(),
        hasEntitlement: sl(),
        watchEntitlements: sl(),
        markSessionDone: sl(),
        undoSessionDone: sl(),
        skipSession: sl(),
        rescheduleSession: sl(),
        sendSessionToDevice: sl(),
      ),
    )
    ..registerFactory(() => WeekSessionsBloc(getWeekSessions: sl()));

  // ── Inicio · datos ────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => homeRemote ?? FakeHomeRemoteDataSource(),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(remote: sl()),
    )
    // ── Inicio · dominio ────────────────────────────────────────────────
    // El entreno sale de los casos de uso de objetivos.
    ..registerLazySingleton(() => GetTrainingSnapshot(sl(), sl()))
    ..registerLazySingleton(() => GetHomeHighlights(sl()))
    // ── Inicio · presentación ───────────────────────────────────────────
    ..registerFactory(
      () => HomeBloc(
        getTrainingSnapshot: sl(),
        getHomeHighlights: sl(),
        watchSessionChanges: sl(),
        slowAfter: homeSlowAfter,
      ),
    );

  // ── Entreno · datos ───────────────────────────────────────────────────
  sl
    ..registerLazySingleton<TrainingRemoteDataSource>(
      () => trainingRemote ?? FakeTrainingRemoteDataSource(),
    )
    ..registerLazySingleton<TrainingRepository>(
      () => TrainingRepositoryImpl(
        remote: sl(),
        heartRateZones: () {
          final p = sl<ProfileRepository>().current;
          return p?.zones
              .of(p.preferences.mainSport, ZoneMetric.heartRate)
              ?.zones;
        },
      ),
    )
    // ── Entreno · dominio ───────────────────────────────────────────────
    // El plan y las sesiones salen de los casos de uso de objetivos.
    ..registerLazySingleton(() => GetTodayOverview(sl(), sl(), sl()))
    ..registerLazySingleton(() => GetLoadCalendar(sl(), sl()))
    ..registerLazySingleton(() => GetWeekAnalysis(sl(), sl(), sl()))
    ..registerLazySingleton(() => GetPerformanceTrend(sl()))
    ..registerLazySingleton(() => SaveRecoveryMetrics(sl()))
    // ── Entreno · presentación ──────────────────────────────────────────
    ..registerFactory(
      () => TrainingTodayBloc(
        getTodayOverview: sl(),
        getLoadCalendar: sl(),
        saveRecoveryMetrics: sl(),
        watchSessionChanges: sl(),
      ),
    )
    ..registerFactory(
      () => TrainingWeekBloc(
        getWeekAnalysis: sl(),
        getPerformanceTrend: sl(),
        watchSessionChanges: sl(),
      ),
    );

  // ── Integraciones · datos ─────────────────────────────────────────────
  sl
    ..registerLazySingleton<IntegrationsRemoteDataSource>(
      () => integrationsRemote ?? FakeIntegrationsRemoteDataSource(),
    )
    ..registerLazySingleton<ProviderAuthDataSource>(
      () => providerAuth ?? FakeProviderAuthDataSource(),
    )
    ..registerLazySingleton<HealthDataSource>(
      () => healthData ?? FakeHealthDataSource(),
    )
    ..registerLazySingleton<IntegrationsRepository>(
      () => IntegrationsRepositoryImpl(remote: sl(), auth: sl(), health: sl()),
    )
    // ── Integraciones · dominio ─────────────────────────────────────────
    ..registerLazySingleton(() => GetConnections(sl()))
    ..registerLazySingleton(() => WatchConnections(sl()))
    ..registerLazySingleton(() => ConnectIntegration(sl()))
    ..registerLazySingleton(() => DisconnectIntegration(sl()))
    ..registerLazySingleton(() => OpenIntegrationSettings(sl()))
    ..registerLazySingleton(() => SyncIntegration(sl(), sl(), sl()))
    ..registerLazySingleton(() => WatchNewActivities(sl()))
    // ── Integraciones · presentación ────────────────────────────────────
    ..registerFactory(
      () => DevicesBloc(
        getConnections: sl(),
        connect: sl(),
        disconnect: sl(),
        sync: sl(),
        openSettings: sl(),
        watchConnections: sl(),
      ),
    )
    ..registerFactoryParam<OAuthReturnBloc, IntegrationProvider, bool>(
      (provider, linkedElsewhere) => OAuthReturnBloc(
        connect: sl(),
        sync: sl(),
        provider: provider,
        linkedElsewhere: linkedElsewhere,
      ),
    )
    ..registerFactory(() => HealthPermissionBloc(connect: sl(), sync: sl()));

  // ── Compartir mi ubicación ────────────────────────────────────────────
  sl
    ..registerLazySingleton<LiveTrackingRemoteDataSource>(
      () => trackingRemote ?? FakeLiveTrackingRemoteDataSource(),
    )
    ..registerLazySingleton<LocationDataSource>(
      () => locationData ?? FakeLocationDataSource(),
    )
    ..registerLazySingleton<TrackingRepository>(
      () => TrackingRepositoryImpl(
        remote: sl(),
        location: sl(),
        profile: () => sl<ProfileRepository>().current,
      ),
    )
    ..registerLazySingleton(() => LoadTrackingSetup(sl()))
    ..registerLazySingleton(() => StartTracking(sl()))
    ..registerLazySingleton(() => StopTracking(sl()))
    ..registerLazySingleton(() => OpenLocationSettings(sl()))
    ..registerFactory(
      () => TrackingBloc(
        loadSetup: sl(),
        startTracking: sl(),
        stopTracking: sl(),
        openSettings: sl(),
      ),
    );

  // ── Coach IA ──────────────────────────────────────────────────────────
  // El modelo vive en el backend: aquí solo la fuente (simulada) y el
  // contexto que se lee de los dominios de perfil y plan.
  sl
    ..registerLazySingleton<CoachRemoteDataSource>(
      () => coachRemote ?? FakeCoachRemoteDataSource(),
    )
    ..registerLazySingleton(() => ReadCoachContext(sl(), sl(), sl(), sl()))
    ..registerLazySingleton<CoachRepository>(
      () => CoachRepositoryImpl(
        remote: sl(),
        context: sl<ReadCoachContext>().call,
      ),
    )
    ..registerLazySingleton(() => GetCoachTeam(sl()))
    ..registerLazySingleton(() => OpenConversation(sl()))
    ..registerLazySingleton(() => ChooseCoachStyle(sl()))
    ..registerLazySingleton(() => SendCoachMessage(sl()))
    ..registerLazySingleton(() => RetryCoachMessage(sl()))
    ..registerLazySingleton(() => CancelCoachReply(sl()))
    ..registerLazySingleton(() => AcceptPlanProposal(sl(), sl(), sl()))
    ..registerLazySingleton(() => RejectPlanProposal(sl()))
    ..registerLazySingleton(() => ClearCoachHistory(sl()))
    ..registerFactory(() => CoachTeamBloc(getTeam: sl()))
    ..registerFactory(
      () => CoachChatBloc(
        open: sl(),
        chooseStyle: sl(),
        send: sl(),
        retry: sl(),
        cancel: sl(),
        accept: sl(),
        reject: sl(),
        clearHistory: sl(),
      ),
    );

  // ── Feed social ───────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<SocialRemoteDataSource>(
      () => socialRemote ?? FakeSocialRemoteDataSource(),
    )
    ..registerLazySingleton<PostPhotoSource>(
      () => postPhotos ?? const UnavailablePostPhotoSource(),
    )
    ..registerLazySingleton<SocialRepository>(
      () => SocialRepositoryImpl(remote: sl(), photos: sl(), viewer: _viewer),
    )
    ..registerLazySingleton(() => AddComment(sl()))
    ..registerLazySingleton(() => BlockAthlete(sl()))
    ..registerLazySingleton(() => ChangePostVisibility(sl()))
    ..registerLazySingleton(() => CreatePost(sl()))
    ..registerLazySingleton(() => DeleteComment(sl()))
    ..registerLazySingleton(() => DeletePost(sl()))
    ..registerLazySingleton(() => FindAthletes(sl()))
    ..registerLazySingleton(() => GetAthlete(sl()))
    ..registerLazySingleton(() => GetAthletePosts(sl()))
    ..registerLazySingleton(() => GetComments(sl()))
    ..registerLazySingleton(() => GetFeedPage(sl()))
    ..registerLazySingleton(() => GetMyPosts(sl()))
    ..registerLazySingleton(() => GetMySocialCounts(sl()))
    ..registerLazySingleton(() => GetPost(sl()))
    ..registerLazySingleton(() => PickPostPhoto(sl()))
    ..registerLazySingleton(() => PreparePost(sl(), sl()))
    ..registerLazySingleton(() => ReportPost(sl()))
    ..registerLazySingleton(() => SetFollowing(sl()))
    ..registerLazySingleton(() => SetPostHidden(sl()))
    ..registerLazySingleton(() => ToggleLike(sl()))
    ..registerLazySingleton(() => WatchSocial(sl()))
    ..registerFactory(() => SocialFeedBloc(getFeed: sl(), watchSocial: sl()))
    ..registerFactory(() => MyFeedBloc(getMyPosts: sl(), watchSocial: sl()))
    ..registerFactoryParam<AthletePostsBloc, String, void>(
      (id, _) =>
          AthletePostsBloc(athleteId: id, getPosts: sl(), watchSocial: sl()),
    )
    ..registerFactory(() => AthleteBloc(getAthlete: sl(), watchSocial: sl()))
    ..registerFactory(
      () =>
          DiscoverBloc(find: sl(), watchSocial: sl(), debounce: socialDebounce),
    )
    ..registerFactory(
      () => PostDetailBloc(
        getPost: sl(),
        getComments: sl(),
        addComment: sl(),
        deleteComment: sl(),
        watchSocial: sl(),
      ),
    )
    ..registerFactory(
      () => ComposePostBloc(prepare: sl(), create: sl(), pickPhoto: sl()),
    )
    // Uno solo: su aviso debe verse aunque se cierre la pantalla que lo
    // pidió (p. ej. al ocultar desde el detalle).
    ..registerLazySingleton(
      () => PostActionsBloc(
        toggleLike: sl(),
        setHidden: sl(),
        deletePost: sl(),
        changeVisibility: sl(),
        setFollowing: sl(),
        report: sl(),
        block: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    );

  // ── Clubes ────────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<ClubsRemoteDataSource>(
      () => clubsRemote ?? FakeClubsRemoteDataSource(),
    )
    ..registerLazySingleton<ClubMediaSource>(
      () => clubMedia ?? const UnavailableClubMediaSource(),
    )
    // Un solo repositorio con los dos contratos: comparten los cambios.
    ..registerLazySingleton(
      () => ClubsRepositoryImpl(remote: sl(), media: sl(), viewer: _viewer),
    )
    ..registerLazySingleton<ClubsRepository>(() => sl<ClubsRepositoryImpl>())
    ..registerLazySingleton<ClubContentRepository>(
      () => sl<ClubsRepositoryImpl>(),
    )
    ..registerLazySingleton(() => AnswerJoinRequest(sl()))
    ..registerLazySingleton(() => CancelJoinRequest(sl()))
    ..registerLazySingleton(() => ChangeMemberRole(sl()))
    ..registerLazySingleton(() => CreateClub(sl()))
    ..registerLazySingleton(() => DeleteClub(sl()))
    ..registerLazySingleton(() => GetClub(sl()))
    ..registerLazySingleton(() => GetClubHighlights(sl()))
    ..registerLazySingleton(() => GetClubMembers(sl()))
    ..registerLazySingleton(() => GetClubMessages(sl()))
    ..registerLazySingleton(() => GetClubParticipation(sl()))
    ..registerLazySingleton(() => GetJoinRequests(sl()))
    ..registerLazySingleton(() => GetMyClubs(sl()))
    ..registerLazySingleton(() => GetSuggestedClubs(sl()))
    ..registerLazySingleton(() => InviteToClub(sl()))
    ..registerLazySingleton(() => JoinClub(sl(), sl()))
    ..registerLazySingleton(() => LeaveClub(sl()))
    ..registerLazySingleton(() => PickClubLogo(sl()))
    ..registerLazySingleton(() => PickClubMedia(sl()))
    ..registerLazySingleton(() => PublishClubHighlight(sl()))
    ..registerLazySingleton(() => RemoveClubMember(sl()))
    ..registerLazySingleton(() => SearchClubs(sl()))
    ..registerLazySingleton(() => SendClubMessage(sl()))
    ..registerLazySingleton(() => UpdateClub(sl()))
    ..registerLazySingleton(() => WatchClubs(sl()))
    ..registerFactory(
      () => MyClubsBloc(
        getMine: sl(),
        getSuggested: sl(),
        getChallenges: sl(),
        watchClubs: sl(),
        watchChallenges: sl(),
      ),
    )
    ..registerFactory(
      () => ClubSearchBloc(
        search: sl(),
        watchClubs: sl(),
        debounce: clubsDebounce,
      ),
    )
    ..registerFactory(
      () => ClubDetailBloc(
        getClub: sl(),
        getEvents: sl(),
        getChallenges: sl(),
        getHighlights: sl(),
        getRequests: sl(),
        watchClubs: sl(),
        watchChallenges: sl(),
        watchEvents: sl(),
      ),
    )
    ..registerFactory(
      () => ClubMembersBloc(
        getClub: sl(),
        getMembers: sl(),
        watch: sl(),
        debounce: clubsDebounce,
      ),
    )
    ..registerFactory(
      () => ClubFormBloc(
        getClub: sl(),
        create: sl(),
        update: sl(),
        pickLogo: sl(),
      ),
    )
    ..registerFactory(
      () => ClubBenefitBloc(getParticipation: sl(), getEvents: sl()),
    )
    ..registerFactory(
      () => ClubChatBloc(getMessages: sl(), send: sl(), watch: sl()),
    )
    ..registerFactory(
      () => ClubContentFormBloc(getClub: sl(), publish: sl(), pickMedia: sl()),
    )
    // Uno solo: su aviso debe verse aunque se cierre la pantalla que lo
    // pidió (p. ej. al eliminar el club).
    ..registerLazySingleton(
      () => ClubActionsBloc(
        join: sl(),
        cancelRequest: sl(),
        leave: sl(),
        delete: sl(),
        changeRole: sl(),
        removeMember: sl(),
        answerRequest: sl(),
        invite: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    );

  // ── Retos ─────────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<ChallengesRemoteDataSource>(
      () =>
          challengesRemote ??
          FakeChallengesRemoteDataSource(
            // El backend ya sabe en qué clubes está la persona; aquí lo dice
            // el servidor simulado de clubes.
            myClubs: switch (sl<ClubsRemoteDataSource>()) {
              final FakeClubsRemoteDataSource clubs => () => clubs.memberIds,
              _ => null,
            },
          ),
    )
    ..registerLazySingleton<ChallengesLocalDataSource>(
      () => challengesLocal ?? SecureChallengesLocalDataSource(),
    )
    ..registerLazySingleton<ChallengesRepository>(
      () =>
          ChallengesRepositoryImpl(remote: sl(), local: sl(), viewer: _viewer),
    )
    ..registerLazySingleton(() => CloseChallenge(sl()))
    ..registerLazySingleton(() => EnrollClub(sl()))
    ..registerLazySingleton(() => GetActiveChallenges(sl()))
    ..registerLazySingleton(() => GetChallenge(sl(), sl()))
    ..registerLazySingleton(() => GetChallengeClubs(sl(), sl()))
    ..registerLazySingleton(() => GetChallengeRanking(sl(), sl()))
    ..registerLazySingleton(() => GetChallenges(sl()))
    ..registerLazySingleton(() => GetClubChallenges(sl()))
    ..registerLazySingleton(() => GetMyChallenges(sl()))
    ..registerLazySingleton(() => JoinChallenge(sl()))
    ..registerLazySingleton(() => LeaveChallenge(sl()))
    ..registerLazySingleton(() => MarkCelebrated(sl()))
    ..registerLazySingleton(() => RecordSessionChange(sl()))
    ..registerLazySingleton(() => RecordSyncedActivity(sl()))
    ..registerLazySingleton(() => SaveChallenge(sl(), sl()))
    ..registerLazySingleton(() => WatchChallenges(sl()))
    ..registerFactory(
      () => ChallengeListBloc(getChallenges: sl(), watchChallenges: sl()),
    )
    ..registerFactory(
      () => ChallengeDetailBloc(
        getChallenge: sl(),
        getClubs: sl(),
        getConnections: sl(),
        sync: sl(),
        watchChallenges: sl(),
        watchClubs: sl(),
      ),
    )
    ..registerFactory(
      () => ChallengeRankingBloc(getRanking: sl(), watchChallenges: sl()),
    )
    ..registerFactory(() => ChallengeFormBloc(save: sl()))
    // Uno solo: su aviso debe verse aunque se cierre la pantalla que lo
    // pidió.
    ..registerLazySingleton(
      () => ChallengeActionsBloc(
        join: sl(),
        leave: sl(),
        enroll: sl(),
        close: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    )
    // Uno solo: suma las actividades y celebra aunque Retos no esté abierto.
    ..registerLazySingleton(
      () => ChallengeProgressBloc(
        recordActivity: sl(),
        recordSession: sl(),
        markCelebrated: sl(),
        watchActivities: sl(),
        watchSessions: sl(),
        watchChallenges: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    );

  // ── Eventos ───────────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<EventsRemoteDataSource>(
      () =>
          eventsRemote ??
          FakeEventsRemoteDataSource(
            // El backend sabe dónde administra la persona; aquí lo dice el
            // servidor simulado de clubes.
            adminClubs: switch (sl<ClubsRemoteDataSource>()) {
              final FakeClubsRemoteDataSource clubs => () => clubs.adminIds,
              _ => null,
            },
          ),
    )
    ..registerLazySingleton<EventsLocalDataSource>(
      () => eventsLocal ?? SecureEventsLocalDataSource(),
    )
    ..registerLazySingleton<EventDevice>(
      () => eventDevice ?? const UnavailableEventDevice(),
    )
    ..registerLazySingleton<EventsRepository>(
      () => EventsRepositoryImpl(remote: sl(), local: sl(), viewer: _viewer),
    )
    ..registerLazySingleton(() => CancelEvent(sl()))
    ..registerLazySingleton(() => DeclineEventInvite(sl()))
    ..registerLazySingleton(() => CheckIn(sl()))
    ..registerLazySingleton(() => ExportEventToCalendar(sl()))
    ..registerLazySingleton(() => FindNearbyCity(sl()))
    ..registerLazySingleton(() => GetClubEvents(sl()))
    ..registerLazySingleton(() => GetDoor(sl()))
    ..registerLazySingleton(() => GetEvent(sl()))
    ..registerLazySingleton(() => GetEventPayments(sl()))
    ..registerLazySingleton(() => GetEventViewer(sl(), sl()))
    ..registerLazySingleton(() => GetEvents(sl()))
    ..registerLazySingleton(() => GetParticipants(sl()))
    ..registerLazySingleton(() => GetReminderStats(sl()))
    ..registerLazySingleton(() => GetTickets(sl()))
    ..registerLazySingleton(() => InviteToEvent(sl()))
    ..registerLazySingleton(
      () => JoinEvent(sl(), () => sl<ProfileRepository>().current),
    )
    ..registerLazySingleton(() => LeaveEvent(sl()))
    ..registerLazySingleton(() => OpenEventInMaps(sl()))
    ..registerLazySingleton(() => OpenEventLink(sl()))
    ..registerLazySingleton(
      () => PayEvent(sl(), () => sl<ProfileRepository>().current),
    )
    ..registerLazySingleton(() => PickSponsorLogo(sl()))
    ..registerLazySingleton(() => RecordEventActivity(sl(), sl()))
    ..registerLazySingleton(() => RegisterAttendee(sl()))
    ..registerLazySingleton(() => RemoveAttendee(sl()))
    ..registerLazySingleton(() => SaveEvent(sl(), sl()))
    ..registerLazySingleton(() => ScanTicket(sl()))
    ..registerLazySingleton(() => ScheduleEventReminder(sl()))
    ..registerLazySingleton(() => SetEventAttendance(sl()))
    ..registerLazySingleton(() => ShareEventOutside(sl()))
    ..registerLazySingleton(() => WatchEvents(sl()))
    ..registerFactory(() => EventsBloc(getEvents: sl(), watchEvents: sl()))
    ..registerFactory(
      () => EventDetailBloc(
        getEvent: sl(),
        getViewer: sl(),
        getParticipants: sl(),
        watchEvents: sl(),
      ),
    )
    ..registerFactory(
      () => EventFormBloc(
        getEvent: sl(),
        getClub: sl(),
        getViewer: sl(),
        save: sl(),
        invite: sl(),
        findAthletes: sl(),
        pickLogo: sl(),
      ),
    )
    ..registerFactory(
      () => EventCheckInBloc(
        getEvents: sl(),
        getViewer: sl(),
        getDoor: sl(),
        checkIn: sl(),
        scan: sl(),
      ),
    )
    ..registerFactory(() => TicketsBloc(getTickets: sl(), watchEvents: sl()))
    ..registerFactory(
      () => EventManageBloc(
        getEvent: sl(),
        getPayments: sl(),
        getReminders: sl(),
        watchEvents: sl(),
      ),
    )
    // Uno solo: su aviso debe verse aunque se cierre la pantalla que lo
    // pidió (p. ej. al cancelar la inscripción y volver).
    ..registerLazySingleton(
      () => EventActionsBloc(
        join: sl(),
        leave: sl(),
        attendance: sl(),
        pay: sl(),
        cancel: sl(),
        register: sl(),
        remove: sl(),
        record: sl(),
        maps: sl(),
        calendar: sl(),
        reminder: sl(),
        link: sl(),
        share: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    );

  // ── Notificaciones ────────────────────────────────────────────────────
  sl
    ..registerLazySingleton<PushNotificationsDataSource>(
      () => pushNotifications ?? FakePushNotificationsDataSource(),
    )
    ..registerLazySingleton<LocalRemindersDataSource>(
      () => localReminders ?? FakeLocalRemindersDataSource(),
    )
    ..registerLazySingleton<NotificationsLocalDataSource>(
      () => notificationsLocal ?? SecureNotificationsLocalDataSource(),
    )
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () =>
          notificationsRemote ??
          FakeNotificationsRemoteDataSource(
            push: switch (sl<PushNotificationsDataSource>()) {
              final FakePushNotificationsDataSource push => push,
              _ => null,
            },
            arrivalAfter: notificationArrivalAfter,
          ),
      dispose: (r) {
        if (r is FakeNotificationsRemoteDataSource) r.dispose();
      },
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(
        remote: sl(),
        push: sl(),
        reminders: sl(),
        local: sl(),
        viewer: _viewer,
      ),
      dispose: (r) {
        if (r is NotificationsRepositoryImpl) r.dispose();
      },
    )
    ..registerLazySingleton(() => GetNotifications(sl()))
    ..registerLazySingleton(() => RefreshUnreadCount(sl()))
    ..registerLazySingleton(() => MarkNotificationRead(sl()))
    ..registerLazySingleton(() => MarkAllNotificationsRead(sl()))
    ..registerLazySingleton(() => DeleteNotification(sl()))
    ..registerLazySingleton(() => RestoreNotification(sl()))
    ..registerLazySingleton(() => WatchNotifications(sl()))
    ..registerLazySingleton(
      () => RunNotificationAction(
        sl(),
        getClub: sl(),
        answerRequest: sl(),
        getEvent: sl(),
        joinEvent: sl(),
        declineInvite: sl(),
      ),
    )
    ..registerLazySingleton(() => GetPushPermission(sl()))
    ..registerLazySingleton(() => RequestPushPermission(sl()))
    ..registerLazySingleton(() => RegisterDevice(sl()))
    ..registerLazySingleton(() => PendingDestination(sl()))
    ..registerLazySingleton(() => PermissionOffer(sl()))
    ..registerLazySingleton(() => CheckInitialOpen(sl()))
    ..registerLazySingleton(() => SyncReminders(sl(), now: clock))
    ..registerLazySingleton(() => WatchNotificationPrefs(sl()))
    ..registerLazySingleton(() => SaveNotificationPrefs(sl(), sl()))
    ..registerLazySingleton(() => WatchActivityDone(sl(), sl()))
    ..registerFactory(
      () => NotificationsInboxBloc(
        getPage: sl(),
        markRead: sl(),
        markAll: sl(),
        delete: sl(),
        restore: sl(),
        runAction: sl(),
        watch: sl(),
      ),
    )
    ..registerFactory(
      () => NotificationPermissionBloc(get: sl(), request: sl()),
    )
    // Uno solo: la campana, los avisos y la notificación tocada se ven en
    // toda la app, con o sin sesión.
    ..registerLazySingleton(
      () => NotificationsBloc(
        watch: sl(),
        watchActivity: sl(),
        refreshUnread: sl(),
        syncReminders: sl(),
        registerDevice: sl(),
        getPermission: sl(),
        offer: sl(),
        checkInitialOpen: sl(),
        watchPrefs: sl(),
        markRead: sl(),
      ),
      dispose: (bloc) => bloc.close(),
    );

  // ── Club ELSA y tienda (Penpot · 18) ─────────────────────────────────
  // Va al final: escucha sesiones, actividades, retos y eventos.
  sl
    ..registerLazySingleton<ClubElsaRemoteDataSource>(() {
      final remote = clubElsaRemote ?? FakeClubElsaRemoteDataSource(now: clock);
      // El simulador decide precios por plan como el backend: con los
      // derechos de pagos.
      if (remote is FakeClubElsaRemoteDataSource) {
        remote.pro ??= () => sl<HasEntitlement>()(ProFeature.clubBenefits);
      }
      return remote;
    })
    ..registerLazySingleton<ReferralShare>(
      () => referralShare ?? const UnavailableReferralShare(),
    )
    ..registerLazySingleton<ClubElsaRepository>(
      () => ClubElsaRepositoryImpl(remote: sl(), viewer: _viewer, share: sl()),
      dispose: (r) => (r as ClubElsaRepositoryImpl).dispose(),
    )
    ..registerLazySingleton(() => GetMyReferralCode(sl()))
    ..registerLazySingleton(() => PayOrderExternally(sl()))
    ..registerLazySingleton(() => ClubClock(clock))
    ..registerLazySingleton(() => ClubPlan(sl(), sl()))
    ..registerLazySingleton(() => WatchClubElsa(sl()))
    ..registerLazySingleton(() => GetClubBalance(sl()))
    ..registerLazySingleton(() => SyncClubBalance(sl()))
    ..registerLazySingleton(() => GetPointMovements(sl()))
    ..registerLazySingleton(() => GetClubRanking(sl(), sl()))
    ..registerLazySingleton(() => GetMissedPoints(sl()))
    ..registerLazySingleton(() => GetFreeRide(sl()))
    ..registerLazySingleton(() => ClaimFreeRide(sl(), sl(), clock))
    ..registerLazySingleton(() => GetRaceBonus(sl()))
    ..registerLazySingleton(() => IssueRaceBonus(sl(), sl(), clock))
    ..registerLazySingleton(() => GetReferrals(sl(), sl()))
    ..registerLazySingleton(() => ShareReferral(sl()))
    ..registerLazySingleton(() => GetCatalog(sl()))
    ..registerLazySingleton(() => GetProduct(sl()))
    ..registerLazySingleton(() => GetCart(sl()))
    ..registerLazySingleton(() => AddToCart(sl()))
    ..registerLazySingleton(() => RemoveFromCart(sl()))
    ..registerLazySingleton(() => ClearCart(sl()))
    ..registerLazySingleton(() => PreviewPoints(sl(), sl(), clock))
    ..registerLazySingleton(() => QuoteCart(sl()))
    ..registerLazySingleton(() => CheckoutCart(sl(), sl()))
    ..registerLazySingleton(() => PayOrder(sl(), sl(), clock))
    ..registerLazySingleton(() => CancelOrder(sl()))
    ..registerLazySingleton(() => GetOrders(sl()))
    ..registerLazySingleton(() => GetOrder(sl()))
    ..registerLazySingleton(() => RequestReturn(sl(), clock))
    // Uno solo: saldo y nivel en la pestaña Club, Inicio y Mi Perfil.
    ..registerLazySingleton(
      () => ClubBalanceBloc(
        getBalance: sl(),
        sync: sl(),
        watch: sl(),
        plan: sl(),
        watchSessions: sl(),
        watchActivities: sl(),
        watchChallenges: sl(),
        watchEvents: sl(),
        now: clock,
      ),
      dispose: (bloc) => bloc.close(),
    )
    ..registerFactory(
      () => PointsHistoryBloc(getMovements: sl(), getBalance: sl()),
    )
    ..registerFactory(() => ClubRankingBloc(getRanking: sl(), plan: sl()))
    ..registerFactory(() => MissedPointsBloc(getMissed: sl(), now: clock))
    ..registerFactory(
      () => StoreCatalogBloc(getCatalog: sl(), getCart: sl(), watch: sl()),
    )
    ..registerFactory(() => ProductBloc(getProduct: sl(), addToCart: sl()))
    ..registerFactory(
      () => CartBloc(
        getCart: sl(),
        remove: sl(),
        clear: sl(),
        preview: sl(),
        quote: sl(),
        checkout: sl(),
        watch: sl(),
      ),
    )
    ..registerFactory(() => OrdersBloc(getOrders: sl(), watch: sl()))
    ..registerFactory(
      () => OrderBloc(
        getOrder: sl(),
        pay: sl(),
        cancel: sl(),
        requestReturn: sl(),
        watch: sl(),
      ),
    )
    ..registerFactory(() => RaceBonusBloc(get: sl(), issue: sl()))
    ..registerFactory(() => LevelBenefitsBloc(getRide: sl(), claim: sl()))
    ..registerFactory(() => ReferralsBloc(get: sl(), share: sl()));
}

/// Quien tiene la sesión, como autor o miembro en el feed y los clubes.
PersonRef? _viewer() {
  final p = sl<ProfileRepository>().current;
  return p == null
      ? null
      : PersonRef(
          id: p.userId,
          name: p.personal.fullName,
          photoUrl: p.photoUrl,
        );
}
