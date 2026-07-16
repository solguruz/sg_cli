import 'package:intl/intl.dart';
import 'package:max_arch/core/constants/constants.dart';

class PaginationData<T> {
  int? limit;
  int? offset;
  int? total;
  String? search;
  DateTime? date;
  List<T>? list;

  PaginationData({
    this.limit,
    this.offset,
    this.total,
    this.search = "",
    this.list,
    this.date,
  });

  PaginationData copyWith({
    int? limit,
    int? offset,
    int? total,
    String? search,
    DateTime? date,
  }) {
    return PaginationData(
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      total: total ?? this.total,
      search: search ?? this.search,
      date: date ?? this.date,
    );
  }

  PaginationData.initial({
    this.limit = kPaginationLimit,
    this.search,
    this.date,
  }) {
    if (limit == null) return;
    offset = 0 - limit!;
    total = 0;
  }

  PaginationData.unlimited({
    this.search,
    this.date,
  }) {
    limit = null;
    offset = null;
  }

  void clearData() => list = null;

  bool get canLoadMore {
    if (limit == null || offset == null || total == null) return false;
    return (offset ?? 0) + (limit ?? 0) < (total ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {
      "limit": limit,
      "offset": (offset ?? 0) + (limit ?? 0),
      if (search != null) "search": search,
      if (date != null) "date": DateFormat("yyyy-MM-dd").format(date!),
    };
  }

  factory PaginationData.fromJson(Map<String, dynamic> json) {
    return PaginationData(
      limit: json['limit'],
      offset: json['offset'],
      total: json['total'],
      search: json['search'],
    );
  }
}
