import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../shared/providers/app_providers.dart';
import '../../home/presentation/widgets/waterfall_template_card.dart';

/// 收藏页面：展示用户收藏的拍照模板
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('我的收藏'),
      ),
      body: favoritesAsync.when(
        data: (favorites) {
          if (favorites.isEmpty) {
            return EmptyPlaceholder(
              icon: Icons.favorite_border_rounded,
              title: '还没有收藏的灵感模板',
              subtitle: '在首页或发现页看到心动的拍照姿势，点击心形图标即可收藏在此',
              buttonText: '去发现灵感',
              onButtonPressed: () => context.go('/discover'),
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
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final item = favorites[index];
              return WaterfallTemplateCard(
                template: item,
                onTap: () => context.push('/template/${item.id}'),
                onFavoriteTap: () async {
                  await ref.read(favoritesProvider.notifier).toggleFavorite(item.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('已从收藏夹移除'),
                        duration: const Duration(seconds: 2),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.textPrimary,
                        action: SnackBarAction(
                          label: '撤销',
                          textColor: AppColors.brandPink,
                          onPressed: () {
                            ref.read(favoritesProvider.notifier).toggleFavorite(item.id);
                          },
                        ),
                      ),
                    );
                  }
                },
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandPink),
        ),
        error: (e, _) => Center(
          child: Text('加载收藏失败: $e'),
        ),
      ),
    );
  }
}

