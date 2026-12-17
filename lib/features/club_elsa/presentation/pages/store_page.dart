import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_elsa.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../bloc/club_balance/club_balance_bloc.dart';
import '../bloc/club_status.dart';
import '../bloc/store_catalog/store_catalog_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Precio de un producto para la persona, listo para [ElsaPointsPrice].
ElsaPointsPrice productPrice(
  BuildContext context,
  Product p, {
  required bool pro,
  required ClubLevel level,
  bool large = false,
}) {
  final s = context.strings;
  final price = PriceRules.unitPrice(p, pro: pro, level: level);
  final cap = PriceRules.unitCap(p, price);
  final discounted = price < p.listPrice;
  return ElsaPointsPrice(
    price: s.eventMoney(price),
    listPrice: discounted ? s.eventMoney(p.listPrice) : null,
    discount: discounted
        ? s.storeDiscount(((p.listPrice - price) * 100 / p.listPrice).round())
        : null,
    points: s.storePointsUpTo(cap ~/ PriceConstants.pointValue),
    large: large,
  );
}

/// Tienda ELSA (CLB-015): plan y nivel, categorías y productos. Con la
/// tienda apagada, «no disponible».
class StorePage extends StatelessWidget {
  const StorePage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<ClubBalanceBloc>()),
        BlocProvider(
          create: (_) =>
              sl<StoreCatalogBloc>()..add(const StoreCatalogStarted()),
        ),
      ],
      child: BlocBuilder<ClubBalanceBloc, ClubBalanceState>(
        builder: (context, club) =>
            BlocBuilder<StoreCatalogBloc, StoreCatalogState>(
              builder: (context, state) => ElsaPageScaffold(
                title: s.storeTitle,
                onToggleTheme: onToggleTheme,
                trailing: ElsaIconButton(
                  icon: ElsaIcons.receipt,
                  semanticLabel: s.ordersTitle,
                  onPressed: () => nav.pushNamed(AppRoutes.orders),
                ),
                body: !club.storeEnabled
                    ? ElsaScreenState(
                        kind: ElsaScreenStateKind.empty,
                        icon: ElsaIcons.storefront,
                        title: s.storeDisabledTitle,
                        message: s.storeDisabledMessage,
                      )
                    : _Catalog(club: club, state: state),
              ),
            ),
      ),
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.club, required this.state});

  final ClubBalanceState club;
  final StoreCatalogState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final nav = Navigator.of(context);
    final level = club.level;
    final bloc = context.read<StoreCatalogBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.storePlanLine(
            club.pro,
            level.number,
            PriceRules.levelDiscount(level, pro: club.pro),
          ),
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaChipTabs<ProductCategory?>(
          options: {
            null: s.productCategory(null),
            for (final x in ProductCategory.values) x: s.productCategory(x),
          },
          selected: state.category,
          semanticLabel: s.storeTitle,
          onChanged: (x) => bloc.add(StoreCategoryChanged(x)),
        ),
        const SizedBox(height: ElsaSpace.space3),
        ElsaNotice(
          message: s.storePayUpTo(PriceRules.capPercent),
          kind: ElsaNoticeKind.info,
        ),
        if (!club.pro) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaNotice(message: s.clubElsaFreemiumCap, kind: ElsaNoticeKind.info),
        ],
        const SizedBox(height: ElsaSpace.space4),
        switch (state.status) {
          ClubStatus.initial || ClubStatus.loading => const Column(
            children: [ElsaSkeletonListItem(), ElsaSkeletonListItem()],
          ),
          ClubStatus.failure => ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: s.clubElsaErrorTitle,
            message: s.storeError,
            actionLabel: s.retry,
            onAction: () => bloc.add(const StoreCatalogStarted()),
          ),
          ClubStatus.ready when state.products.isEmpty => ElsaScreenState(
            kind: ElsaScreenStateKind.empty,
            title: s.storeEmpty,
            message: '',
          ),
          ClubStatus.ready => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in state.products) ...[
                ElsaProductCard(
                  name: p.name,
                  caption: p.brand?.name ?? s.productCategory(p.category),
                  icon: productIcon(p.category),
                  badge: p.soldOut ? s.storeSoldOut : null,
                  price: productPrice(context, p, pro: club.pro, level: level),
                  onTap: () => nav.pushNamed(
                    AppRoutes.product,
                    arguments: ProductArgs(p.id, product: p),
                  ),
                ),
                const SizedBox(height: ElsaSpace.space2),
              ],
            ],
          ),
        },
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: s.storeSeeCart(state.cartCount),
          icon: ElsaIcons.shoppingCart,
          expand: true,
          onPressed: () => nav.pushNamed(AppRoutes.cart),
        ),
      ],
    );
  }
}
