import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:magambell/src/core/config/environment.dart';
import 'package:magambell/src/core/router/app_router.dart';
import 'package:magambell/src/core/utils/talker_instance.dart';
import 'package:magambell/src/features/admin/web/admin_web_app.dart';
import 'package:magambell/src/features/admin/web/admin_web_router.dart';

/// 관리자 웹 진입점.
///
/// 빌드/배포는 scripts/deploy-admin-web.sh 를 사용한다.
/// (flutter build web을 직접 실행하면 .env의 비밀키까지 함께 배포된다)
Future<void> main() async {
  MgTalker.init();
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  Environment.newInstance(
    const String.fromEnvironment('FLAVOR', defaultValue: 'prod') == 'dev'
        ? BuildType.dev
        : BuildType.prod,
  );
  KakaoSdk.init(javaScriptAppKey: Environment.kakaoJavascriptKey);

  runApp(
    ProviderScope(
      // 인터셉터가 앱 라우터 대신 관리자 웹 라우터를 쓰게 한다
      overrides: [
        appRouterProvider.overrideWith(
          (ref) => ref.watch(adminWebRouterProvider),
        ),
      ],
      child: const AdminWebApp(),
    ),
  );
}
