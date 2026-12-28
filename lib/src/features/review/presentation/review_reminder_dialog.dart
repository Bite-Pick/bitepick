import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:magambell/src/constants/index.dart';
import 'package:magambell/src/core/extensions/datetime_extension.dart';
import 'package:magambell/src/core/extensions/price_extension.dart';
import 'package:magambell/src/core/theme/mg_color.dart';
import 'package:magambell/src/core/theme/mg_theme.dart';
import 'package:magambell/src/features/order/data/dtos/order_list.dto.dart';
import 'package:magambell/src/widgets/base_network_image.dart';
import 'package:magambell/src/widgets/mg_button.dart';

class ReviewReminderDialog extends StatelessWidget {
  const ReviewReminderDialog(this.order, {super.key});

  final OrderListDTO order;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MgColorScheme.gray11,
      insetPadding: Gutter.wmd,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MgRadius.md + MgSizes.xss),
      ),
      child: SizedBox(
        width: 300,
        child: Padding(
          padding: Gutter.hxxl + Gutter.wmd,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '바이트백은 어떠셨나요?',
                textAlign: TextAlign.center,
                style: context.textTheme.titleLarge!
                    .copyWith(color: MgColorScheme.gray0),
              ),
              Gaps.h4,
              Text(
                '남겨주신 리뷰는 사장님께 큰 힘이 돼요',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium!
                    .copyWith(color: MgColorScheme.gray4),
              ),
              Gaps.h12,
              _buildOrderInfo(context),
              Gaps.h16,
              _buildButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderInfo(BuildContext context) {
    final goods = order.goodsList.first;
    final pickupDate = DateTime.tryParse(
      order.completedAt ?? order.pickupTime ?? '',
    )?.toLocal().format('M월 d일');
    final infoStyle = context.textTheme.bodyMedium!
        .copyWith(color: NewColorScheme.gray5);

    return Container(
      padding: Gutter.xs,
      decoration: BoxDecoration(
        color: MgColorScheme.gray9,
        borderRadius: BorderRadius.circular(MgRadius.md),
      ),
      child: Row(
        children: [
          BaseNetworkImage(
            imageUrl: order.imageUrls.firstOrNull ?? '',
            width: 64,
            height: 64,
          ),
          Gaps.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.storeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleLarge!
                      .copyWith(color: MgColorScheme.gray1),
                ),
                Gaps.h2,
                Row(
                  children: [
                    if (order.discount != null) ...[
                      Text('${order.discount}%', style: infoStyle),
                      Gaps.w4,
                    ],
                    Text('${goods.salePrice.toPrice()}원', style: infoStyle),
                    Gaps.w4,
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: NewColorScheme.gray5,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Gaps.w4,
                    Text('${goods.quantity}개', style: infoStyle),
                  ],
                ),
                Gaps.h2,
                Text(
                  '$pickupDate 픽업 완료',
                  style: context.textTheme.bodySmall!
                      .copyWith(color: MgColorScheme.gray4),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    final labelStyle = context.textTheme.titleLarge!
        .copyWith(color: MgColorScheme.gray1);
    
    return Row(
      children: [
        Expanded(
          child: MgButton(
            onPressed: () => context.pop(false),
            height: 48,
            borderRadius: MgRadius.sm + MgSizes.size2,
            backgroundColor: MgColorScheme.gray7,
            content: Text('나중에', style: labelStyle),
          ),
        ),
        Gaps.w8,
        Expanded(
          child: MgButton(
            onPressed: () => context.pop(true), 
            height: 48,
            borderRadius: MgRadius.sm + MgSizes.size2,
            content: Text('리뷰 쓰기', style: labelStyle),
          ).primary(),
        ),
      ],
    );
  }
}