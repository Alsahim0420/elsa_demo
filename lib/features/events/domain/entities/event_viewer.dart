/// Lo que la persona puede hacer con eventos en general: el staff de ELSA
/// pone precio, QR y enlace externo (EVT-004) y valida entradas (EVT-026).
class EventViewer {
  const EventViewer({this.elsaStaff = false, this.premium = false});

  final bool elsaStaff;
  final bool premium;
}
