import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/integration_provider.dart';
import '../bloc/health_permission/health_permission_bloc.dart';
import '../widgets/integrations_texts.dart';

/// `ACT-006 · Permiso de salud`: qué se lee y «Continuar», que pide el
/// permiso del sistema. Conectado o negado, vuelve a Dispositivos, donde se
/// ve el estado («Conectado» o «Permiso denegado» con «Reconectar»).
class HealthPermissionPage extends StatelessWidget {
  const HealthPermissionPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<HealthPermissionBloc>(),
    child: _HealthView(onToggleTheme: onToggleTheme),
  );
}

class _HealthView extends StatelessWidget {
  const _HealthView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  void _done(BuildContext context, HealthPermissionState state) {
    final s = context.strings;
    final name = providerName(s, IntegrationProvider.appleHealth);
    switch (state.status) {
      case HealthPermissionStatus.connected:
        showElsaToast(
          context,
          message: s.integrationSynced(name, state.completedSessions),
        );
      case HealthPermissionStatus.denied:
        showElsaToast(
          context,
          message: s.healthPermissionDenied,
          status: ElsaStatus.warning,
        );
      case HealthPermissionStatus.failed:
        showElsaToast(
          context,
          message: s.integrationConnectError(name),
          status: ElsaStatus.danger,
        );
      case HealthPermissionStatus.idle || HealthPermissionStatus.requesting:
        return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    return BlocConsumer<HealthPermissionBloc, HealthPermissionState>(
      listenWhen: (a, b) => a.attempt != b.attempt,
      listener: _done,
      builder: (context, state) {
        final requesting = state.status == HealthPermissionStatus.requesting;
        return ElsaPageScaffold(
          title: s.healthTitle,
          onToggleTheme: onToggleTheme,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaDeviceRow(
                name: providerName(s, IntegrationProvider.appleHealth),
                connected: false,
                onChanged: null,
                logoImage: providerLogo(IntegrationProvider.appleHealth),
              ),
              const SizedBox(height: ElsaSpace.space4),
              Text(s.healthHistory, style: t.bodyMd),
              const SizedBox(height: ElsaSpace.space3),
              Text(
                s.healthReads,
                style: t.bodySm.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          actions: [
            ElsaButton(
              label: s.continueLabel,
              loading: requesting,
              expand: true,
              onPressed: () => context.read<HealthPermissionBloc>().add(
                const HealthContinuePressed(),
              ),
            ),
          ],
        );
      },
    );
  }
}
