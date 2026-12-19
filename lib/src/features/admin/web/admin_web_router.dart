import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:magambell/src/core/router/app_router.dart';
import 'package:magambell/src/features/admin/presentation/admin_banner_list_screen.dart';
import 'package:magambell/src/features/admin/presentation/admin_home_screen.dart';
import 'package:magambell/src/features/admin/presentation/admin_pending_store_detail_screen.dart';
import 'package:magambell/src/features/admin/presentation/admin_pending_store_list_screen.dart';
import 'package:magambell/src/features/admin/presentation/admin_registered_store_detail_screen.dart';
import 'package:magambell/src/features/admin/presentation/admin_registered_store_list_screen.dart';
import 'package:magambell/src/features/admin/web/admin_web_login_screen.dart';
import 'package:magambell/src/features/auth/domain/entities/user_role.dart';
import 'package:magambell/src/features/auth/providers/auth_token_manager.dart';
import 'package:magambell/src/features/user/providers/user.provider.dart';

/// 관리자 웹 전용 라우터.
///
/// 관리자 화면들이 앱의 타입 라우트로 이동하므로 경로는 app_router와 같아야 한다.
final adminWebRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/admin',
    navigatorKey: GlobalVariable.navigatorKey,
    redirect: (context, state) async {
      final isLogin = state.uri.path == '/auth';
      if (await _isAdmin(ref)) return isLogin ? '/admin' : null;
      return isLogin ? null : '/auth';
    },
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/admin'),
      GoRoute(path: '/auth', builder: (_, __) => const AdminWebLoginScreen()),
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminHomeScreen(),
        routes: [
          GoRoute(
            path: 'banner',
            builder: (_, __) => const AdminBannerListScreen(),
          ),
          GoRoute(
            path: 'waiting-store',
            builder: (_, __) => const AdmingPendingStoreListScreen(),
            routes: [
              GoRoute(
                path: 'approval',
                // 새로고침하면 extra가 사라지므로 목록으로 돌려보낸다
                redirect: (_, state) =>
                    state.extra is AdminPendingStoreDetailExtra
                    ? null
                    : '/admin/waiting-store',
                builder: (_, state) => AdminPendingStoreDetailScreen(
                  store: (state.extra! as AdminPendingStoreDetailExtra)
                      .pendingStore,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'approved-store',
            builder: (_, __) => const AdminRegisteredStoreListScreen(),
            routes: [
              GoRoute(
                path: 'management',
                redirect: (_, state) =>
                    state.extra is AdminRegisteredStoreDetailExtra
                    ? null
                    : '/admin/approved-store',
                builder: (_, state) => AdminRegisteredStoreDetailScreen(
                  store: (state.extra! as AdminRegisteredStoreDetailExtra)
                      .registeredStore,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

Future<bool> _isAdmin(Ref ref) async {
  try {
    if (await ref.read(authTokenManagerProvider.future) == null) return false;
    final user = await ref.read(userStateProvider.future);
    return user?.userRole == UserRole.admin;
  } catch (_) {
    return false;
  }
}
