import 'package:json_annotation/json_annotation.dart';

part 'opening_hours_model.g.dart';

@JsonSerializable()
class OpeningHoursModel {
  @JsonKey(name: 'dayOfWeek')
  final String dayOfWeek;

  @JsonKey(name: 'openingTime')
  final String openingTime;

  @JsonKey(name: 'closingTime')
  final String closingTime;

  OpeningHoursModel({
    required this.dayOfWeek,
    required this.openingTime,
    required this.closingTime,
  });

  factory OpeningHoursModel.fromJson(Map<String, dynamic> json) =>
      _$OpeningHoursModelFromJson(json);

  Map<String, dynamic> toJson() => _$OpeningHoursModelToJson(this);

  bool isOpenAt(DateTime dateTime) {
    final currentDayOfWeek = dateTime.weekday;
    final currentTime =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

    return dayOfWeek == currentDayOfWeek.toString() &&
        openingTime.compareTo(currentTime) <= 0 &&
        closingTime.compareTo(currentTime) > 0;
  }
}
