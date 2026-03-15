// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiResponse _$ApiResponseFromJson(Map<String, dynamic> json) => ApiResponse(
  message: json['message'] as String,
  data: json['data'],
  title: json['title'] as String?,
);

Map<String, dynamic> _$ApiResponseToJson(ApiResponse instance) =>
    <String, dynamic>{
      'title': instance.title,
      'message': instance.message,
      'data': instance.data,
    };

Error _$ErrorFromJson(Map<String, dynamic> json) => Error(
  statusCode: $enumDecode(_$StatusCodeEnumMap, json['statusCode']),
  message: json['message'] as String,
);

Map<String, dynamic> _$ErrorToJson(Error instance) => <String, dynamic>{
  'statusCode': _$StatusCodeEnumMap[instance.statusCode]!,
  'message': instance.message,
};

const _$StatusCodeEnumMap = {
  StatusCode.badRequest: 400,
  StatusCode.unauthorized: 401,
  StatusCode.forbidden: 403,
  StatusCode.notFound: 404,
  StatusCode.conflict: 409,
  StatusCode.internalServerError: 500,
  StatusCode.timeoutError: 408,
  StatusCode.sessionExpired: 440,
  StatusCode.serviceUnavailable: 503,
};
