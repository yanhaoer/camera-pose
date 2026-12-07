import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/network_image_with_fallback.dart';
import '../../../../shared/models/photo_template.dart';

/// 芝士相机风格：近期热门灵感板块（真实标签筛选 + 3x2 经典六宫格 + 动作口诀角标）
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

  final List<Map<String, String>> _tags = [
    {'label': '#全部热门', 'keyword': ''},
    {'label': '#松弛感', 'keyword': '松弛感'},
    {'label': '#不露脸', 'keyword': '不露脸'},
    {'label': '#咖啡馆', 'keyword': '咖啡馆'},
    {'label': '#显瘦全身', 'keyword': '显瘦全身'},
    {'label': '#对镜自拍', 'keyword': '对镜自拍'},
    {'label': '#复古胶片', 'keyword': '复古胶片'},
  ];

  // 六宫格对应的场景/难度角标
  List<PhotoTemplate> _getFilteredTemplates() {
    final kw = _tags[_selectedTagIndex]['keyword']!;
    if (kw.isEmpty) return widget.templates.take(6).toList();
    final matched = widget.templates.where((t) {
      return t.tags.any((tag) => tag.contains(kw)) ||
          t.title.contains(kw) ||
          t.description.contains(kw);
    }).toList();
    return (matched.isNotEmpty ? matched : widget.templates).take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayTemplates = _getFilteredTemplates();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 章节标题
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '近期热门姿势',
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
                      _tags[index]['label']!,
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
              final badge = template.tags.isNotEmpty ? template.tags.first : template.scene;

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
                      // 左下角标签/场景角标
                      Positioned(
                        left: 8,
                        bottom: 6,
                        right: 4,
                        child: Text(
                          badge,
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

        // 底部居中胶囊按钮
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
                    '${_tags[_selectedTagIndex]['label']} 马上跟拍',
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
