/// Una página de una lista con cursor. Sin [nextCursor] no hay más.
class CursorPage<T> {
  const CursorPage({this.items = const [], this.nextCursor});

  final List<T> items;
  final String? nextCursor;

  bool get hasMore => nextCursor != null;
}
