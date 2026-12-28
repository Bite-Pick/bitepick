import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:magambell/src/features/order/domain/entities/order_guest_status.dart';
import 'package:magambell/src/features/order/domain/entities/order_list_item_state.dart';

part 'order_list.dto.freezed.dart';
part 'order_list.dto.g.dart';

// guest용 주문 내역 DTO
@freezed
class OrderListDTO with _$OrderListDTO {
  const factory OrderListDTO({
    required String orderId,
    required OrderGuestStatus orderStatus,
    required String createdAt,
    required String storeId,
    required String storeName,
    required List<String> imageUrls,
    required List<OrderGoodsDTO> goodsList,
    required List<String> reviewIds,
    String? payType,
    String? easyPayProvider,
    String? pickupTime,
    String? completedAt,
    double? latitude,
    double? longitude,
    String? memo,
    int? discount,
    String? address,
    required bool isReviewWritten,
  }) = _OrderListDTO;

  factory OrderListDTO.fromJson(Map<String, dynamic> json) =>
      _$OrderListDTOFromJson(json);
  const OrderListDTO._();

  OrderListItemState toOrderListItemState() {
    final goods = goodsList[0];
    final totalQuantity = goods.quantity;
    final totalSalePrice = goods.salePrice;
    final goodsName = goods.goodsName;

    return OrderListItemState(
      orderId: orderId,
      orderStatus: orderStatus,
      createdAt: createdAt,
      storeId: storeId,
      imageUrls: imageUrls,
      quantity: totalQuantity,
      salePrice: totalSalePrice,
      latitude: latitude,
      longitude: longitude,
      storeName: storeName,
      discount: discount,
      address: address,
      memo: memo,
      goodsName: goodsName,
      pickupTime: pickupTime,
      orderGoodsId: goods.orderGoodsId,
      isReviewWritten: isReviewWritten,
    );
  }
}

@freezed
class OrderGoodsDTO with _$OrderGoodsDTO {
  const factory OrderGoodsDTO({
    required String orderGoodsId,
    String? goodsName,
    required int quantity,
    required int salePrice,
  }) = _OrderGoodsDTO;

  factory OrderGoodsDTO.fromJson(Map<String, dynamic> json) =>
      _$OrderGoodsDTOFromJson(json);
}
