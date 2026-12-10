import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magambell/src/constants/mg_sizes.dart';
import 'package:magambell/src/core/extensions/widget_extension.dart';
import 'package:magambell/src/core/theme/mg_color.dart';
import 'package:magambell/src/core/utils/talker_instance.dart';
import 'package:magambell/src/features/favorite/data/repositories/favorite_repository.dart';
import 'package:magambell/src/widgets/base_svg_icon.dart';
import 'package:magambell/src/widgets/mg_async_animated_switcher.dart';
import 'package:magambell/src/widgets/toast_presentor.dart';

class StoreFavoriteIcon extends ConsumerStatefulWidget {
  const StoreFavoriteIcon(this.storeId, {super.key});
  final String storeId;

  @override
  ConsumerState<StoreFavoriteIcon> createState() => _StoreFavoriteIconState();
}

class _StoreFavoriteIconState extends ConsumerState<StoreFavoriteIcon> {
  bool _isProcessing = false;

  Future<void> _onTap() async {
    // 처리 중에 들어온 연속 탭은 무시한다
    if (_isProcessing) return;
    _isProcessing = true;

    // 요청 중에 화면을 벗어나도 목록을 갱신할 수 있도록 미리 잡아둔다
    final container = ProviderScope.containerOf(context, listen: false);
    final provider = favoriteProvider(storeId: widget.storeId);

    try {
      final current = container.read(provider);
      // 상태를 조회하지 못했다면 토글하지 않고 다시 조회한다
      if (current.hasError || (current.hasValue && current.value == null)) {
        container.invalidate(provider);
        if (await container.read(provider.future) == null) _showError();
        return;
      }

      final isFavorite = await container.read(provider.future);
      final repository = container.read(favoriteRepositoryProvider);
      final success = isFavorite == true
          ? await repository.removeFavorite(widget.storeId)
          : await repository.addFavorite(widget.storeId);
      if (!success) _showError();

      container.invalidate(provider);
      container.invalidate(myFavoriteProvider);
    } catch (e) {
      talker.error(e);
      _showError();
    } finally {
      _isProcessing = false;
    }
  }

  void _showError() {
    if (!mounted) return;
    ToastPresentor.error(context, '처리에 실패했어요. 다시 시도해주세요.');
  }

  @override
  Widget build(BuildContext context) {
    final favoriteAsync = ref.watch(favoriteProvider(storeId: widget.storeId));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: MgAsyncAnimatedSwitcher(
        asyncValue: favoriteAsync,
        // 앱바에 들어가므로 로딩/에러 시에도 아이콘 크기를 유지한다
        loadingBuilder: () => BaseSvgIcon.heart(size: MgSizes.size24),
        errorBuilder: (_, __) => BaseSvgIcon.heart(size: MgSizes.size24),
        builder: (isFavorite) {
          return (isFavorite == true)
              ? BaseSvgIcon.heartFilled(
                  size: MgSizes.size24,
                  color: MgColorScheme.systemError,
                )
              : BaseSvgIcon.heart(size: MgSizes.size24);
        },
      ).padding(all: MgSizes.md),
    );
  }
}
