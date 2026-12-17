import 'club_elsa.dart';
import 'club_store.dart';

/// Cambio que deben ver a la vez la pestaña Club ELSA, Inicio, Mi Perfil, la
/// tienda, el carrito y los pedidos.
sealed class ClubElsaChange {
  const ClubElsaChange();
}

/// Saldo y nivel nuevos, tal como los respondió el servidor.
final class ClubBalanceChanged extends ClubElsaChange {
  const ClubBalanceChanged(this.balance);
  final ClubBalance balance;
}

final class ClubCartChanged extends ClubElsaChange {
  const ClubCartChanged(this.cart);
  final Cart cart;
}

final class ClubOrderUpdated extends ClubElsaChange {
  const ClubOrderUpdated(this.order);
  final Order order;
}
