class PageRequest {
  const PageRequest({this.page = 1, this.pageSize = 10});

  final int page;
  final int pageSize;

  factory PageRequest.fromJson(Map<String, dynamic> json) {
    return PageRequest(
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'page': page, 'pageSize': pageSize};
  }

  Map<String, dynamic> toQueryParameters() => toJson();

  PageRequest copyWith({int? page, int? pageSize}) {
    return PageRequest(
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}
