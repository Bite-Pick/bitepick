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
        final favoriteState = await ref.read(
          favoriteProvider(storeId: storeId).future,
        );
        favoriteState == true
            ? await ref.read(favoriteRepositoryProvider).removeFavorite(storeId)
            : await ref.read(favoriteRepositoryProvider).addFavorite(storeId);
        if (!context.mounted) return;
        ref.invalidate(favoriteProvider(storeId: storeId));
        ref.invalidate(myFavoriteProvider);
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
