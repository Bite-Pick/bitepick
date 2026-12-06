import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:magambell/src/constants/index.dart';
import 'package:magambell/src/core/router/app_router.dart';
import 'package:magambell/src/core/theme/mg_color.dart';
import 'package:magambell/src/core/utils/global_error_handler.dart';
import 'package:magambell/src/features/address/presentation/select_service_region_screen.dart';
import 'package:magambell/src/features/goods/data/dtos/store_list.dto.dart';
import 'package:magambell/src/features/home/presentation/home_screen.controller.dart';
import 'package:magambell/src/features/store/data/repositories/store_repository.dart';
import 'package:magambell/src/features/home/presentation/widgets/map_icon_floating_button.dart';
import 'package:magambell/src/features/home/presentation/widgets/map_view_floating_button.dart';
import 'package:magambell/src/features/home/presentation/widgets/my_location_marker.dart';
import 'package:magambell/src/features/home/presentation/widgets/map_tooltip_marker.dart';
import 'package:magambell/src/features/home/presentation/widgets/non_service_area_banner.dart';
import 'package:magambell/src/features/home/presentation/widgets/home_app_bar.dart';
import 'package:magambell/src/features/home/presentation/widgets/home_filter_bar.dart';
import 'package:magambell/src/features/home/presentation/widgets/search_in_area_button.dart';
import 'package:magambell/src/features/home/presentation/widgets/service_area_request_chip.dart';
import 'package:magambell/src/features/home/presentation/widgets/store_map_bottom_sheet.dart';
import 'package:magambell/src/features/home/presentation/widgets/store_pin_marker.dart';
import 'package:magambell/src/widgets/base_scaffold.dart';
import 'package:magambell/src/widgets/base_svg_icon.dart';
import 'package:magambell/src/widgets/toast_presentor.dart';

class HomeMapRoute extends GoRouteData {
  const HomeMapRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const HomeMapScreen();
  }
}

class HomeMapScreen extends ConsumerStatefulWidget {
  const HomeMapScreen({super.key, this.onListPressed});

  final VoidCallback? onListPressed;

  @override
  ConsumerState<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends ConsumerState<HomeMapScreen> {
  NaverMapController? _mapController;
  bool _mapReady = false; // NOverlayImage.fromWidget 가능 여부 플래그
  String? _selectedStoreId;
  double _currentZoom = 14.0;
  List<StoreListDTO> _currentStores = [];
  List<StoreListDTO> _latestStores = [];
  StoreListDTO? _bottomSheetStore;
  bool _tooltipVisible = false;

  // 비서비스 지역 UI 상태
  bool _bannerVisible = false;
  bool _serviceAreaChipDismissed = false;
  bool _showSearchAreaButton = false;
  bool _isAppInitiatedMove = false;
  Timer? _tooltipTimer;
  Timer? _mapFetchDebounceTimer;
  int _fetchStoresRequestId = 0;

  static const _myLocationMarkerId = 'my_location';
  static const _tooltipMarkerId = 'service_tooltip';
  static const _tooltipPosition = NLatLng(37.3243773830569, 127.107505020642);
  static const _labelHideZoom = 12.0;
  static const _storeMarkerPrefix = 'store_';
  static const double _selectedPinHeight = 43.0;
  static const double _unselectedPinHeight = 36.0;
  static const double _openStateOffset = 26.0;

  @override
  void dispose() {
    _tooltipTimer?.cancel();
    _mapFetchDebounceTimer?.cancel();
    _mapReady = false;
    super.dispose();
  }

  /// 현재 지도 범위 안에 매장이 하나도 없으면 안내 배너를 보여준다.
  void _updateBannerVisibility(bool hasStoreInBounds) {
    if (mounted) setState(() => _bannerVisible = !hasStoreInBounds);
  }

  Future<void> _onBannerCtaTapped() async {
    if (_mapController == null) return;
    _isAppInitiatedMove = true;
    await _mapController!.updateCamera(
      NCameraUpdate.withParams(target: _tooltipPosition, zoom: 13),
    );
    await _showTooltip();
  }

  void _onMapReady(NaverMapController controller) {
    _mapReady = false;
    _mapController = controller;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await precacheImage(
        const AssetImage('assets/images/pin_store_default.png'),
        context,
      );
      if (!mounted) return;
      // flutter_naver_map은 첫 호출 때 임시 폴더를 초기화(기존 폴더 삭제)하므로
      // 동시에 호출하면 생성 중인 이미지 파일이 지워져 iOS에서 네이티브 크래시가 난다.
      // 워밍업 이미지는 반드시 순차로 만든다.
      await NOverlayImage.fromWidget(
        widget: const StorePinMarker(
          storeName: '',
          isSelected: true,
          isOpen: false,
          showLabel: false,
        ),
        size: const Size(80, 90),
        context: context,
      );
      if (!mounted) return;
      await NOverlayImage.fromWidget(
        widget: const StorePinMarker(
          storeName: '',
          isSelected: true,
          isOpen: true,
          showLabel: false,
        ),
        size: const Size(80, 110),
        context: context,
      );
      if (!mounted) return;
      _mapReady = true;
      _showTooltip();
      _fetchMapStores();
      final stores = ref
          .read(homeScreenControllerProvider)
          .valueOrNull
          ?.storeGoodsList;
      if (stores != null && stores.isNotEmpty) {
        _latestStores = stores;
        _refreshStoreMarkers();
      }
    });
  }

  Future<void> _showTooltip() async {
    _tooltipTimer?.cancel();
    if (_tooltipVisible) {
      _tooltipTimer = Timer(const Duration(seconds: 3), _hideTooltip);
      return;
    }
    final controller = _mapController;
    if (controller == null || !_mapReady || !mounted) return;
    final icon = await NOverlayImage.fromWidget(
      widget: _lockTextScale(
        const MapTooltipMarker(label: '현재 죽전 지역 서비스 중'),
      ),
      size: const Size(165, 45),
      context: context,
    );
    if (!mounted || !_mapReady) return;
    _tooltipVisible = true;
    await controller.addOverlay(
      NMarker(id: _tooltipMarkerId, position: _tooltipPosition)
        ..setIcon(icon)
        ..setAnchor(const NPoint(0.5, 1.0))
        ..setGlobalZIndex(300000),
    );
    _tooltipTimer = Timer(const Duration(seconds: 3), _hideTooltip);
  }

  Future<void> _hideTooltip() async {
    if (!_tooltipVisible) return;
    _tooltipVisible = false;
    try {
      await _mapController?.deleteOverlay(
        NOverlayInfo(type: NOverlayType.marker, id: _tooltipMarkerId),
      );
    } catch (_) {}
  }

  static Future<void> _markerQueue = Future.value();

  Future<void> _refreshStoreMarkers() {
    return _markerQueue = _markerQueue
        .then((_) => _applyStoreMarkers(_latestStores))
        .catchError(
          (Object e, StackTrace s) => GlobalErrorHandler().onError(e, s),
        );
  }

  Future<void> _applyStoreMarkers(List<StoreListDTO> stores) async {
    final controller = _mapController;
    if (controller == null || !_mapReady) return;

    for (final store in _currentStores) {
      try {
        await controller.deleteOverlay(
          NOverlayInfo(
            type: NOverlayType.marker,
            id: '$_storeMarkerPrefix${store.storeId}',
          ),
        );
      } catch (_) {}
    }

    if (!mounted || !_mapReady) return;
    _currentStores = stores;

    for (final store in stores) {
      if (!mounted || !_mapReady) return;
      final marker = await _buildStoreMarker(store);
      if (!mounted || !_mapReady) return;
      marker.setOnTapListener((_) => _onStorePinTapped(store));
      await controller.addOverlay(marker);
    }
  }

  Widget _lockTextScale(Widget child) {
    return MediaQuery(data: MediaQuery.of(context), child: child);
  }

  Future<NMarker> _buildStoreMarker(StoreListDTO store) async {
    final isSelected = store.storeId == _selectedStoreId;
    final isOpen = store.saleStatus == 'ON';
    final showLabel = _currentZoom > _labelHideZoom;

    final imageSize = isSelected
        ? Size(80, isOpen ? 110 : 90)
        : Size(80, isOpen ? 90 : 70);

    final icon = await NOverlayImage.fromWidget(
      widget: _lockTextScale(
        StorePinMarker(
          storeName: store.storeName,
          isSelected: isSelected,
          isOpen: isOpen,
          showLabel: showLabel,
        ),
      ),
      size: imageSize,
      context: context,
    );

    final pinHeight = isSelected ? _selectedPinHeight : _unselectedPinHeight;
    final pinTipY = (isOpen ? _openStateOffset : 0.0) + pinHeight;
    final anchorY = pinTipY / imageSize.height;

    return NMarker(
      id: '$_storeMarkerPrefix${store.storeId}',
      position: NLatLng(store.latitude, store.longitude),
    )
      ..setIcon(icon)
      ..setAnchor(NPoint(0.5, anchorY));
  }

  void _onStorePinTapped(StoreListDTO store) {
    setState(() {
      _selectedStoreId = store.storeId;
      _bottomSheetStore = store;
    });
    _isAppInitiatedMove = true;
    _mapController?.updateCamera(
      NCameraUpdate.scrollAndZoomTo(
        target: NLatLng(store.latitude, store.longitude),
      )..setPivot(const NPoint(0.5, 0.35)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshStoreMarkers();
    });
  }

  void _onBottomSheetClose() {
    setState(() {
      _selectedStoreId = null;
      _bottomSheetStore = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refreshStoreMarkers();
    });
  }

  void _onCameraChange(NCameraUpdateReason reason, bool animated) {
    final isUserMoved =
        reason == NCameraUpdateReason.gesture ||
        reason == NCameraUpdateReason.control;

    if (isUserMoved) {
      // 앱이 시작한 이동(애니메이션)이 끝나기 전에 사용자가 직접 지도를
      // 움직인 경우, 이후의 카메라 정지를 앱 이동으로 잘못 처리해
      // 검색 버튼을 바로 숨기거나 자동 조회하지 않도록 플래그를 정리한다.
      _isAppInitiatedMove = false;
      if (!_showSearchAreaButton) {
        setState(() => _showSearchAreaButton = true);
      }
    }

    _mapController?.getCameraPosition().then((position) {
      final wasAbove = _currentZoom > _labelHideZoom;
      final isAbove = position.zoom > _labelHideZoom;
      if (wasAbove != isAbove) {
        setState(() => _currentZoom = position.zoom);
      }
    });
  }

  void _onCameraIdle() {
    if (!_isAppInitiatedMove) return;
    _isAppInitiatedMove = false;

    if (_showSearchAreaButton) {
      setState(() => _showSearchAreaButton = false);
    }
    _mapFetchDebounceTimer?.cancel();
    _mapFetchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) unawaited(_fetchMapStores());
    });
  }

  Future<void> _onSearchAreaPressed() async {
    _mapFetchDebounceTimer?.cancel();
    _mapFetchDebounceTimer = null;
    setState(() => _showSearchAreaButton = false);
    await _fetchMapStores();
  }

  Future<void> _fetchMapStores() async {
    final controller = _mapController;
    if (controller == null || !_mapReady) return;

    final requestId = ++_fetchStoresRequestId;

    late final NLatLngBounds bounds;
    late final List<StoreListDTO> stores;
    final onlyAvailable =
        ref.read(homeScreenControllerProvider).valueOrNull?.onlyAvailable ??
        false;
    try {
      bounds = await controller.getContentBounds();

      stores = await ref
          .read(storeRepositoryProvider)
          .getStoreMapList(
            swLatitude: bounds.southWest.latitude,
            swLongitude: bounds.southWest.longitude,
            neLatitude: bounds.northEast.latitude,
            neLongitude: bounds.northEast.longitude,
            onlyAvailable: onlyAvailable,
          );
    } catch (_) {
      if (requestId != _fetchStoresRequestId || !mounted) return;
      setState(() => _showSearchAreaButton = true);
      ToastPresentor.error(context, '매장 정보를 불러오지 못했습니다');
      return;
    }

    if (requestId != _fetchStoresRequestId) return;
    if (!mounted) return;
    _latestStores = stores;
    _refreshStoreMarkers();

    // 예약가능 필터와 무관하게, 범위 안에 매장이 있는지로 배너 노출을 결정한다.
    var hasStoreInBounds = stores.isNotEmpty;
    if (!hasStoreInBounds && onlyAvailable) {
      try {
        final allStoresInBounds = await ref
            .read(storeRepositoryProvider)
            .getStoreMapList(
              swLatitude: bounds.southWest.latitude,
              swLongitude: bounds.southWest.longitude,
              neLatitude: bounds.northEast.latitude,
              neLongitude: bounds.northEast.longitude,
            );
        hasStoreInBounds = allStoresInBounds.isNotEmpty;
      } catch (_) {
        // 확인에 실패하면 잘못된 안내를 띄우지 않도록 매장이 있는 것으로 본다.
        hasStoreInBounds = true;
      }
      if (requestId != _fetchStoresRequestId || !mounted) return;
    }
    _updateBannerVisibility(hasStoreInBounds);
  }

  Future<void> _onGpsPressed() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('위치 권한이 필요합니다. 설정에서 허용해주세요.')),
        );
      }
      return;
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('현재 위치를 가져올 수 없습니다.')));
      }
      return;
    }

    final controller = _mapController;
    if (controller == null) return;

    final target = NLatLng(position.latitude, position.longitude);

    _isAppInitiatedMove = true;
    await controller.updateCamera(
      NCameraUpdate.withParams(target: target, zoom: 15),
    );

    try {
      await controller.deleteOverlay(
        NOverlayInfo(type: NOverlayType.marker, id: _myLocationMarkerId),
      );
    } catch (_) {}

    if (!mounted) return;
    // ignore: use_build_context_synchronously
    final icon = await NOverlayImage.fromWidget(
      widget: const MyLocationMarker(),
      size: const Size(52, 52),
      context: context,
    );
    if (!mounted) return;
    await controller.addOverlay(
      NMarker(id: _myLocationMarkerId, position: target)..setIcon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(homeScreenControllerProvider).valueOrNull;

    ref.listen(homeScreenControllerProvider, (prev, next) {
      final prevAvailable = prev?.valueOrNull?.onlyAvailable;
      final nextAvailable = next.valueOrNull?.onlyAvailable;
      if (prevAvailable != nextAvailable) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _fetchMapStores();
        });
      }
    });

    final bottomSheetStore = _bottomSheetStore;

    return BaseScaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const HomeAppBar(),
                HomeFilterBar(
                  onlyAvailable: controllerState?.onlyAvailable ?? false,
                  onToggleAvailable: () => ref
                      .read(homeScreenControllerProvider.notifier)
                      .toggleOnlyAvailable(),
                ),
                if (_bannerVisible)
                  NonServiceAreaBanner(
                    serviceAreaLabel: '죽전',
                    onCtaTapped: _onBannerCtaTapped,
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      NaverMap(
                        options: NaverMapViewOptions(
                          initialCameraPosition: const NCameraPosition(
                            target: _tooltipPosition,
                            zoom: 13,
                          ),
                          mapType: NMapType.basic,
                          activeLayerGroups: [
                            NLayerGroup.building,
                            NLayerGroup.transit,
                          ],
                        ),
                        onMapReady: _onMapReady,
                        onCameraChange: _onCameraChange,
                        onCameraIdle: _onCameraIdle,
                      ),
                      if (_showSearchAreaButton)
                        Positioned(
                          top: MgSizes.md,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: SearchInAreaButton(
                              onPressed: _onSearchAreaPressed,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (_bannerVisible && !_serviceAreaChipDismissed)
              Positioned(
                bottom: bottomSheetStore != null ? 288 + 100 : 100,
                left: 16,
                child: ServiceAreaRequestChip(
                  onTap: () => SelectServiceRegionRoute().push<bool>(context),
                  onDismiss: () =>
                      setState(() => _serviceAreaChipDismissed = true),
                ),
              ),
            if (widget.onListPressed != null)
              Positioned(
                bottom: MgSizes.md,
                left: 0,
                right: 0,
                child: Center(
                  child: MapViewFloatingButton(
                    label: '목록보기',
                    icon: BaseSvgIcon.listView(size: 16),
                    onPressed: widget.onListPressed!,
                    variant: MapViewFloatingButtonVariant.light,
                  ),
                ),
              ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              bottom: bottomSheetStore != null ? 288 + 16 + 16: 16,
              left: 16,
              child: MapIconFloatingButton(
                icon: BaseSvgIcon.gps(size: 20, color: NewColorScheme.gray1),
                onPressed: _onGpsPressed,
              ),
            ),
            if (bottomSheetStore == null)
              Positioned(
                bottom: 16 + 38 + 8,
                left: 16,
                child: MapIconFloatingButton(
                  icon: BaseSvgIcon.store(size: 20, color: NewColorScheme.gray1),
                  onPressed: () => SelectServiceRegionRoute().push<bool>(context),
                ),
              ),
            // 가게 바텀시트 — 플로팅 버튼보다 위에 배치, 슬라이드 애니메이션
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              left: 0,
              right: 0,
              bottom: bottomSheetStore != null ? 0 : -288,
              child: bottomSheetStore != null
                  ? _StoreBottomSheetPanel(
                      store: bottomSheetStore,
                      onClose: _onBottomSheetClose,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreBottomSheetPanel extends StatelessWidget {
  const _StoreBottomSheetPanel({required this.store, required this.onClose});

  final StoreListDTO store;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Color(0x29000000),
            blurRadius: 12,
            offset: Offset(2, 0),
          ),
        ],
      ),
      child: StoreMapBottomSheet(
        storeId: store.storeId,
        distance: store.distance,
        onClose: onClose,
      ),
    );
  }
}
