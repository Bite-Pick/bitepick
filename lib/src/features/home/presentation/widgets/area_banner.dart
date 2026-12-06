import 'package:flutter/material.dart';
import 'package:magambell/src/widgets/base_svg_icon.dart';

class AreaBanner extends StatelessWidget {
  const AreaBanner._({
    required this.message,
    required this.ctaLabel,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onCtaTapped,
    this.borderColor,
  });

  AreaBanner.noStore({
    required VoidCallback onCtaTapped,
  }) : this._(
         message: '이 지역엔 아직 매장이 없어요.',
         ctaLabel: '서비스 지역 매장 보기',
         backgroundColor: const Color(0xFFE3EEFF),
         foregroundColor: const Color(0xFF0C4596),
         onCtaTapped: onCtaTapped,
       );

  AreaBanner.otherArea({required VoidCallback onCtaTapped})
    : this._(
        message: '다른 지역 매장도 궁금하신가요?',
        ctaLabel: '다른 지역 매장 보기',
        backgroundColor: const Color(0xFFFFF8C7),
        foregroundColor: const Color(0xFFB45309),
        borderColor: const Color(0xFFFFEE7B),
        onCtaTapped: onCtaTapped,
    );

  final String message;
  final String ctaLabel;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onCtaTapped;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: borderColor == null
            ? null
            : Border(bottom: BorderSide(color: borderColor!, width: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BaseSvgIcon.megaphone(size: 20, color: foregroundColor),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Pretendard',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5,
                letterSpacing: -0.325,
                color: foregroundColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onCtaTapped,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ctaLabel,
                  style: TextStyle(
                    fontFamily: 'Pretendard',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                    letterSpacing: -0.325,
                    color: foregroundColor,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: foregroundColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
