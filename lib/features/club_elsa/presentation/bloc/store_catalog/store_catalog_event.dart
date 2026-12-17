part of 'store_catalog_bloc.dart';

sealed class StoreCatalogEvent {
  const StoreCatalogEvent();
}

final class StoreCatalogStarted extends StoreCatalogEvent {
  const StoreCatalogStarted();
}

/// `null` = «Todo».
final class StoreCategoryChanged extends StoreCatalogEvent {
  const StoreCategoryChanged(this.category);
  final ProductCategory? category;
}

final class _CartChanged extends StoreCatalogEvent {
  const _CartChanged(this.count);
  final int count;
}
