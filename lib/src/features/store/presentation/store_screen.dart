import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:magambell/src/constants/index.dart';
import 'package:magambell/src/core/extensions/widget_extension.dart';
import 'package:magambell/src/core/router/app_router.dart';
import 'package:magambell/src/core/theme/mg_color.dart';
import 'package:magambell/src/core/theme/mg_text_style.dart';
import 'package:magambell/src/core/theme/mg_theme.dart';
import 'package:magambell/src/features/auth/domain/entities/user_role.dart';
import 'package:magambell/src/features/goods/data/dtos/goods_detail.dto.dart';
import 'package:magambell/src/core/network/api_exception.dart';
import 'package:magambell/src/features/notification/data/repositories/notification_repository.dart';
import 'package:magambell/src/features/order/presentation/order_caution_screen.dart';
import 'package:magambell/src/features/order/presentation/order_pay_screen.controller.dart';
import 'package:magambell/src/features/review/data/repositories/review_repository.dart';
import 'package:magambell/src/features/store/data/repositories/store_repository.dart';
import 'package:magambell/src/features/store/presentation/widget/store_favorite_icon.dart';
import 'package:magambell/src/features/store/presentation/widget/store_info_view.dart';
import 'package:magambell/src/features/store/presentation/widget/store_review_list_view.dart';
import 'package:magambell/src/features/user/presentation/widgets/login_user_alert_dialog.dart';
import 'package:magambell/src/features/user/providers/user.provider.dart';
import 'package:magambell/src/widgets/base_appbar.dart';
import 'package:magambell/src/widgets/base_scaffold.dart';
import 'package:magambell/src/widgets/mg_async_animated_switcher.dart';
import 'package:magambell/src/widgets/mg_button.dart';
import 'package:magambell/src/widgets/quantity_picker.dart';
import 'package:magambell/src/widgets/toast_presentor.dart';

class StoreRoute extends GoRouteData {
  const StoreRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return StoreScreen(id: id);
  }
}

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen> {
  @override
  Widget build(BuildContext context) {
    final storeAsync = ref.watch(storeGoodsDetailProvider(widget.id));

    return MgAsyncAnimatedSwitcher<GoodsDetailDto?>(
      asyncValue: storeAsync,
      onRetry: () => ref.invalidate(storeGoodsDetailProvider(widget.id)),
      builder: (store) {
        if (store == null) return Center(child: Text("에러가 발생했습니다"));
        final reviewCount = ref.watch(reviewTotalCountProvider(goodsId: store.goodsId));
        final user = ref.watch(userStateProvider).asData?.value;
        final isCustomer = user?.userRole == UserRole.customer;
        return BaseScaffold(
          appBar: BaseAppBar(
            title: Text(store.storeName),
            centerTitle: false,
            titleSpacing: -MgSizes.xs,
            action: isCustomer ? StoreFavoriteIcon(widget.id) : null,
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(0.5), 
              child: Divider(
                height: 0.5,
                thickness: 0.5,
                color: NewColorScheme.gray11,
              ),
            ),
          ),
          bottomNavigationBar: _BottomOrderBar(
            goods: store,
            storeId: widget.id,
          ),
          body: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(storeSubscriberCountProvider(storeId: widget.id));
              ref.refresh(storeGoodsDetailProvider(widget.id));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  StoreInfoView(
                    store.toStoreInfoData(),
                    hasFavorite: false,
                    reviewCount: reviewCount.value,
                  ),
                  StoreReviewListView(store.goodsId),
                ],
              ),
            )
          ),
        );
      },
    );
  }
}

class _BottomOrderBar extends ConsumerStatefulWidget {
  const _BottomOrderBar({required this.goods, required this.storeId});

  final GoodsDetailDto goods;
  final String storeId;

  @override
  ConsumerState<_BottomOrderBar> createState() => _BottomOrderBarState();
}

class _BottomOrderBarState extends ConsumerState<_BottomOrderBar> {
  int count = 1;
  int? _subscriberCount;

  void setCount(int newCount) {
    setState(() {
      count = newCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final goods = widget.goods;
    final saleStatus = goods.saleStatus == "ON";
    final subscribedAsync = ref.watch(
      storeNotificationSubscribedProvider(storeId: widget.storeId),
    );
    final isSubscribed = subscribedAsync.asData?.value ?? false;

    ref.listen(storeSubscriberCountProvider(storeId: widget.storeId), (
      _,
      next,
    ) {
      next.whenData((serverCount) {
        if (mounted)
          setState(() => _subscriberCount = serverCount + 5); // 임시로 +5명으로 표시
      });
    });
    final now = DateTime.now();
    final endTime = goods.endTime;
    final goodsStartTime = goods.startTime;
    final nowSeconds = now.hour * 3600 + now.minute * 60 + now.second;
    final startSeconds =
        goodsStartTime.hour * 3600 +
        goodsStartTime.minute * 60 +
        goodsStartTime.second;
    final endSeconds =
        endTime.hour * 3600 + endTime.minute * 60 + endTime.second;
    // 현재 시간이 픽업 범위 안(startTime < now <= endTime)일 때만 now로 대체
    // 범위 밖이면 goodsStartTime 사용 → 타임피커가 오늘/내일 날짜를 알아서 처리
    final startTime = (nowSeconds > startSeconds && nowSeconds <= endSeconds)
        ? now
        : goodsStartTime;

    return SafeArea(
      bottom: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!saleStatus && _subscriberCount != null)
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: 11,
                bottom: defaultTargetPlatform == TargetPlatform.iOS ? 11 : 14,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF37383C),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$_subscriberCount명이',
                      style: const TextStyle(
                        color: MgColorScheme.primary,
                        fontFamily: MgFontFamily.bold,
                        fontSize: MgFontSize.sm,
                      ),
                    ),
                    TextSpan(
                      text: ' 매장 오픈을 기다리고 있어요!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: MgFontFamily.semiBold,
                        fontSize: MgFontSize.sm,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MgSizes.md,
              vertical: MgSizes.md,
            ),
            child: Row(
              children: [
                if (saleStatus) ...[
                  Expanded(
                    child: QuantityPicker(
                      count: count,
                      onCountChanged: setCount,
                      maxCount: goods.quantity,
                      onMaxReached: () {
                        ToastPresentor.error(
                          context,
                          "재고가 부족합니다. (남은 수량: ${goods.quantity}개)",
                        );
                      },
                    ),
                  ),
                  Gaps.w10,
                ],
                Expanded(
                  child:
                      MgButton(
                        onPressed: () async {
                          if (saleStatus && count > goods.quantity) {
                            ToastPresentor.error(
                              context,
                              "재고가 부족합니다. (남은 수량: ${goods.quantity}개)",
                            );
                            return;
                          }
                          final user = ref
                              .read(userStateProvider)
                              .asData!
                              .value;
                          final isLogin = user != null;

                          if (!isLogin) {
                            unawaited(showLoginAlerDialog(context));
                            return;
                          }

                          if (!saleStatus) {
                            if (isSubscribed) {
                              // 옵티미스틱 업데이트: 즉시 감소
                              setState(() {
                                _subscriberCount = ((_subscriberCount ?? 1) - 1)
                                    .clamp(0, 99999);
                              });
                              final res = await ref
                                  .read(notificationRepositoryProvider)
                                  .deleteNotificationToken(widget.storeId);
                              if (context.mounted) {
                                if (res) {
                                  ToastPresentor.notificationToast(
                                    context,
                                    "오픈 알림이 해제되었습니다.",
                                  );
                                  ref.invalidate(
                                    storeNotificationSubscribedProvider(
                                      storeId: widget.storeId,
                                    ),
                                  );
                                } else {
                                  // 실패 시 롤백
                                  setState(
                                    () => _subscriberCount =
                                        (_subscriberCount ?? 0) + 1,
                                  );
                                }
                              }
                            } else {
                              // 옵티미스틱 업데이트: 즉시 증가
                              setState(() {
                                _subscriberCount = (_subscriberCount ?? 0) + 1;
                              });
                              try {
                                final res = await ref
                                    .read(notificationRepositoryProvider)
                                    .registerStoreNotification(
                                      storeId: widget.storeId,
                                    );
                                if (context.mounted) {
                                  if (res) {
                                    ToastPresentor.notificationToast(
                                      context,
                                      "매장이 오픈하면 알려드릴게요!",
                                    );
                                    ref.invalidate(
                                      storeNotificationSubscribedProvider(
                                        storeId: widget.storeId,
                                      ),
                                    );
                                  } else {
                                    // 실패 시 롤백
                                    setState(() {
                                      _subscriberCount =
                                          ((_subscriberCount ?? 1) - 1).clamp(
                                            0,
                                            99999,
                                          );
                                    });
                                  }
                                }
                              } on DuplicateNotificationStoreException {
                                if (context.mounted) {
                                  ToastPresentor.notificationToast(
                                    context,
                                    "매장이 오픈하면 알려드릴게요!",
                                  );
                                  ref.invalidate(
                                    storeNotificationSubscribedProvider(
                                      storeId: widget.storeId,
                                    ),
                                  );
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  // 기타 에러 시 롤백
                                  setState(() {
                                    _subscriberCount =
                                        ((_subscriberCount ?? 1) - 1).clamp(
                                          0,
                                          99999,
                                        );
                                  });
                                }
                              }
                            }
                            return;
                          }

                          ref
                              .read(
                                orderPayScreenControllerProvider(
                                  goods.storeId,
                                ).notifier,
                              )
                              .setOrderInfo(
                                storeName: goods.storeName,
                                storeAddress: goods.address,
                                storeId: goods.storeId,
                                goodsId: goods.goodsId,
                                quantity: count,
                                totalPrice: goods.salePrice * count,
                                salePrice: goods.salePrice,
                                originalPrice: goods.originalPrice,
                                startTime: startTime,
                                endTime: endTime,
                              );

                          await OrderCautionRoute(
                            storeId: goods.storeId,
                          ).push(context);
                        },
                        content: Text(
                          !saleStatus
                              ? (isSubscribed ? '오픈 알림 받는 중' : '오픈 알림 받기')
                              : '주문하기',
                        ),
                      ).primary().copyWith(
                        backgroundColor: !saleStatus && isSubscribed
                            ? MgColorScheme.gray8
                            : null,
                        textColor: !saleStatus && isSubscribed
                            ? MgColorScheme.gray4
                            : null,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}