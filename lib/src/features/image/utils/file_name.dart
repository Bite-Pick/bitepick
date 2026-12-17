import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';

int getId() => DateTime.now().microsecondsSinceEpoch;

int _webFileCount = 0;

/// S3 키로 쓰는 파일명.
/// 웹은 원본 파일명(한글·공백 포함 가능)이 그대로 넘어오므로 안전한 이름으로 바꾼다.
String getFileName(XFile file) {
  if (!kIsWeb) return file.name;
  final ext = file.name.contains('.')
      ? file.name.split('.').last.toLowerCase()
      : 'jpg';
  // 웹의 시간은 밀리초까지라 여러 장을 한 번에 고르면 겹치므로 순번을 붙인다
  return 'web_${getId()}_${_webFileCount++}.$ext';
}
