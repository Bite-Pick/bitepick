import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';

/// 선택한 이미지 파일의 미리보기용 ImageProvider.
/// 웹에서는 파일 경로가 blob URL이라 NetworkImage로 읽는다.
ImageProvider xFileImage(XFile file) =>
    kIsWeb ? NetworkImage(file.path) : FileImage(File(file.path));
