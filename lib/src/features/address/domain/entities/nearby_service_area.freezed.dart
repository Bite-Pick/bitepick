// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_service_area.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

NearbyServiceArea _$NearbyServiceAreaFromJson(Map<String, dynamic> json) {
  return _NearbyServiceArea.fromJson(json);
}

/// @nodoc
mixin _$NearbyServiceArea {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  double get latitude => throw _privateConstructorUsedError;
  double get longitude => throw _privateConstructorUsedError;

  /// Serializes this NearbyServiceArea to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NearbyServiceArea
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NearbyServiceAreaCopyWith<NearbyServiceArea> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NearbyServiceAreaCopyWith<$Res> {
  factory $NearbyServiceAreaCopyWith(
    NearbyServiceArea value,
    $Res Function(NearbyServiceArea) then,
  ) = _$NearbyServiceAreaCopyWithImpl<$Res, NearbyServiceArea>;
  @useResult
  $Res call({int id, String name, double latitude, double longitude});
}

/// @nodoc
class _$NearbyServiceAreaCopyWithImpl<$Res, $Val extends NearbyServiceArea>
    implements $NearbyServiceAreaCopyWith<$Res> {
  _$NearbyServiceAreaCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NearbyServiceArea
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? latitude = null,
    Object? longitude = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            latitude: null == latitude
                ? _value.latitude
                : latitude // ignore: cast_nullable_to_non_nullable
                      as double,
            longitude: null == longitude
                ? _value.longitude
                : longitude // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NearbyServiceAreaImplCopyWith<$Res>
    implements $NearbyServiceAreaCopyWith<$Res> {
  factory _$$NearbyServiceAreaImplCopyWith(
    _$NearbyServiceAreaImpl value,
    $Res Function(_$NearbyServiceAreaImpl) then,
  ) = __$$NearbyServiceAreaImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int id, String name, double latitude, double longitude});
}

/// @nodoc
class __$$NearbyServiceAreaImplCopyWithImpl<$Res>
    extends _$NearbyServiceAreaCopyWithImpl<$Res, _$NearbyServiceAreaImpl>
    implements _$$NearbyServiceAreaImplCopyWith<$Res> {
  __$$NearbyServiceAreaImplCopyWithImpl(
    _$NearbyServiceAreaImpl _value,
    $Res Function(_$NearbyServiceAreaImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NearbyServiceArea
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? latitude = null,
    Object? longitude = null,
  }) {
    return _then(
      _$NearbyServiceAreaImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        latitude: null == latitude
            ? _value.latitude
            : latitude // ignore: cast_nullable_to_non_nullable
                  as double,
        longitude: null == longitude
            ? _value.longitude
            : longitude // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NearbyServiceAreaImpl implements _NearbyServiceArea {
  const _$NearbyServiceAreaImpl({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  factory _$NearbyServiceAreaImpl.fromJson(Map<String, dynamic> json) =>
      _$$NearbyServiceAreaImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final double latitude;
  @override
  final double longitude;

  @override
  String toString() {
    return 'NearbyServiceArea(id: $id, name: $name, latitude: $latitude, longitude: $longitude)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NearbyServiceAreaImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.latitude, latitude) ||
                other.latitude == latitude) &&
            (identical(other.longitude, longitude) ||
                other.longitude == longitude));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, latitude, longitude);

  /// Create a copy of NearbyServiceArea
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NearbyServiceAreaImplCopyWith<_$NearbyServiceAreaImpl> get copyWith =>
      __$$NearbyServiceAreaImplCopyWithImpl<_$NearbyServiceAreaImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$NearbyServiceAreaImplToJson(this);
  }
}

abstract class _NearbyServiceArea implements NearbyServiceArea {
  const factory _NearbyServiceArea({
    required final int id,
    required final String name,
    required final double latitude,
    required final double longitude,
  }) = _$NearbyServiceAreaImpl;

  factory _NearbyServiceArea.fromJson(Map<String, dynamic> json) =
      _$NearbyServiceAreaImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  double get latitude;
  @override
  double get longitude;

  /// Create a copy of NearbyServiceArea
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NearbyServiceAreaImplCopyWith<_$NearbyServiceAreaImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
