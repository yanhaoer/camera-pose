import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../shared/providers/app_providers.dart';
import '../../home/presentation/widgets/waterfall_template_card.dart';

/// 发现页：多品类拍照灵感瀑布流
class DiscoverPage extends ConsumerStatefulWidget {
  const DiscoverPage({super.key});

  @override
  ConsumerState<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends ConsumerState<DiscoverPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, String>> _tabs = [
    {'id': 'all', 'name': '全部'},
    {'id': 'solo', 'name': '一人拍'},
    {'id': 'besties', 'name': '姐妹合照'},
    {'id': 'cafe', 'name': '咖啡馆'},
    {'id': 'street', 'name': '街拍'},
    {'id': 'travel', 'name': '旅行'},
    {'id': 'mirror', 'name': '镜子自拍'},
    {'id': 'ootd', 'name': '穿搭'},
    {'id': 'atmosphere', 'name': '氛围感'},
    {'id': 'night', 'name': '夜景'},
    {'id': 'couple', 'name': '情侣'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final catId = _tabs[_tabController.index]['id']!;
        ref.read(selectedCategoryProvider.notifier).state = catId;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(templatesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('拍照灵感库'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/template-search'),
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => context.push('/ai-assistant'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            alignment: Alignment.centerLeft,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: AppColors.brandPink,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.label,
              labelColor: AppColors.textPrimary,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
              tabs: _tabs.map((tab) => Tab(text: tab['name'])).toList(),
            ),
          ),
        ),
      ),
      body: templatesAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return EmptyPlaceholder(
              title: '暂无当前分类灵感',
              subtitle: '试试切换其他分类或搜索关键词',
              buttonText: '查看全部',
              onButtonPressed: () {
                _tabController.animateTo(0);
                ref.read(selectedCategoryProvider.notifier).state = 'all';
              },
            );
          }

          return RefreshIndicator(
            color: AppColors.brandPink,
            onRefresh: () async {
              ref.invalidate(templatesListProvider);
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: list.length,
              itemBuilder: (context, index) {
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
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandPink),
        ),
        error: (e, _) => Center(
          child: Text('加载失败: $e'),
        ),
      ),
    );
  }
}

