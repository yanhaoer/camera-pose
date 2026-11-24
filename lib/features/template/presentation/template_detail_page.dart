import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../core/widgets/network_image_with_fallback.dart';
import '../../../shared/providers/app_providers.dart';

/// 模板详情页：大图展示、拍摄机位建议、动作拆解、相似模板、开始跟拍
class TemplateDetailPage extends ConsumerWidget {
  final String templateId;

  const TemplateDetailPage({super.key, required this.templateId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templateAsync = ref.watch(templateDetailProvider(templateId));
    final allTemplatesAsync = ref.watch(templatesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: templateAsync.when(
        data: (template) {
          if (template == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('模板详情')),
              body: EmptyPlaceholder(
                title: '模板不存在或已被移除',
                buttonText: '返回上一页',
                onButtonPressed: () => context.pop(),
              ),
            );
          }

          return Stack(
            children: [
              // 滚动内容区域
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // 顶部大图沉浸式展示
                  SliverAppBar(
                    expandedHeight: 460,
                    pinned: true,
                    backgroundColor: AppColors.cardBackground,
                    leading: Padding(
                      padding: const EdgeInsets.all(8),
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.85),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                          color: AppColors.textPrimary,
                          onPressed: () => context.pop(),
                        ),
                      ),
                    ),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.85),
                          child: IconButton(
                            icon: Icon(
                              template.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 20,
                              color: template.isFavorite
                                  ? AppColors.brandPink
                                  : AppColors.textPrimary,
                            ),
                            onPressed: () async {
                              final isFav = await ref
                                  .read(favoritesProvider.notifier)
                                  .toggleFavorite(template.id);
                              ref.invalidate(templateDetailProvider(template.id));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(isFav ? '已加入收藏夹 ❤️' : '已取消收藏'),
                                    duration: const Duration(seconds: 1),
                                    backgroundColor: AppColors.textPrimary,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: NetworkImageWithFallback(
                        imageUrl: template.coverUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // 详情主体内容
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 标题与分类标签
                          Text(
                            template.title,
                            style: AppTextStyles.headingMedium,
                          ),
                          const SizedBox(height: 8),

                          // 标签行
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              ...template.tags.map(
                                (tag) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightPink,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '#$tag',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // 拍摄参数小卡片 (场景、难度、焦段)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildParamCol(
                                  icon: Icons.location_on_outlined,
                                  label: '拍摄场景',
                                  value: template.scene,
                                ),
                                Container(width: 1, height: 32, color: AppColors.divider),
                                _buildParamCol(
                                  icon: Icons.auto_graph_outlined,
                                  label: '动作难度',
                                  value: template.difficulty,
                                ),
                                Container(width: 1, height: 32, color: AppColors.divider),
                                _buildParamCol(
                                  icon: Icons.camera_outlined,
                                  label: '建议焦段',
                                  value: template.focalLength,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 灵感理念描述
                          const Text(
                            '灵感解读',
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            template.description,
                            style: AppTextStyles.body,
                          ),

                          const SizedBox(height: 24),

                          // 拍摄姿势与技巧指导
                          const Text(
                            '姿势与机位技巧',
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: 12),
                          ...template.shootingTips.asMap().entries.map((entry) {
                            final idx = entry.key + 1;
                            final tip = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    margin: const EdgeInsets.only(right: 10, top: 1),
                                    decoration: const BoxDecoration(
                                      color: AppColors.brandPink,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$idx',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      tip,
                                      style: AppTextStyles.body,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          const SizedBox(height: 28),

                          // 相似模板推荐
                          const Text(
                            '相似灵感推荐',
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: 12),
                          allTemplatesAsync.when(
                            data: (list) {
                              final similar = list.where((t) => t.id != template.id).take(4).toList();
                              return SizedBox(
                                height: 160,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: similar.length,
                                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                                  itemBuilder: (context, index) {
                                    final item = similar[index];
                                    return GestureDetector(
                                      onTap: () => context.push('/template/${item.id}'),
                                      child: SizedBox(
                                        width: 110,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(12),
                                                child: NetworkImageWithFallback(
                                                  imageUrl: item.coverUrl,
                                                  fit: BoxFit.cover,
                                                  width: 110,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              item.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                            loading: () => const SizedBox(height: 160),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // 底部固定操作区
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // 收藏按钮
                      InkWell(
                        onTap: () async {
                          final isFav = await ref
                              .read(favoritesProvider.notifier)
                              .toggleFavorite(template.id);
                          ref.invalidate(templateDetailProvider(template.id));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isFav ? '已加入收藏夹 ❤️' : '已取消收藏'),
                                duration: const Duration(seconds: 1),
                                backgroundColor: AppColors.textPrimary,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.divider, width: 1.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            template.isFavorite
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: template.isFavorite
                                ? AppColors.brandPink
                                : AppColors.textSecondary,
                            size: 24,
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      // 开始跟拍主按钮
                      Expanded(
                        child: AppButton(
                          text: '开始跟拍此姿势',
                          icon: Icons.camera_alt_outlined,
                          height: 48,
                          onPressed: () {
                            context.push(
                              '/camera?refUrl=${Uri.encodeComponent(template.referenceImageUrl)}&templateId=${template.id}&templateTitle=${Uri.encodeComponent(template.title)}',
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: AppColors.brandPink),
          ),
        ),
        error: (e, _) => Scaffold(
          appBar: AppBar(title: const Text('模板详情')),
          body: Center(child: Text('加载失败: $e')),
        ),
      ),
    );
  }

  Widget _buildParamCol({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

