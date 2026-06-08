import 'package:max_arch/core/models/pagination_data_model.dart';
import 'package:max_arch/core/models/response/base_response_model.dart';

class ListResponse<I> extends BaseResponseModel {
  final String? message;
  final PaginationData<I>? paginationData;
  final bool isSuccess;
  final int? statusCode;

  bool get hasError => !isSuccess;

  const ListResponse({
    required this.isSuccess,
    required this.message,
    this.paginationData,
    this.statusCode,
  });
}
