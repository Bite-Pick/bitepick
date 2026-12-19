import 'dart:js_interop';

// web/index.html에 정의한 함수
@JS('bitepickSearchAddress')
external JSPromise<JSString?> _searchAddress();

@JS('bitepickGeocode')
external JSPromise<JSArray<JSNumber>?> _geocode(JSString address, JSString key);

/// 우편번호 팝업을 띄우고 선택한 주소를 반환한다. 닫으면 null.
Future<String?> searchAddressOnWeb() async =>
    (await _searchAddress().toDart)?.toDart;

/// 주소를 (위도, 경도)로 바꾼다. 실패하면 null.
Future<(double, double)?> geocodeOnWeb(String address, String jsKey) async {
  try {
    final result = await _geocode(address.toJS, jsKey.toJS).toDart;
    if (result == null) return null;
    final values = result.toDart;
    return (values[0].toDartDouble, values[1].toDartDouble);
  } catch (_) {
    return null;
  }
}
