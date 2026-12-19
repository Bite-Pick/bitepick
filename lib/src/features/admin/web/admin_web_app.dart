import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:magambell/src/core/theme/mg_theme.dart';
import 'package:magambell/src/features/admin/web/admin_web_router.dart';

/// 모바일 화면을 그대로 쓰므로 넓은 창에서는 가운데 정렬한다.
const double _maxContentWidth = 560;

class AdminWebApp extends ConsumerWidget {
  const AdminWebApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminWebRouterProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        // designSize를 창 크기와 같게 두어 .w/.h가 데스크탑에서 커지지 않게 한다
        return ScreenUtilInit(
          designSize: constraints.biggest,
          builder: (_, __) => MaterialApp.router(
            title: '바이트픽 관리자',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ko')],
            theme: MgTheme.getInstance().themeData,
            // 마우스 드래그로도 가로 사진 목록을 넘길 수 있게 한다
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              dragDevices: PointerDeviceKind.values.toSet(),
            ),
            routerConfig: router,
            builder: (context, child) {
              final media = MediaQuery.of(context);
              final width = media.size.width.clamp(0.0, _maxContentWidth);
              return ColoredBox(
                color: const Color(0xFFF2F2F2),
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: MediaQuery(
                      data: media.copyWith(
                        size: Size(width, media.size.height),
                        textScaler: TextScaler.noScaling,
                      ),
                      child: child!,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
