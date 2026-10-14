class PageResult<T> {
  const PageResult({
    required this.data,
    required this.page,
    required this.perPage,
    required this.total,
  });

  final List<T> data;
  final int page;
  final int perPage;
  final int total;

  bool get hayMas => page * perPage < total;
}
