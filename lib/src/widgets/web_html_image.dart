import 'package:flutter/material.dart';

/// 웹에서 원격 사진을 <img> 태그로 표시한다.
///
/// 캔버스에 그리는 기본 방식은 사진 서버의 CORS 헤더가 필요한데,
/// <img> 태그는 헤더가 없어도 표시할 수 있다.
/// DecorationImage에는 쓸 수 없어 위젯으로 배치해야 한다.
class WebHtmlImage extends StatelessWidget {
  const WebHtmlImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.borderRadius = 0,
    this.errorBuilder,
  });

  final String url;
  final double? width;
  final double? height;
  final double borderRadius;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        // 키가 없으면 목록에서 사진을 지웠을 때 <img>가 재사용되어
        // 이전 사진이 그대로 남는다
        key: ValueKey(url),
        width: width,
        height: height,
        fit: BoxFit.cover,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder:
            errorBuilder ??
            (_, __, ___) => SizedBox(
              width: width,
              height: height,
              child: const ColoredBox(
                color: Colors.grey,
                child: Icon(Icons.error, color: Colors.white),
              ),
            ),
      ),
    );
  }
}
