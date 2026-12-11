part of 'zones_bloc.dart';

sealed class ZonesEvent {
  const ZonesEvent();
}

/// Abre en el deporte y la métrica pedidos (o «Reintentar»).
final class ZonesStarted extends ZonesEvent {
  const ZonesStarted({
    this.sport = ProfileSport.cycling,
    this.metric = ZoneMetric.power,
  });
  final ProfileSport sport;
  final ZoneMetric metric;
}

/// Segmentado Ciclismo · Carrera · Natación.
final class ZonesSportChanged extends ZonesEvent {
  const ZonesSportChanged(this.sport);
  final ProfileSport sport;
}

/// Chips Potencia · Frecuencia cardiaca.
final class ZonesMetricChanged extends ZonesEvent {
  const ZonesMetricChanged(this.metric);
  final ZoneMetric metric;
}

/// «Editar zonas».
final class ZonesEditStarted extends ZonesEvent {
  const ZonesEditStarted();
}

/// Escribió el umbral de referencia: las zonas se recalculan.
final class ZonesThresholdChanged extends ZonesEvent {
  const ZonesThresholdChanged(this.text);
  final String text;
}

/// Escribió dónde termina la zona [index] (la siguiente empieza después).
final class ZonesEndChanged extends ZonesEvent {
  const ZonesEndChanged(this.index, this.text);
  final int index;
  final String text;
}

/// «Guardar».
final class ZonesSubmitted extends ZonesEvent {
  const ZonesSubmitted();
}

/// Confirmó «Restablecer» en el diálogo.
final class ZonesResetConfirmed extends ZonesEvent {
  const ZonesResetConfirmed();
}
