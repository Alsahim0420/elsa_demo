import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/integration_connection.dart';
import '../../domain/entities/integration_provider.dart';

/// Nombre del proveedor tal como está en Penpot.
String providerName(AppStrings s, IntegrationProvider p) => switch (p) {
  IntegrationProvider.garmin => s.integrationGarmin,
  IntegrationProvider.strava => s.integrationStrava,
  IntegrationProvider.polar => s.integrationPolar,
  IntegrationProvider.wahoo => s.integrationWahoo,
  IntegrationProvider.hammerhead => s.integrationHammerhead,
  IntegrationProvider.appleHealth => s.integrationAppleHealth,
};

/// Logo de 48 («logo 48» en Penpot). Hammerhead y Apple Health aún no
/// tienen logo: se ve el cuadro gris del componente.
ImageProvider? providerLogo(IntegrationProvider p) => switch (p) {
  IntegrationProvider.garmin => const AssetImage(
    'assets/integrations/garmin.png',
  ),
  IntegrationProvider.strava => const AssetImage(
    'assets/integrations/strava.png',
  ),
  IntegrationProvider.polar => const AssetImage(
    'assets/integrations/polar.png',
  ),
  IntegrationProvider.wahoo => const AssetImage(
    'assets/integrations/wahoo.png',
  ),
  IntegrationProvider.hammerhead || IntegrationProvider.appleHealth => null,
};

/// Texto del `Badge` de cada estado (ACT-003).
String statusLabel(AppStrings s, IntegrationStatus status) => switch (status) {
  IntegrationStatus.disconnected => s.integrationDisconnected,
  IntegrationStatus.connecting => s.integrationConnecting,
  IntegrationStatus.syncing => s.integrationSyncing,
  IntegrationStatus.connected => s.integrationConnected,
  IntegrationStatus.error => s.integrationError,
  IntegrationStatus.permissionDenied => s.integrationPermissionDenied,
  IntegrationStatus.reconnectRequired => s.integrationReconnectRequired,
};

/// Color del `Badge`: info sin conectar o en curso, éxito conectado,
/// peligro con error y advertencia cuando hay que volver a conectar.
ElsaStatus statusColor(IntegrationStatus status) => switch (status) {
  IntegrationStatus.disconnected ||
  IntegrationStatus.connecting ||
  IntegrationStatus.syncing => ElsaStatus.info,
  IntegrationStatus.connected => ElsaStatus.success,
  IntegrationStatus.error => ElsaStatus.danger,
  IntegrationStatus.permissionDenied ||
  IntegrationStatus.reconnectRequired => ElsaStatus.warning,
};
