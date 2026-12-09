/// Generic API Response Wrapper
class ApiResponse<T> {
  final bool success;
  final String? message;
  final String? errorCode;
  final T? data;

  ApiResponse({
    required this.success,
    this.message,
    this.errorCode,
    this.data,
  });

  factory ApiResponse.success({
    required T data,
    String? message,
  }) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
    );
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      errorCode: json['error_code'] as String?,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
    );
  }

  factory ApiResponse.error({
    required String message,
    String? errorCode,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      errorCode: errorCode,
    );
  }
}
