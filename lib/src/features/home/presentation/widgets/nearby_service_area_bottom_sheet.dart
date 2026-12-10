import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart' show NLatLngBounds;
import 'package:go_router/go_router.dart';
import 'package:magambell/src/constants/index.dart';
import 'package:magambell/src/core/extensions/widget_extension.dart';
import 'package:magambell/src/core/theme/mg_text_style.dart';
import 'package:magambell/src/features/address/data/repositories/region_repository.dart';
import 'package:magambell/src/widgets/mg_async_animated_switcher.dart';
import 'package:magambell/src/widgets/mg_bottomsheet.dart';
import 'package:magambell/src/widgets/base_svg_icon.dart';

class NearbyServiceAreaBottomSheet extends ConsumerWidget {
  const NearbyServiceAreaBottomSheet({
    super.key,
    required this.latitude,
    required this.longitude,
    this.otherAreaBounds,
  });

  final double latitude;
  final double longitude;
  final NLatLngBounds? otherAreaBounds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = nearbyServiceAreasProvider(
      latitude: latitude,
      longitude: longitude,
      otherAreaBounds: otherAreaBounds,
    );

    return MgBottomsheet(
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('다른 지역 매장 보기') 
              .lg()
              .bold()
              .margin(top: MgSizes.md, bottom: MgSizes.lg)
              .constrained(width: double.infinity),
          Expanded(
            child: MgAsyncAnimatedSwitcher(
              asyncValue: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              errorBuilder: (_, __) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('지역을 불러오지 못했어요'),
                    TextButton(
                      onPressed: () => ref.invalidate(provider),
                      child: const Text('다시 시도'),
                    ),
                  ],
                )
              ),
              emptyBuilder: () =>
                  Center(child: Text('다른 서비스 지역이 아직 없어요')),
              builder: (areas) => ListView(
                padding: EdgeInsets.zero,
                children: areas
                    .map(
                      (area) => GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.pop(area),
                        child: Row(
                          children: [
                            BaseSvgIcon.mapPin(size: 20),
                            Gaps.w8,
                            Expanded(child: Text(area.name)),
                          ],
                        ).margin(vertical: MgSizes.md),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
        ],
      )
      .margin(horizontal: MgSizes.xl)
      .constrained(height: 260),
    );
  }
}