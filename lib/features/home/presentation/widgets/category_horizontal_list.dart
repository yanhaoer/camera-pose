import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../shared/models/photo_category.dart';

/// 首页横向滑动分类胶囊列表
class CategoryHorizontalList extends StatelessWidget {
  final List<PhotoCategory> categories;
  final String selectedCategoryId;
  final Function(String) onSelectCategory;

  const CategoryHorizontalList({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedCategoryId == 'all';
            return _buildChip(
              isSelected: isSelected,
              label: '全部推荐',
              onTap: () => onSelectCategory('all'),
            );
          }

          final cat = categories[index - 1];
          final isSelected = selectedCategoryId == cat.id;
          return _buildChip(
            isSelected: isSelected,
            label: cat.name,
            onTap: () => onSelectCategory(cat.id),
          );
        },
      ),
    );
  }

  Widget _buildChip({
    required bool isSelected,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandPink : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: AppColors.divider, width: 1),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.brandPink.withOpacity(0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

