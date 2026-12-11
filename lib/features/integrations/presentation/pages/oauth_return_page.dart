import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/oauth_return/oauth_return_bloc.dart';
import '../widgets/integrations_texts.dart';

/// `ACT-004 · Vuelta de OAuth`: `Estado de pantalla (SD 12.2)` de éxito
/// («STRAVA CONECTADO!», sin botones) o de error («ERROR DE CONEXION» con
/// «Reintentar» y «VOLVER AL PERFIL»). Al terminar de sincronizar vuelve
/// sola a Dispositivos con un aviso (propuesto).
class OAuthReturnPage extends StatelessWidget {
  const OAuthReturnPage({super.key, required this.args});

  final OAuthReturnArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<OAuthReturnBloc>(param1: args.provider, param2: args.linkedElsewhere)
          ..add(const OAuthReturnStarted()),
    child: const _OAuthReturnView(),
  );
}

class _OAuthReturnView extends StatelessWidget {
  const _OAuthReturnView();

  void _finish(BuildContext context, OAuthReturnState state) {
    final s = context.strings;
    final name = providerName(s, state.provider);
    if (state.status == OAuthReturnStatus.synced) {
      showElsaToast(
        context,
        message: s.integrationSynced(name, state.completedSessions),
      );
    } else {
      showElsaToast(
        context,
        message: s.integrationSyncError(name),
        status: ElsaStatus.danger,
      );
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<OAuthReturnBloc>();
    return BlocConsumer<OAuthReturnBloc, OAuthReturnState>(
      listenWhen: (a, b) =>
          a.status != b.status &&
          (b.status == OAuthReturnStatus.synced ||
              b.status == OAuthReturnStatus.syncFailed),
      listener: _finish,
      builder: (context, state) {
        final name = providerName(s, state.provider);
        return Scaffold(
          backgroundColor: context.elsaColors.bgCanvas,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ElsaSize.formMaxWidth,
                  ),
                  child: state.isSuccess
                      ? ElsaScreenState(
                          kind: ElsaScreenStateKind.success,
                          title: s.oauthSuccessTitle(name),
                          message: s.oauthSuccessMessage(name),
                        )
                      : ElsaScreenState(
                          kind: ElsaScreenStateKind.error,
                          title: s.oauthErrorTitle,
                          message: state.linkedElsewhere
                              ? s.oauthLinkedElsewhere(name)
                              : s.integrationConnectError(name),
                          actionLabel: s.retry,
                          onAction: state.status == OAuthReturnStatus.retrying
                              ? null
                              : () => bloc.add(const OAuthReturnRetried()),
                          secondaryLabel: s.oauthBackToProfile,
                          onSecondary: () => Navigator.of(context)
                              .pushNamedAndRemoveUntil(
                                AppRoutes.home,
                                (_) => false,
                                arguments: const HomeArgs(tab: HomeTab.profile),
                              ),
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
