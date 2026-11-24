import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../shared/providers/app_providers.dart';
import 'widgets/popular_grid_section.dart';
import 'widgets/recommend_feed_section.dart';
import 'widgets/shutter_brand_banner.dart';
import 'widgets/waterfall_template_card.dart';

/// 首页：完全对标韩系 SHUTTER 视觉语言的主页面
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  Future<void> _handleRefresh() async {
    ref.invalidate(templatesListProvider);
    ref.invalidate(categoriesProvider);
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(templatesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: AppColors.brandDark,
          backgroundColor: Colors.white,
          onRefresh: _handleRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              // 1. 顶部 Header：左侧 SHUTTER 品牌，右侧搜索、菜单、收藏图标
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 左侧品牌名称 (SHUTTER / 셔터)
                      const Row(
                        children: [
                          Text(
                            'SHUTTER',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.6,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '셔터',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),

                      // 右侧功能图标三联：搜索、分类抽屉、灵感袋
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.search_rounded, size: 23),
                            color: AppColors.textPrimary,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => context.push('/template-search'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.notes_rounded, size: 23),
                            color: AppColors.textPrimary,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => context.go('/discover'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.bookmark_border_rounded, size: 23),
                            color: AppColors.textPrimary,
                            visualDensity: VisualDensity.compact,
                            onPressed: () => context.go('/favorites'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 2. 标志性主视觉 Banner（ABOUT SHUTTER + 彩色贴纸徽章）
              SliverToBoxAdapter(
                child: ShutterBrandBanner(
                  onTap: () => context.push('/ai-assistant'),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // 3. 近期热门灵感板块（요즘 인기있는 - 3x2 六宫格与筛选胶囊）
              templatesAsync.when(
                data: (list) => SliverToBoxAdapter(
                  child: PopularGridSection(
                    templates: list,
                    onTemplateTap: (t) => context.push('/template/${t.id}'),
                    onViewMore: () => context.go('/discover'),
                  ),
                ),
                loading: () => const SliverToBoxAdapter(
                  child: SizedBox(height: 240),
                ),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // 4. 精选推荐板块（추천 - 横向卡片流与右侧圆形加号）
              templatesAsync.when(
                data: (list) {
                  final recommendList = list.reversed.toList();
                  return SliverToBoxAdapter(
                    child: RecommendFeedSection(
                      templates: recommendList,
                      onTemplateTap: (t) => context.push('/template/${t.id}'),
                      onAddTap: () => context.push('/camera'),
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 28)),

              // 5. 更多灵感双列瀑布流
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(
                    '全部灵感',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ),

              templatesAsync.when(
                data: (list) {
                  if (list.isEmpty) {
                    return SliverToBoxAdapter(
                      child: EmptyPlaceholder(
                        title: '暂无灵感模板',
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
                        childAspectRatio: 0.65,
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
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(color: AppColors.brandDark),
                    ),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Center(child: Text('加载错误: $e')),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 36)),
            ],
          ),
        ),
      ),
    );
  }
}
