import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../shared/providers/app_providers.dart';
import '../../home/presentation/widgets/waterfall_template_card.dart';

/// 模板搜索页面
class TemplateSearchPage extends ConsumerStatefulWidget {
  const TemplateSearchPage({super.key});

  @override
  ConsumerState<TemplateSearchPage> createState() => _TemplateSearchPageState();
}

class _TemplateSearchPageState extends ConsumerState<TemplateSearchPage> {
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _hotKeywords = [
    '咖啡馆',
    '武康路',
    '一个人拍',
    '镜子自拍',
    '闺蜜',
    '复古胶片',
    '西湖',
    '初秋穿搭',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch(String val) {
    ref.read(searchQueryProvider.notifier).state = val;
  }

  @override
  Widget build(BuildContext context) {
    final searchResultsAsync = ref.watch(templatesListProvider);
    final currentQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.divider),
          ),
          child: TextField(
            controller: _searchCtrl,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onSearch,
            onSubmitted: _onSearch,
            decoration: InputDecoration(
              hintText: '搜索拍照姿势、场景、城市...',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
              suffixIcon: currentQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18, color: AppColors.textSecondary),
                      onPressed: () {
                        _searchCtrl.clear();
                        _onSearch('');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 热门搜索词
          if (currentQuery.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '热门搜索',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _hotKeywords.map((kw) {
                      return GestureDetector(
                        onTap: () {
                          _searchCtrl.text = kw;
                          _onSearch(kw);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Text(
                            kw,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // 搜索结果
          Expanded(
            child: searchResultsAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return const EmptyPlaceholder(
                    icon: Icons.search_off_rounded,
                    title: '未找到相关拍照灵感',
                    subtitle: '试试搜索其他场景或姿势词汇吧',
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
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
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.brandPink),
              ),
              error: (e, _) => Center(child: Text('搜索错误: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

