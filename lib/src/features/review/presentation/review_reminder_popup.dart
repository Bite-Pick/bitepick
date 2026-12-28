import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:magambell/services/analytics_service.dart';
import 'package:magambell/src/core/extensions/datetime_extension.dart';
import 'package:magambell/src/core/router/app_router.dart';
import 'package:magambell/src/core/utils/shared_preference_store.dart';
import 'package:magambell/src/core/utils/talker_instance.dart';
import 'package:magambell/src/features/auth/domain/entities/user_role.dart';
import 'package:magambell/src/features/order/data/dtos/order_list.dto.dart';
import 'package:magambell/src/features/order/data/repositories/order_repository.dart';
import 'package:magambell/src/features/order/domain/entities/order_guest_status.dart';
import 'package:magambell/src/features/review/presentation/review_register_screen.dart';
import 'package:magambell/src/features/review/presentation/review_reminder_dialog.dart';
import 'package:magambell/src/features/user/providers/user.provider.dart';

const _maxCountPerOrder = 2;
bool _isRunning = false;

Future<bool> excludeFromReviewReminder(String orderId) =>
    SharedPreferenceStore().setReviewReminderCount(orderId, _maxCountPerOrder);

Future<void> showReviewReminderIfNeeded(
  BuildContext context,
  WidgetRef ref, {
  bool refresh = false,
  }) async {
    if (_isRunning) return;
    _isRunning = true;
  
  try {
    final user = await ref.read(userStateProvider.future);
    if (user?.userRole != UserRole.customer) return;

    final store = SharedPreferenceStore();
    final today = DateTime.now().toDate();
    if (await store.getReviewReminderLastDate() == today) return;
    if (!context.mounted) return;

    // 복귀 시에는 최신 목록을 직접 조회한다. 공유 provider를 갱신하면
    // 조회 실패가 주문 내역 화면의 에러로 이어진다.
    final orders = refresh
        ? await ref.read(orderRepositoryProvider).getUserOrders()
        : await ref.read(userOrdersProvider().future);
    final order = await _findTarget(orders, store);
    if (order == null || !context.mounted) return;

    if (ModalRoute.of(context)?.isCurrent != true) return;

    await store.saveReviewReminderShown(order.orderId, today);
    if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;

    final analytics = AnalyticsService();
    unawaited(analytics.logReviewReminderPopup('shown'));

    bool clicked = await showDialog<bool>(
      context: context,
      builder: (_) => ReviewReminderDialog(order),
    ) ?? false;
    unawaited(
      analytics.logReviewReminderPopup(clicked ? 'clicked' : 'dismissed'),
    );
    if (!clicked || !context.mounted) return;

    final written = await ReviewRegisterRoute(
      orderGoodsId: order.goodsList.first.orderGoodsId,
    ).push<bool>(context);
    if (written == true && context.mounted) {
      ref.invalidate(userOrdersProvider());
    }
  } catch (e, s) {
    talker.error('[ReviewReminder] 팝업 처리 실패', e, s);
  } finally {
    _isRunning = false;
  }
}

Future<OrderListDTO?> _findTarget(
  List<OrderListDTO> orders,
  SharedPreferenceStore store,
) async {
  DateTime? baseTime(OrderListDTO o) => 
      DateTime.tryParse(o.completedAt ?? o.pickupTime ?? '');

  final targets = orders.where((o) {
    final time = baseTime(o);
    if (time == null || o.goodsList.isEmpty) return false;
    final elapsed = DateTime.now().difference(time);
    return o.orderStatus == OrderGuestStatus.completed &&
        !o.isReviewWritten &&
        elapsed >= const Duration(hours: 1) &&
        elapsed <= const Duration(days: 7);
  }).toList()
    ..sort((a, b) => baseTime(b)!.compareTo(baseTime(a)!));

  for (final order in targets) {
    final count = await store.getReviewReminderCount(order.orderId);
    if (count < _maxCountPerOrder) return order;
  }
  return null;
}
