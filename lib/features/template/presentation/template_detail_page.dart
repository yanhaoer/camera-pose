import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../core/widgets/network_image_with_fallback.dart';
import '../../../shared/providers/app_providers.dart';

/// 模板详情页（对标极简设计图：顶部大图、纯白圆角卡片、数字编号姿势要点、极简纯黑「开始跟拍」主按钮）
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
                        backgroundColor: Colors.white.withOpacity(0.88),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 17),
                          color: AppColors.textPrimary,
                          onPressed: () => context.pop(),
                        ),
                      ),
                    ),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.88),
                          child: IconButton(
                            icon: Icon(
                              template.isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 20,
                              color: template.isFavorite
                                  ? AppColors.error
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
                                    backgroundColor: AppColors.brandDark,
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

                  // 纯白圆角详情卡片主体
                  SliverToBoxAdapter(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 顶部极简拖拽把手
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: AppColors.borderLight,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),

                          // 标题
                          Text(
                            template.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 10),

                          // 极简浅灰胶囊标签行
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: template.tags.map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppColors.bannerBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '#$tag',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 18),

                          // 拍摄姿势编号步骤
                          ...template.shootingTips.asMap().entries.map((entry) {
                            final idx = entry.key + 1;
                            final tip = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$idx. ',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                      height: 1.45,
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

                          const SizedBox(height: 16),

                          // 拍摄参数小卡片 (场景、难度、焦段)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppColors.bannerBg,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildParamCol(
                                  icon: Icons.location_on_outlined,
                                  label: '拍摄场景',
                                  value: template.scene,
                                ),
                                Container(width: 1, height: 28, color: AppColors.borderLight),
                                _buildParamCol(
                                  icon: Icons.auto_graph_outlined,
                                  label: '动作难度',
                                  value: template.difficulty,
                                ),
                                Container(width: 1, height: 28, color: AppColors.borderLight),
                                _buildParamCol(
                                  icon: Icons.camera_outlined,
                                  label: '建议焦段',
                                  value: template.focalLength,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // 灵感解读
                          const Text(
                            '灵感解读',
                            style: AppTextStyles.title,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            template.description,
                            style: AppTextStyles.bodySecondary,
                          ),

                          const SizedBox(height: 24),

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
                                height: 156,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: similar.length,
                                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                                  itemBuilder: (context, index) {
                                    final item = similar[index];
                                    return GestureDetector(
                                      onTap: () => context.push('/template/${item.id}'),
                                      child: SizedBox(
                                        width: 108,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(12),
                                                child: NetworkImageWithFallback(
                                                  imageUrl: item.coverUrl,
                                                  fit: BoxFit.cover,
                                                  width: 108,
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
                            loading: () => const SizedBox(height: 156),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // 底部固定操作区：极简纯黑「开始跟拍」大胶囊按钮
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.cardBackground,
                    border: Border(
                      top: BorderSide(color: AppColors.divider, width: 0.8),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      height: 50,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          context.push(
                            '/camera?refUrl=${Uri.encodeComponent(template.referenceImageUrl)}&templateId=${template.id}&templateTitle=${Uri.encodeComponent(template.title)}',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandDark,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Text(
                          '开始跟拍',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: AppColors.brandDark),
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
        Icon(icon, size: 17, color: AppColors.textSecondary),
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
