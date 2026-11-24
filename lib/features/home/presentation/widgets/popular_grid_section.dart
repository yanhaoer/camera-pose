import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/network_image_with_fallback.dart';
import '../../../../shared/models/photo_template.dart';

/// 近期热门灵感板块（对应参考图中「요즘 인기있는」3x2 经典六宫格与标签筛选）
class PopularGridSection extends StatefulWidget {
  final List<PhotoTemplate> templates;
  final Function(PhotoTemplate) onTemplateTap;
  final VoidCallback onViewMore;

  const PopularGridSection({
    super.key,
    required this.templates,
    required this.onTemplateTap,
    required this.onViewMore,
  });

  @override
  State<PopularGridSection> createState() => _PopularGridSectionState();
}

class _PopularGridSectionState extends State<PopularGridSection> {
  int _selectedTagIndex = 0;

  final List<String> _tags = [
    '#日常妆造',
    '#咖啡打卡',
    '#窗边光影',
    '#复古胶片',
    '#一人旅行',
    '#街头穿搭',
  ];

  // 六宫格对应的作者昵称角标
  final List<String> _authorBadges = [
    'hasoyoung',
    'chloe_z',
    '小林同学',
    '夏目日常',
    'wukang_walk',
    'ne_rimu',
  ];

  @override
  Widget build(BuildContext context) {
    final displayTemplates = widget.templates.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 章节标题：요즘 인기있는 / 近期热门
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '近期热门',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 胶囊标签横向滚动筛选栏
        SizedBox(
          height: 36,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: _tags.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isSelected = _selectedTagIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedTagIndex = index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.brandDark : AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(18),
                    border: isSelected
                        ? null
                        : Border.all(color: AppColors.borderLight, width: 1.0),
                  ),
                  child: Center(
                    child: Text(
                      _tags[index],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // 3列 x 2行经典照片网格 (3x2 Grid)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.82,
            ),
            itemCount: displayTemplates.length,
            itemBuilder: (context, index) {
              final template = displayTemplates[index];
              final author = index < _authorBadges.length ? _authorBadges[index] : 'creator';

              return GestureDetector(
                onTap: () => widget.onTemplateTap(template),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NetworkImageWithFallback(
                        imageUrl: template.coverUrl,
                        fit: BoxFit.cover,
                      ),
                      // 底部微渐变阴影保证文字可读性
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 36,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.55),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // 左下角作者半透明纯白小字标签
                      Positioned(
                        left: 8,
                        bottom: 6,
                        right: 4,
                        child: Text(
                          author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.photoAuthorBadge,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 18),

        // 底部居中胶囊按钮：#日常妆造 查看更多 >
        Center(
          child: GestureDetector(
            onTap: widget.onViewMore,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderLight, width: 1.0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_tags[_selectedTagIndex]} 查看更多',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

