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
          path: '/discover',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DiscoverPage(),
          ),
        ),
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomePage(),
          ),
        ),
        GoRoute(
          path: '/album',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: AlbumPage(),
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
      path: '/favorites',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const FavoritesPage(),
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

/// 主导航脚手架：对标 SHUTTER 5 Tab 极简轻量线性导航栏
/// [0: 매거진 / 灵感集]  [1: 셔터 / 跟拍相机]  [2: 홈 / 首页]  [3: 최근 본 / 照片日记]  [4: 마이 / 个人中心]
class MainScaffoldShell extends StatelessWidget {
  final Widget child;

  const MainScaffoldShell({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/discover')) return 0;
    if (location.startsWith('/camera')) return 1;
    if (location.startsWith('/home')) return 2;
    if (location.startsWith('/album')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 2; // 默认首页
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/discover');
        break;
      case 1:
        context.push('/camera');
        break;
      case 2:
        context.go('/home');
        break;
      case 3:
        context.go('/album');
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
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 0.8),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                _buildNavItem(
                  context,
                  index: 0,
                  isSelected: selectedIndex == 0,
                  icon: Icons.menu_book_outlined,
                  selectedIcon: Icons.menu_book_rounded,
                  label: '灵感集',
                  subLabel: '매거진',
                ),
                _buildNavItem(
                  context,
                  index: 1,
                  isSelected: selectedIndex == 1,
                  icon: Icons.camera_alt_outlined,
                  selectedIcon: Icons.camera_alt_rounded,
                  label: '跟拍',
                  subLabel: '셔터',
                ),
                _buildNavItem(
                  context,
                  index: 2,
                  isSelected: selectedIndex == 2,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: '首页',
                  subLabel: '홈',
                ),
                _buildNavItem(
                  context,
                  index: 3,
                  isSelected: selectedIndex == 3,
                  icon: Icons.history_rounded,
                  selectedIcon: Icons.history_toggle_off_rounded,
                  label: '日记',
                  subLabel: '최근 본',
                ),
                _buildNavItem(
                  context,
                  index: 4,
                  isSelected: selectedIndex == 4,
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  label: '我的',
                  subLabel: '마이',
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
    required String subLabel,
  }) {
    final color = isSelected ? AppColors.textPrimary : AppColors.textMuted;

    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index, context),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              size: 21,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
