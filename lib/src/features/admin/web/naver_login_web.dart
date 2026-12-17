import 'dart:js_interop';

// web/index.html에 정의한 함수
@JS('bitepickNaverLogin')
external JSPromise<JSString?> _naverLogin(JSString clientId);

/// 네이버 로그인 팝업을 띄우고 access token을 반환한다. 취소하면 null.
Future<String?> loginWithNaverOnWeb(String clientId) async =>
    (await _naverLogin(clientId.toJS).toDart)?.toDart;
