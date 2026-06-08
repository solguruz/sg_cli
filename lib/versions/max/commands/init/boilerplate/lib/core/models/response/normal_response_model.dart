import 'package:max_arch/core/models/response/base_response_model.dart';

class NormalResponse<D> extends BaseResponseModel {
  final String? message;
  final D? data;
  final bool isSuccess;
  final int? statusCode;

  bool get hasError => !isSuccess;

  const NormalResponse({
    required this.isSuccess,
    required this.message,
    this.data,
    this.statusCode,
  });
}
