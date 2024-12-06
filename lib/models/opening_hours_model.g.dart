// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'opening_hours_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OpeningHoursModel _$OpeningHoursModelFromJson(Map<String, dynamic> json) =>
    OpeningHoursModel(
      dayOfWeek: json['dayOfWeek'] as String,
      openingTime: json['openingTime'] as String,
      closingTime: json['closingTime'] as String,
    );

Map<String, dynamic> _$OpeningHoursModelToJson(OpeningHoursModel instance) =>
    <String, dynamic>{
      'dayOfWeek': instance.dayOfWeek,
      'openingTime': instance.openingTime,
      'closingTime': instance.closingTime,
    };
