import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_assistant/presentation/ai_assistant_page.dart';
import '../features/album/presentation/album_page.dart';
import '../features/camera/presentation/camera_page.dart';
import '../features/discover/presentation/discover_page.dart';
import '../features/favorites/presentation/favorites_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/profile/presentation/profile_edit_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/profile/presentation/settings_page.dart';
import '../features/result/presentation/result_page.dart';
import '../features/template/presentation/template_detail_page.dart';
import '../features/template/presentation/template_search_page.dart';
import 'theme/app_colors.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

/// 全局路由配置
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    // 主框架 Bottom Tab Shell
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainScaffoldShell(child: child);
      },
      routes: [
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomePage(),
          ),
        ),
        GoRoute(
          path: '/discover',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DiscoverPage(),
          ),
        ),
        GoRoute(
          path: '/favorites',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: FavoritesPage(),
          ),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfilePage(),
          ),
        ),
      ],
    ),

    // 独立全屏页面（不展示底部导航）
    GoRoute(
      path: '/camera',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final refUrl = state.uri.queryParameters['refUrl'];
        final templateId = state.uri.queryParameters['templateId'];
        final templateTitle = state.uri.queryParameters['templateTitle'];
        return CameraPage(
          initialReferenceUrl: refUrl,
          templateId: templateId,
          templateTitle: templateTitle,
        );
      },
    ),
    GoRoute(
      path: '/template/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return TemplateDetailPage(templateId: id);
      },
    ),
    GoRoute(
      path: '/template-search',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const TemplateSearchPage(),
    ),
    GoRoute(
      path: '/result',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final photoPath = extra['photoPath'] as String? ?? '';
        final templateTitle = extra['templateTitle'] as String? ?? '自由拍照';
        final templateId = extra['templateId'] as String?;
        return ResultPage(
          photoPath: photoPath,
          templateTitle: templateTitle,
          templateId: templateId,
        );
      },
    ),
    GoRoute(
      path: '/album',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AlbumPage(),
    ),
    GoRoute(
      path: '/profile/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ProfileEditPage(),
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/ai-assistant',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AiAssistantPage(),
    ),
  ],
);

/// 主导航脚手架，包含中间突出拍照按钮与精致日韩系圆角导航栏
class MainScaffoldShell extends StatelessWidget {
  final Widget child;

  const MainScaffoldShell({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/discover')) return 1;
    if (location.startsWith('/favorites')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/discover');
        break;
      case 2:
        // 中间拍照按钮
        context.push('/camera');
        break;
      case 3:
        context.go('/favorites');
        break;
      case 4:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                  context,
                  index: 0,
                  isSelected: selectedIndex == 0,
                  icon: Icons.cottage_outlined,
                  selectedIcon: Icons.cottage_rounded,
                  label: '首页',
                ),
                _buildNavItem(
                  context,
                  index: 1,
                  isSelected: selectedIndex == 1,
                  icon: Icons.explore_outlined,
                  selectedIcon: Icons.explore_rounded,
                  label: '发现',
                ),
                // 中间突出拍摄按钮
                _buildCenterCameraButton(context),
                _buildNavItem(
                  context,
                  index: 3,
                  isSelected: selectedIndex == 3,
                  icon: Icons.favorite_border_rounded,
                  selectedIcon: Icons.favorite_rounded,
                  label: '收藏',
                ),
                _buildNavItem(
                  context,
                  index: 4,
                  isSelected: selectedIndex == 4,
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  label: '我的',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required bool isSelected,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    final color = isSelected ? AppColors.textPrimary : AppColors.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index, context),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              size: 22,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterCameraButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _onItemTapped(2, context),
      child: Container(
        width: 52,
        height: 52,
        margin: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(
          color: AppColors.brandPink,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.brandPink.withOpacity(0.5),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.camera_alt_rounded,
            color: AppColors.textPrimary,
            size: 26,
          ),
        ),
      ),
    );
  }
}

