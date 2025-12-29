class Paged<T> {
  final List<T> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;

  Paged({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
  });

  factory Paged.fromJson(
    Map<String, dynamic> j,
    T Function(Object? raw) parseItem,
  ) {
    final content = (j["content"] as List? ?? []).map(parseItem).toList();
    return Paged<T>(
      content: content,
      pageNumber: (j["number"] as num? ?? 0).toInt(),
      pageSize: (j["size"] as num? ?? 20).toInt(),
      totalElements: (j["totalElements"] as num? ?? 0).toInt(),
      totalPages: (j["totalPages"] as num? ?? 1).toInt(),
    );
  }
}
