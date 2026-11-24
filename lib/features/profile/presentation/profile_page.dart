import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/network_image_with_fallback.dart';
import '../../../shared/providers/app_providers.dart';

/// 个人中心页面
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final albumAsync = ref.watch(albumProvider);
    final favoritesAsync = ref.watch(favoritesProvider);

    final shotCount = albumAsync.value?.length ?? 0;
    final favCount = favoritesAsync.value?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('个人中心'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // 个人名片卡片
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          // 头像
                          ClipRRect(
                            borderRadius: BorderRadius.circular(36),
                            child: NetworkImageWithFallback(
                              imageUrl: profile.avatarUrl,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 16),
                          // 昵称与简介
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        profile.nickname,
                                        style: AppTextStyles.title,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () => context.push('/profile/edit'),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.lightPink,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          '编辑资料',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  profile.bio,
                                  style: AppTextStyles.caption,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      const Divider(color: AppColors.divider),
                      const SizedBox(height: 14),

                      // 数据统计栏
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem('跟拍照片', '$shotCount', () => context.push('/album')),
                          Container(width: 1, height: 24, color: AppColors.divider),
                          _buildStatItem('我的收藏', '$favCount', () => context.go('/favorites')),
                          Container(width: 1, height: 24, color: AppColors.divider),
                          _buildStatItem('拍摄足迹', '6 座城市', () {}),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 核心功能入口列表
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildMenuTile(
                        icon: Icons.photo_library_outlined,
                        title: '照片日记',
                        subtitle: '$shotCount 张已保存成片',
                        onTap: () => context.push('/album'),
                      ),
                      const Divider(color: AppColors.divider, indent: 56),
                      _buildMenuTile(
                        icon: Icons.favorite_border_rounded,
                        title: '灵感收藏夹',
                        subtitle: '$favCount 个心动模板',
                        onTap: () => context.go('/favorites'),
                      ),
                      const Divider(color: AppColors.divider, indent: 56),
                      _buildMenuTile(
                        icon: Icons.auto_awesome_outlined,
                        title: 'AI 拍照姿势助手',
                        subtitle: '智能构图与角度解析',
                        onTap: () => context.push('/ai-assistant'),
                      ),
                      const Divider(color: AppColors.divider, indent: 56),
                      _buildMenuTile(
                        icon: Icons.settings_outlined,
                        title: '系统与相机设置',
                        subtitle: '权限、画质与隐私配置',
                        onTap: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // 美学寄语卡片
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.lightPink.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.brandPink.withOpacity(0.3)),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        '“ 每一个想要记录的瞬间，都值得被温柔对待。 ”',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandPink),
        ),
        error: (e, _) => Center(child: Text('加载个人资料失败: $e')),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: AppColors.lightPink,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
      title: Text(title, style: AppTextStyles.body),
      subtitle: Text(subtitle, style: AppTextStyles.caption),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textSecondary),
    );
  }
}

