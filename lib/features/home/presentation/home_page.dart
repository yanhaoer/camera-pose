import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../shared/providers/app_providers.dart';
import 'widgets/banner_carousel.dart';
import 'widgets/category_horizontal_list.dart';
import 'widgets/waterfall_template_card.dart';

/// 首页：今日灵感 Banner、热门分类、双列灵感推荐瀑布流、AI拍照入口
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Future<void> _handleRefresh() async {
    ref.invalidate(templatesListProvider);
    ref.invalidate(categoriesProvider);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final templatesAsync = ref.watch(templatesListProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.brandPink,
          backgroundColor: AppColors.cardBackground,
          onRefresh: _handleRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // 顶部自定义品牌 Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    children: [
                      // 品牌 Logo 与问候
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: const BoxDecoration(
                                    color: AppColors.brandPink,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const Text(
                                  '拍得好看',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              '今天也想拍点好看的 ✨',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // AI拍照助手快捷入口
                      GestureDetector(
                        onTap: () => context.push('/ai-assistant'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.lightPink,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.brandPink.withOpacity(0.4)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: AppColors.textPrimary,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'AI 助手',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // 搜索入口
                      GestureDetector(
                        onTap: () => context.push('/template-search'),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: const Icon(
                            Icons.search_rounded,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 今日灵感 Banner 轮播
              templatesAsync.when(
                data: (list) {
                  final bannerList = list.take(3).toList();
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: BannerCarousel(
                        bannerTemplates: bannerList,
                        onBannerTap: (t) => context.push('/template/${t.id}'),
                      ),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: SizedBox(height: 180),
                ),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              // 分类横向选择栏
              categoriesAsync.when(
                data: (cats) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: CategoryHorizontalList(
                      categories: cats,
                      selectedCategoryId: selectedCategory,
                      onSelectCategory: (id) {
                        ref.read(selectedCategoryProvider.notifier).state = id;
                      },
                    ),
                  ),
                ),
                loading: () => const SliverToBoxAdapter(child: SizedBox(height: 40)),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              // Section 标题：精选跟拍灵感
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '为你推荐',
                        style: AppTextStyles.title,
                      ),
                      GestureDetector(
                        onTap: () => context.go('/discover'),
                        child: const Row(
                          children: [
                            Text(
                              '查看全部',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 瀑布流模板列表
              templatesAsync.when(
                data: (list) {
                  if (list.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyPlaceholder(
                        title: '暂无对应分类灵感',
                        subtitle: '去发现页看看其他精选姿势吧',
                        buttonText: '去发现',
                        onButtonPressed: () => context.go('/discover'),
                      ),
                    );
                  }

                  return SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.62,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = list[index];
                          return WaterfallTemplateCard(
                            template: item,
                            onTap: () => context.push('/template/${item.id}'),
                            onFavoriteTap: () {
                              ref.read(favoritesProvider.notifier).toggleFavorite(item.id);
                              ref.invalidate(templatesListProvider);
                            },
                          );
                        },
                        childCount: list.length,
                      ),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(color: AppColors.brandPink),
                    ),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: EmptyPlaceholder(
                    title: '加载失败',
                    subtitle: e.toString(),
                    buttonText: '重试',
                    onButtonPressed: () => ref.refresh(templatesListProvider),
                  ),
                ),
              ),

              // 底部安全留白
              const SliverToBoxAdapter(
                child: SizedBox(height: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

