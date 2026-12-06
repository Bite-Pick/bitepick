// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$regionRepositoryHash() => r'2c61fe4d317779abff202d8570de89e5f897dedf';

/// See also [regionRepository].
@ProviderFor(regionRepository)
final regionRepositoryProvider = AutoDisposeProvider<RegionRepository>.internal(
  regionRepository,
  name: r'regionRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$regionRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RegionRepositoryRef = AutoDisposeProviderRef<RegionRepository>;
String _$serviceAddressesHash() => r'8ed202b61f89fc96a92d2b9d079d9921382adb32';

/// See also [serviceAddresses].
@ProviderFor(serviceAddresses)
final serviceAddressesProvider =
    AutoDisposeFutureProvider<List<Address>>.internal(
      serviceAddresses,
      name: r'serviceAddressesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$serviceAddressesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ServiceAddressesRef = AutoDisposeFutureProviderRef<List<Address>>;
String _$nearbyServiceAreasHash() =>
    r'e68143652eb293aea7c763d1b476a83c9541a3da';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [nearbyServiceAreas].
@ProviderFor(nearbyServiceAreas)
const nearbyServiceAreasProvider = NearbyServiceAreasFamily();

/// See also [nearbyServiceAreas].
class NearbyServiceAreasFamily
    extends Family<AsyncValue<List<NearbyServiceArea>>> {
  /// See also [nearbyServiceAreas].
  const NearbyServiceAreasFamily();

  /// See also [nearbyServiceAreas].
  NearbyServiceAreasProvider call({
    required double latitude,
    required double longitude,
    NLatLngBounds? otherAreaBounds,
  }) {
    return NearbyServiceAreasProvider(
      latitude: latitude,
      longitude: longitude,
      otherAreaBounds: otherAreaBounds,
    );
  }

  @override
  NearbyServiceAreasProvider getProviderOverride(
    covariant NearbyServiceAreasProvider provider,
  ) {
    return call(
      latitude: provider.latitude,
      longitude: provider.longitude,
      otherAreaBounds: provider.otherAreaBounds,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'nearbyServiceAreasProvider';
}

/// See also [nearbyServiceAreas].
class NearbyServiceAreasProvider
    extends AutoDisposeFutureProvider<List<NearbyServiceArea>> {
  /// See also [nearbyServiceAreas].
  NearbyServiceAreasProvider({
    required double latitude,
    required double longitude,
    NLatLngBounds? otherAreaBounds,
  }) : this._internal(
         (ref) => nearbyServiceAreas(
           ref as NearbyServiceAreasRef,
           latitude: latitude,
           longitude: longitude,
           otherAreaBounds: otherAreaBounds,
         ),
         from: nearbyServiceAreasProvider,
         name: r'nearbyServiceAreasProvider',
         debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
             ? null
             : _$nearbyServiceAreasHash,
         dependencies: NearbyServiceAreasFamily._dependencies,
         allTransitiveDependencies:
             NearbyServiceAreasFamily._allTransitiveDependencies,
         latitude: latitude,
         longitude: longitude,
         otherAreaBounds: otherAreaBounds,
       );

  NearbyServiceAreasProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.latitude,
    required this.longitude,
    required this.otherAreaBounds,
  }) : super.internal();

  final double latitude;
  final double longitude;
  final NLatLngBounds? otherAreaBounds;

  @override
  Override overrideWith(
    FutureOr<List<NearbyServiceArea>> Function(NearbyServiceAreasRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: NearbyServiceAreasProvider._internal(
        (ref) => create(ref as NearbyServiceAreasRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        latitude: latitude,
        longitude: longitude,
        otherAreaBounds: otherAreaBounds,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<NearbyServiceArea>> createElement() {
    return _NearbyServiceAreasProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is NearbyServiceAreasProvider &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.otherAreaBounds == otherAreaBounds;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, latitude.hashCode);
    hash = _SystemHash.combine(hash, longitude.hashCode);
    hash = _SystemHash.combine(hash, otherAreaBounds.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin NearbyServiceAreasRef
    on AutoDisposeFutureProviderRef<List<NearbyServiceArea>> {
  /// The parameter `latitude` of this provider.
  double get latitude;

  /// The parameter `longitude` of this provider.
  double get longitude;

  /// The parameter `otherAreaBounds` of this provider.
  NLatLngBounds? get otherAreaBounds;
}

class _NearbyServiceAreasProviderElement
    extends AutoDisposeFutureProviderElement<List<NearbyServiceArea>>
    with NearbyServiceAreasRef {
  _NearbyServiceAreasProviderElement(super.provider);

  @override
  double get latitude => (origin as NearbyServiceAreasProvider).latitude;
  @override
  double get longitude => (origin as NearbyServiceAreasProvider).longitude;
  @override
  NLatLngBounds? get otherAreaBounds =>
      (origin as NearbyServiceAreasProvider).otherAreaBounds;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
