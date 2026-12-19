import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kakao_flutter_sdk/kakao_flutter_sdk.dart';
import 'package:magambell/src/constants/assets.dart';
import 'package:magambell/src/constants/index.dart';
import 'package:magambell/src/core/config/environment.dart';
import 'package:magambell/src/core/extensions/widget_extension.dart';
import 'package:magambell/src/core/theme/mg_color.dart';
import 'package:magambell/src/core/utils/talker_instance.dart';
import 'package:magambell/src/features/admin/web/naver_login.dart';
import 'package:magambell/src/features/auth/data/repositories/auth_repository.dart';
import 'package:magambell/src/features/auth/domain/entities/auth_provider_type.dart';
import 'package:magambell/src/features/auth/domain/entities/user_role.dart';
import 'package:magambell/src/features/auth/providers/auth_token_manager.dart';
import 'package:magambell/src/features/user/providers/user.provider.dart';
import 'package:magambell/src/widgets/base_scaffold.dart';
import 'package:magambell/src/widgets/mg_button.dart';

class AdminWebLoginScreen extends ConsumerStatefulWidget {
  const AdminWebLoginScreen({super.key});

  @override
  ConsumerState<AdminWebLoginScreen> createState() =>
      _AdminWebLoginScreenState();
}

class _AdminWebLoginScreenState extends ConsumerState<AdminWebLoginScreen> {
  bool _isLoading = false;
  String? _error;

  Future<String?> _kakaoToken() async =>
      (await UserApi.instance.loginWithKakaoAccount()).accessToken;

  // 팝업 차단을 피하려면 버튼 클릭 직후에 바로 호출해야 한다
  Future<String?> _naverToken() =>
      loginWithNaverOnWeb(Environment.naverLoginClientId);

  Future<void> _login(
    AuthProviderType providerType,
    Future<String?> Function() getToken,
  ) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final socialToken = await getToken();
      if (socialToken == null) {
        _fail('로그인이 취소됐거나 팝업이 차단됐어요.');
        return;
      }
      final tokens = await ref
          .read(authRepositoryProvider)
          .authenticateWithSocial(
            providerType: providerType,
            authCode: socialToken,
          );
      if (tokens == null) {
        // 웹에서는 서버가 CORS로 토큰 헤더를 노출해야 읽을 수 있다
        _fail('로그인 토큰을 받지 못했어요.');
        return;
      }
      final tokenManager = ref.read(authTokenManagerProvider.notifier);
      await tokenManager.saveTokens(tokens);
      ref.invalidate(userStateProvider);
      final user = await ref.read(userStateProvider.future);
      if (user?.userRole != UserRole.admin) {
        await tokenManager.deleteTokens();
        ref.invalidate(userStateProvider);
        _fail('관리자 계정이 아니에요.');
        return;
      }
      if (mounted) context.go('/admin');
    } catch (e, stackTrace) {
      talker.error('[ADMIN WEB] login failed', e, stackTrace);
      _fail('로그인에 실패했어요. 잠시 후 다시 시도해 주세요.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _error = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: MgSizes.md,
          children: [
            Image.asset(R.ASSETS_LOGO_LOGO_LOGIN_PNG, width: 128),
            const Text('바이트픽 관리자'),
            if (_isLoading) const CircularProgressIndicator(),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            MgButton(
              onPressed: _isLoading
                  ? null
                  : () => _login(AuthProviderType.KAKAO, _kakaoToken),
              backgroundColor: MgColorScheme.primary,
              content: const Text('카카오계정으로 로그인'),
            ),
            MgButton(
              onPressed: _isLoading
                  ? null
                  : () => _login(AuthProviderType.NAVER, _naverToken),
              backgroundColor: const Color(0xFF36AE3C),
              content: const Text(
                '네이버로 로그인',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ).margin(horizontal: MgSizes.size48),
      ),
    );
  }
}
