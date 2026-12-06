// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_service_area.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$NearbyServiceAreaImpl _$$NearbyServiceAreaImplFromJson(
  Map<String, dynamic> json,
) => _$NearbyServiceAreaImpl(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$$NearbyServiceAreaImplToJson(
  _$NearbyServiceAreaImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};
