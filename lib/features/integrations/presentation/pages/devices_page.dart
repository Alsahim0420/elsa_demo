import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/integration_connection.dart';
import '../../domain/entities/integration_provider.dart';
import '../bloc/devices/devices_bloc.dart';
import '../widgets/integrations_texts.dart';

/// `ACT-003 · Dispositivos`: un `Ítem de dispositivo (SD 11.14)` por
/// proveedor. Apple Health pasa antes por la explicación del permiso
/// (ACT-006); el resto, por la autorización web y su vuelta (ACT-004).
class DevicesPage extends StatelessWidget {
  const DevicesPage({super.key, this.onToggleTheme, this.now});

  final VoidCallback? onToggleTheme;

  /// Hora para «Última sincronización: hoy…» (pruebas).
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<DevicesBloc>()..add(const DevicesStarted()),
    child: _DevicesView(onToggleTheme: onToggleTheme, now: now ?? DateTime.now),
  );
}

class _DevicesView extends StatelessWidget {
  const _DevicesView({required this.now, this.onToggleTheme});

  final VoidCallback? onToggleTheme;
  final DateTime Function() now;

  void _notify(BuildContext context, DevicesState state) {
    final s = context.strings;
    final p = state.noticeProvider;
    if (p == null) return;
    final name = providerName(s, p);
    switch (state.notice) {
      case DevicesNotice.synced:
        showElsaToast(
          context,
          message: s.integrationSynced(name, state.completedSessions),
        );
      case DevicesNotice.syncFailed:
        showElsaToast(
          context,
          message: s.integrationSyncError(name),
          status: ElsaStatus.danger,
        );
      case DevicesNotice.connectFailed:
        showElsaToast(
          context,
          message: s.integrationConnectError(name),
          status: ElsaStatus.danger,
        );
      case DevicesNotice.unlinked:
        showElsaToast(context, message: s.integrationUnlinked(name));
      case DevicesNotice.permissionDenied:
        showElsaToast(
          context,
          message: s.healthPermissionDenied,
          status: ElsaStatus.warning,
        );
      case DevicesNotice.none:
        break;
    }
  }

  void _openOAuthReturn(BuildContext context, DevicesState state) {
    final o = state.oauth;
    if (o == null) return;
    Navigator.of(context).pushNamed(
      AppRoutes.oauthReturn,
      arguments: OAuthReturnArgs(
        o.provider,
        linkedElsewhere: o.linkedElsewhere,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<DevicesBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<DevicesBloc, DevicesState>(
          listenWhen: (a, b) => a.noticeId != b.noticeId,
          listener: _notify,
        ),
        BlocListener<DevicesBloc, DevicesState>(
          listenWhen: (a, b) => a.oauthId != b.oauthId,
          listener: _openOAuthReturn,
        ),
      ],
      child: BlocBuilder<DevicesBloc, DevicesState>(
        builder: (context, state) => ElsaPageScaffold(
          title: s.devicesTitle,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            DevicesStatus.loading => Semantics(
              label: s.loading,
              child: const Column(
                children: [
                  ElsaSkeletonListItem(),
                  SizedBox(height: ElsaSpace.space4),
                  ElsaSkeletonListItem(),
                  SizedBox(height: ElsaSpace.space4),
                  ElsaSkeletonListItem(),
                ],
              ),
            ),
            DevicesStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.devicesErrorTitle,
              message: s.devicesLoadError,
              actionLabel: s.retry,
              onAction: () => bloc.add(const DevicesRetried()),
            ),
            DevicesStatus.ready => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final c in state.connections) ...[
                  if (c != state.connections.first)
                    const SizedBox(height: ElsaSpace.space3),
                  _DeviceItem(connection: c, now: now()),
                ],
              ],
            ),
          },
        ),
      ),
    );
  }
}

/// Un proveedor: estado, última sincronización y acciones según ACT-003.
class _DeviceItem extends StatelessWidget {
  const _DeviceItem({required this.connection, required this.now});

  final IntegrationConnection connection;
  final DateTime now;

  IntegrationProvider get provider => connection.provider;

  /// Conectar: Apple Health explica el permiso; el resto autoriza en web.
  void _connect(BuildContext context) {
    if (provider.isHealth) {
      Navigator.of(context).pushNamed(AppRoutes.healthPermission);
    } else {
      context.read<DevicesBloc>().add(DevicesConnectRequested(provider));
    }
  }

  void _reconnect(BuildContext context) {
    if (connection.status == IntegrationStatus.permissionDenied) {
      context.read<DevicesBloc>().add(DevicesSettingsRequested(provider));
    } else {
      _connect(context);
    }
  }

  /// Desconectar pide confirmación (texto propuesto).
  Future<void> _disconnect(BuildContext context) async {
    final s = context.strings;
    final bloc = context.read<DevicesBloc>();
    final name = providerName(s, provider);
    final ok = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: s.integrationDisconnectTitle(name),
        message: s.integrationDisconnectMessage(name),
        primaryLabel: s.integrationDisconnect,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (ok ?? false) bloc.add(DevicesDisconnectConfirmed(provider));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<DevicesBloc>();
    final status = connection.status;
    final busy =
        status == IntegrationStatus.connecting ||
        status == IntegrationStatus.syncing;
    final syncNow = ElsaDeviceAction(
      label: s.integrationSyncNow,
      onPressed: () => bloc.add(DevicesSyncRequested(provider)),
    );
    final reconnect = ElsaDeviceAction(
      label: s.integrationReconnect,
      onPressed: () => _reconnect(context),
    );
    final actions = switch (status) {
      IntegrationStatus.disconnected => [
        ElsaDeviceAction(
          label: s.integrationConnect,
          onPressed: () => _connect(context),
        ),
      ],
      IntegrationStatus.connecting => [
        ElsaDeviceAction(label: s.integrationConnecting),
      ],
      IntegrationStatus.syncing => [
        ElsaDeviceAction(label: s.integrationSyncing),
      ],
      IntegrationStatus.connected => [
        syncNow,
        ElsaDeviceAction(
          label: s.integrationDisconnect,
          onPressed: () => _disconnect(context),
        ),
      ],
      IntegrationStatus.error => [syncNow],
      IntegrationStatus.permissionDenied ||
      IntegrationStatus.reconnectRequired => [reconnect],
    };
    final lastSync = connection.lastSyncAt;
    return ElsaDeviceItem(
      name: providerName(s, provider),
      logoImage: providerLogo(provider),
      connected: status.isLinked || status == IntegrationStatus.connecting,
      onToggle: busy ? null : (on) => _toggle(context, on),
      statusLabel: statusLabel(s, status),
      status: statusColor(status),
      detail:
          lastSync != null &&
              (status == IntegrationStatus.connected ||
                  status == IntegrationStatus.error)
          ? s.integrationLastSync(lastSync, now)
          : null,
      actions: actions,
    );
  }

  /// Encender conecta (o reconecta); apagar pide confirmación.
  void _toggle(BuildContext context, bool on) {
    if (!on) {
      _disconnect(context);
    } else if (status == IntegrationStatus.disconnected) {
      _connect(context);
    } else if (!status.isLinked) {
      _reconnect(context);
    }
  }

  IntegrationStatus get status => connection.status;
}
