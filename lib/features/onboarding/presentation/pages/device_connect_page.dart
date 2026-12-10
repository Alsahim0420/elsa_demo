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
/// app»).
///
/// En la entrada a la app ([fromHome] en `false`), «Continuar» o «Después»
/// terminan la entrada y la redirección lleva a Inicio. Desde «Sincroniza
/// tus dispositivos» en Primeros pasos, ambos solo vuelven a Inicio.
class DeviceConnectPage extends StatelessWidget {
  const DeviceConnectPage({super.key, this.fromHome = false});

  final bool fromHome;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<DeviceConnectBloc>(),
    child: _DeviceConnectView(fromHome: fromHome),
  );
}

class _DeviceConnectView extends StatelessWidget {
  const _DeviceConnectView({required this.fromHome});

  final bool fromHome;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final state = context.watch<DeviceConnectBloc>().state;
    final bloc = context.read<DeviceConnectBloc>();

    void finish() => fromHome
        ? Navigator.of(context).maybePop()
        : bloc.add(const DeviceEntryFinished());

    final failure = state.failure;

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ElsaSize.formMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      ElsaSpace.space4,
                      ElsaSpace.space6,
                      ElsaSpace.space4,
                      ElsaSpace.space6,
                    ),
                    child: Column(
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
                            message: s.deviceDestination(
                              state.pendingDestination!,
                            ),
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
                            connected:
                                state.statusOf(i) == ConnectionStatus.connected,
                            onChanged:
                                state.connecting.contains(i) || state.isSaving
                                ? null
                                : (v) =>
                                      bloc.add(DeviceToggled(i, connected: v)),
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
                              onPressed: () => bloc.add(
                                const DevicePermissionSettingsRequested(),
                              ),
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
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ElsaSpace.space4,
                    0,
                    ElsaSpace.space4,
                    ElsaSpace.space6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.hasConnected) ...[
                        ElsaButton(
                          label: s.continueLabel,
                          expand: true,
                          loading: state.isSaving,
                          onPressed: state.isSaving ? null : finish,
                        ),
                        const SizedBox(height: ElsaSpace.space2),
                      ],
                      ElsaButton(
                        label: s.deviceLater,
                        variant: ElsaButtonVariant.outlineNeutral,
                        expand: true,
                        loading: state.isSaving && !state.hasConnected,
                        onPressed: state.isSaving ? null : finish,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
