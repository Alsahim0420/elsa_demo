import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_store.dart';
import '../../domain/services/club_elsa_rules.dart';
import '../bloc/club_balance/club_balance_bloc.dart';
import '../bloc/club_status.dart';
import '../bloc/product/product_bloc.dart';
import '../widgets/club_elsa_texts.dart';

/// Detalle del producto (CLB-015): precio de lista, descuento de nivel, tu
/// precio, cuánto se puede pagar con puntos, talla y «Agregar al carrito».
class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.args, this.onToggleTheme});

  final ProductArgs args;
  final VoidCallback? onToggleTheme;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _shownAdded = 0;

  ProductArgs get args => widget.args;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocProvider(
      create: (_) =>
          sl<ProductBloc>()
            ..add(ProductStarted(args.id, product: args.product)),
      child: BlocConsumer<ProductBloc, ProductState>(
        listenWhen: (a, b) =>
            a.addedId != b.addedId || a.failureId != b.failureId,
        listener: (context, state) {
          // [addedId] y [failureId] suben por separado: se ve cuál cambió
          // comparando con lo último mostrado.
          final added = state.addedId != _shownAdded;
          _shownAdded = state.addedId;
          showElsaToast(
            context,
            message: added ? s.storeAdded : s.clubFailure(state.failure),
            status: added ? ElsaStatus.success : ElsaStatus.danger,
            actionLabel: added ? s.storeSeeCartShort : null,
            onAction: added
                ? () => Navigator.of(context).pushNamed(AppRoutes.cart)
                : null,
          );
        },
        builder: (context, state) => ElsaPageScaffold(
          title: state.product?.name ?? s.storeTitle,
          onToggleTheme: widget.onToggleTheme,
          body: switch (state.status) {
            ClubStatus.initial || ClubStatus.loading => const Column(
              children: [ElsaSkeleton(height: 200), ElsaSkeletonListItem()],
            ),
            ClubStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.clubElsaErrorTitle,
              message: s.clubFailure(state.failure),
              actionLabel: s.retry,
              onAction: () =>
                  context.read<ProductBloc>().add(ProductStarted(args.id)),
            ),
            ClubStatus.ready => _Detail(state: state),
          },
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.state});

  final ProductState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final p = state.product!;
    final club = sl<ClubBalanceBloc>().state;
    final level = club.level;
    final pro = club.pro;
    final price = PriceRules.unitPrice(p, pro: pro, level: level);
    final cap = PriceRules.unitCap(p, price);
    final discount = p.own ? PriceRules.levelDiscount(level, pro: pro) : 0;
    final bloc = context.read<ProductBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: c.bgSurfaceRaised,
            borderRadius: ElsaRadius.lgAll,
          ),
          child: Icon(
            productIcon(p.category),
            size: ElsaSize.iconXl,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (p.brand != null)
          Text(
            p.brand!.name.toUpperCase(),
            style: t.labelCaps.copyWith(color: c.textSecondary),
          ),
        Text(p.name, style: t.titleSection),
        if (p.description.isNotEmpty) ...[
          const SizedBox(height: ElsaSpace.space2),
          Text(p.description, style: t.bodySm),
        ],
        const SizedBox(height: ElsaSpace.space4),
        ElsaCartSummary(
          lines: [
            ElsaSummaryLine(s.storeListPrice, s.eventMoney(p.listPrice)),
            if (discount > 0)
              ElsaSummaryLine(
                s.storeLevelDiscount(discount),
                '- ${s.eventMoney(p.listPrice - price)}',
                highlight: true,
              )
            else if (price < p.listPrice)
              ElsaSummaryLine(
                s.storeProPrice,
                '- ${s.eventMoney(p.listPrice - price)}',
                highlight: true,
              ),
          ],
          totalLabel: s.storeYourPrice,
          total: s.eventMoney(price),
          note: s.storeCanPayWithPoints(
            cap,
            (cap * 100 / price).round(),
            cap ~/ PriceConstants.pointValue,
          ),
        ),
        if (p.brand != null) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaNotice(
            message: s.storeBrandPoints(p.brand!.name),
            kind: ElsaNoticeKind.info,
          ),
        ],
        if (p.sizes.isNotEmpty) ...[
          const SizedBox(height: ElsaSpace.space4),
          Text(s.storeSize, style: t.titleMd),
          const SizedBox(height: ElsaSpace.space2),
          Wrap(
            spacing: ElsaSpace.space2,
            runSpacing: ElsaSpace.space2,
            children: [
              for (final size in p.sizes)
                ElsaChip(
                  label: size,
                  selected: state.size == size,
                  onSelected: (_) => bloc.add(ProductSizeSelected(size)),
                ),
            ],
          ),
          if (state.sizeError != null) ...[
            const SizedBox(height: ElsaSpace.space1),
            Text(
              s.fieldError(state.sizeError)!,
              style: t.caption.copyWith(color: c.statusDangerFg),
            ),
          ],
        ],
        const SizedBox(height: ElsaSpace.space4),
        Text(
          p.physical ? s.storeShipping : s.storeNoShipping,
          style: t.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: ElsaSpace.space4),
        ElsaButton(
          label: p.soldOut ? s.storeSoldOut : s.storeAddToCart,
          icon: ElsaIcons.shoppingCart,
          expand: true,
          loading: state.adding,
          onPressed: p.soldOut || state.adding
              ? null
              : () => bloc.add(const ProductAddRequested()),
        ),
      ],
    );
  }
}
