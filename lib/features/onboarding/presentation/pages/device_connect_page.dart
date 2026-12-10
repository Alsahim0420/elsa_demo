import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/integration.dart';
import '../bloc/device_connect/device_connect_bloc.dart';
import '../widgets/onboarding_texts.dart';

/// `ONB-009 · Pantalla de dispositivo` («Último paso · Conecta tu reloj o
/// app») abierta desde «Sincroniza tus dispositivos» en Primeros pasos:
/// «Continuar» y «Después» vuelven a Inicio.
///
/// Al abrir la app es la última página de `OnboardingPage` (si falta
/// conectar algo), que usa [DeviceConnectBody] y [DeviceConnectActions].
class DeviceConnectPage extends StatelessWidget {
  const DeviceConnectPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return BlocProvider(
      create: (_) => sl<DeviceConnectBloc>(),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: c.bgCanvas,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ElsaSize.formMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          ElsaSpace.space4,
                          ElsaSpace.space6,
                          ElsaSpace.space4,
                          ElsaSpace.space6,
                        ),
                        child: DeviceConnectBody(),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ElsaSpace.space4,
                        0,
                        ElsaSpace.space4,
                        ElsaSpace.space6,
                      ),
                      child: DeviceConnectActions(
                        onFinish: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Contenido de la pantalla de dispositivo (lee [DeviceConnectBloc]).
class DeviceConnectBody extends StatelessWidget {
  const DeviceConnectBody({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final state = context.watch<DeviceConnectBloc>().state;
    final bloc = context.read<DeviceConnectBloc>();
    final failure = state.failure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.deviceOverline.toUpperCase(),
          style: t.labelCaps.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space2),
        Semantics(
          header: true,
          child: Text(s.deviceTitle, style: t.titleSection),
        ),
        const SizedBox(height: ElsaSpace.space2),
        if (state.pendingDestination != null)
          ElsaNotice(
            kind: ElsaNoticeKind.success,
            message: s.deviceDestination(state.pendingDestination!),
          )
        else
          Text(
            s.deviceSubtitle,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
        const SizedBox(height: ElsaSpace.space6),
        for (final i in state.available) ...[
          if (i != state.available.first)
            const SizedBox(height: ElsaSpace.space4),
          ElsaDeviceRow(
            name: s.integrationName(i),
            logoImage: integrationLogo(i),
            connected: state.statusOf(i) == ConnectionStatus.connected,
            onChanged: state.connecting.contains(i)
                ? null
                : (v) => bloc.add(DeviceToggled(i, connected: v)),
          ),
        ],
        if (state.healthDenied) ...[
          const SizedBox(height: ElsaSpace.space6),
          ElsaNotice(
            kind: ElsaNoticeKind.warning,
            message: s.healthPermissionDenied,
          ),
          const SizedBox(height: ElsaSpace.space2),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ElsaTextLink(
              label: s.openSettings,
              onPressed: () =>
                  bloc.add(const DevicePermissionSettingsRequested()),
            ),
          ),
        ],
        if (failure != null) ...[
          const SizedBox(height: ElsaSpace.space6),
          ElsaNotice(
            kind: ElsaNoticeKind.danger,
            message: s.onboardingFailure(
              failure,
              integration: state.failedIntegration,
            ),
          ),
        ],
      ],
    );
  }
}

/// «Continuar» (con algún dispositivo conectado) y «Después».
class DeviceConnectActions extends StatelessWidget {
  const DeviceConnectActions({
    super.key,
    required this.onFinish,
    this.saving = false,
  });

  final VoidCallback onFinish;

  /// Guardando al terminar: botones en carga y deshabilitados.
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<DeviceConnectBloc>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.hasConnected) ...[
          ElsaButton(
            label: s.continueLabel,
            expand: true,
            loading: saving,
            onPressed: saving ? null : onFinish,
          ),
          const SizedBox(height: ElsaSpace.space2),
        ],
        ElsaButton(
          label: s.deviceLater,
          variant: ElsaButtonVariant.outlineNeutral,
          expand: true,
          loading: saving && !state.hasConnected,
          onPressed: saving ? null : onFinish,
        ),
      ],
    );
  }
}
