import 'package:freezed_annotation/freezed_annotation.dart';

part 'nearby_service_area.freezed.dart';
part 'nearby_service_area.g.dart';

@freezed
class NearbyServiceArea with _$NearbyServiceArea {
  const factory NearbyServiceArea({
    required int id,
    required String name,
    required double latitude,
    required double longitude,
  }) = _NearbyServiceArea;

  factory NearbyServiceArea.fromJson(Map<String, dynamic> json) =>
      _$NearbyServiceAreaFromJson(json);
}