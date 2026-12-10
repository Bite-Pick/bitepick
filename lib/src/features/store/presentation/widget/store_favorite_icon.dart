import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magambell/src/constants/mg_sizes.dart';
import 'package:magambell/src/core/extensions/widget_extension.dart';
import 'package:magambell/src/core/theme/mg_color.dart';
import 'package:magambell/src/features/favorite/data/repositories/favorite_repository.dart';
import 'package:magambell/src/widgets/base_svg_icon.dart';
import 'package:magambell/src/widgets/mg_async_animated_switcher.dart';

class StoreFavoriteIcon extends ConsumerWidget {
  const StoreFavoriteIcon(this.storeId, {super.key});
  final String storeId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteAsync = ref.watch(favoriteProvider(storeId: storeId));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        // 요청 중에 화면을 벗어나도 목록을 갱신할 수 있도록 미리 잡아둔다
        final container = ProviderScope.containerOf(context, listen: false);
        final provider = favoriteProvider(storeId: storeId);
        final isFavorite = await container.read(provider.future);
        final repository = container.read(favoriteRepositoryProvider);
        isFavorite == true
            ? await repository.removeFavorite(storeId)
            : await repository.addFavorite(storeId);
        container.invalidate(provider);
        container.invalidate(myFavoriteProvider);
      },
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
