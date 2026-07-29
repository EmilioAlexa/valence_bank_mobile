class PageRequest {
  const PageRequest({this.page = 1, this.pageSize = 10});

  final int page;
  final int pageSize;

  Map<String, dynamic> toQueryParameters() {
    return {'page': page, 'pageSize': pageSize};
  }
}
