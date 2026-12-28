import 'dart:developer' show log;

import 'package:shared_preferences/shared_preferences.dart';

/// 해당 키를 가지고 데이터 IO
/// 저장할거 있을때마다 키 추가해서 세이브
class SharedPreferenceKey {
  /// 저장된 주소 목록
  static const defaultAddress = 'defaultAddress';

  /// Visual Logger 표시 여부
  static const showVisualLogger = 'showVisualLogger';

  /// 오픈 요청한 지역
  static const requestedRegion = 'requestedRegion';
  
  /// 리뷰 리마인드 팝업
  static const reviewReminderCount = 'reviewReminderCount';
  static const reviewREminderLastDate = 'reviewReminderLastDate';
}

/// 실제 데이터 IO 하는부분
class SharedPreferenceStore {
  factory SharedPreferenceStore() => _instance;

  static final _instance = SharedPreferenceStore._private();

  late Future<SharedPreferences> _sharedPreferences;

  SharedPreferenceStore._private() {
    _sharedPreferences = _initSharedPreference();
  }

  Future<SharedPreferences> _initSharedPreference() async {
    return await SharedPreferences.getInstance();
  }

  /// 저장된 주소 목록 저장
  Future<void> setAddress(int defaultAddressId) async {
    try {
      await (await _sharedPreferences).setInt(
        SharedPreferenceKey.defaultAddress,
        defaultAddressId,
      );
    } catch (e) {
      log('Error saving addresses to storage: $e');
    }
  }

  /// 저장된 주소 목록 가져오기
  Future<int?> getAddress() async {
    try {
      return (await _sharedPreferences).getInt(
        SharedPreferenceKey.defaultAddress,
      );
    } catch (e) {
      log('Error loading addresses from storage: $e');
      return null;
    }
  }

  /// 주소 삭제
  // Future<void> clearAddress() async {
  //   try {
  //     await (await _sharedPreferences).remove(
  //       SharedPreferenceKey.defaultAddress,
  //     );
  //   } catch (e) {
  //     log('Error clearing addresses from storage: $e');
  //   }
  // }

  /// 모든 데이터 삭제
  Future<void> clearAll() async {
    try {
      await (await _sharedPreferences).clear();
    } catch (e) {
      log('Error clearing all data from storage: $e');
    }
  }

  /// Visual Logger 표시 여부 저장
  Future<void> setShowVisualLogger(bool value) async {
    try {
      await (await _sharedPreferences).setBool(
        SharedPreferenceKey.showVisualLogger,
        value,
      );
    } catch (e) {
      log('Error saving visual logger visibility: $e');
    }
  }

  /// Visual Logger 표시 여부 가져오기
  Future<bool> getShowVisualLogger() async {
    try {
      return (await _sharedPreferences).getBool(
            SharedPreferenceKey.showVisualLogger,
          ) ??
          true;
    } catch (e) {
      log('Error loading visual logger visibility: $e');
      return false;
    }
  }

  /// 오픈 요청한 지역 저장
  // TODO: 삭제 검토
  Future<void> setRequestedRegion(int region) async {
    try {
      await (await _sharedPreferences).setInt(
        SharedPreferenceKey.requestedRegion,
        region,
      );
    } catch (e) {
      log('Error saving requested region: $e');
    }
  }

  /// 오픈 요청한 지역 가져오기
  Future<int?> getRequestedRegion() async {
    try {
      return (await _sharedPreferences).getInt(
        SharedPreferenceKey.requestedRegion,
      );
    } catch (e) {
      log('Error loading requested region: $e');
      return null;
    }
  }

  /// 오픈 요청한 지역 삭제
  Future<void> clearRequestedRegion() async {
    try {
      await (await _sharedPreferences).remove(
        SharedPreferenceKey.requestedRegion,
      );
    } catch (e) {
      log('Error clearing requested region: $e');
    }
  }

  /// 리뷰 리마인드 팝업
  Future<int> getReviewReminderCount(String orderId) async =>
      (await _sharedPreferences)
          .getInt('${SharedPreferenceKey.reviewReminderCount}_$orderId') ?? 0;

  Future<String?> getReviewReminderLastDate() async =>
      (await _sharedPreferences)
          .getString(SharedPreferenceKey.reviewREminderLastDate);

  Future<bool> setReviewReminderCount(String orderId, int count) async =>
      (await _sharedPreferences)
          .setInt('${SharedPreferenceKey.reviewReminderCount}_$orderId', count);
  
  Future<void> saveReviewReminderShown(String orderId, String today) async {
    final prefs = await _sharedPreferences;
    final count = await getReviewReminderCount(orderId);
    final isCountSaved = await prefs.setInt(
      '${SharedPreferenceKey.reviewReminderCount}_$orderId', count + 1);
    final isDateSaved = await prefs.setString(
      SharedPreferenceKey.reviewREminderLastDate, today);
    if (!isCountSaved || !isDateSaved) {
      throw StateError('리뷰 리마인드 노출 기록 저장 실패');
    }
  }
}
