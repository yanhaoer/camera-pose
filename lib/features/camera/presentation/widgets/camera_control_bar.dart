import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/utils/color_matrix_filters.dart';
import '../../../../core/widgets/network_image_with_fallback.dart';

/// 相机右侧竖向功能工具栏（帮拍 / 辅助 / 构图 / 调模板 / 滤镜 / 美颜 / 更多）
class CameraRightSidebar extends StatelessWidget {
  final int timerSeconds;
  final bool showAids;
  final bool showGrid;
  final bool showTemplateAdjust;
  final bool showFilterStrip;
  final bool beautyOn;
  final String flashMode;
  final VoidCallback onTapHelpShoot;
  final VoidCallback onTapAids;
  final VoidCallback onTapComposition;
  final VoidCallback onTapAdjustTemplate;
  final VoidCallback onTapFilter;
  final VoidCallback onTapBeauty;
  final VoidCallback onTapMore;

  const CameraRightSidebar({
    super.key,
    required this.timerSeconds,
    required this.showAids,
    required this.showGrid,
    required this.showTemplateAdjust,
    required this.showFilterStrip,
    required this.beautyOn,
    required this.flashMode,
    required this.onTapHelpShoot,
    required this.onTapAids,
    required this.onTapComposition,
    required this.onTapAdjustTemplate,
    required this.onTapFilter,
    required this.onTapBeauty,
    required this.onTapMore,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.32),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSideItem(
            icon: Icons.link_rounded,
            label: timerSeconds > 0 ? '${timerSeconds}s' : '帮拍',
            isActive: timerSeconds > 0,
            onTap: onTapHelpShoot,
          ),
          _buildSideItem(
            icon: Icons.tune_rounded,
            label: '辅助',
            isActive: showAids,
            onTap: onTapAids,
          ),
          _buildSideItem(
            icon: Icons.crop_free_rounded,
            label: '构图',
            isActive: showGrid,
            onTap: onTapComposition,
          ),
          _buildSideItem(
            icon: Icons.open_with_rounded,
            label: '调模板',
            isActive: showTemplateAdjust,
            onTap: onTapAdjustTemplate,
          ),
          _buildSideItem(
            icon: Icons.filter_tilt_shift_rounded,
            label: '滤镜',
            isActive: showFilterStrip,
            onTap: onTapFilter,
          ),
          _buildSideItem(
            icon: Icons.auto_fix_high_rounded,
            label: '美颜',
            isActive: beautyOn,
            onTap: onTapBeauty,
          ),
          _buildSideItem(
            icon: Icons.keyboard_arrow_down_rounded,
            label: flashMode == 'off' ? '更多' : '闪光开',
            isActive: flashMode != 'off',
            onTap: onTapMore,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSideItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
    bool isLast = false,
  }) {
    final color = isActive ? const Color(0xFFE8C96B) : Colors.white;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 2 : 12),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 42,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 左上角参考图画中画浮窗 (PiP)
class ReferencePipCard extends StatelessWidget {
  final String? imageUrl;
  final VoidCallback onTap;

  const ReferencePipCard({
    super.key,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null) return const SizedBox.shrink();

    final isLocal = !imageUrl!.startsWith('http://') && !imageUrl!.startsWith('https://');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 74,
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            isLocal
                ? Image.file(File(imageUrl!), fit: BoxFit.cover)
                : NetworkImageWithFallback(imageUrl: imageUrl!, fit: BoxFit.cover),
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.open_in_full_rounded,
                  size: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 相机底部控制区：变焦倍率、快门行（姿势库 / 快门 / 姿势推荐）、模式切换行（相册 / 轮廓|人像 / 翻转）
class CameraBottomControls extends StatelessWidget {
  final double selectedZoom;
  final ValueChanged<double> onZoomChanged;
  final VoidCallback onShutter;
  final VoidCallback onOpenPoseLibrary;
  final VoidCallback onOpenPoseRecommend;
  final VoidCallback onFlipCamera;
  final VoidCallback onOpenGallery;
  final bool isContourMode;
  final ValueChanged<bool> onModeChanged;
  final bool isTakingPhoto;

  // 弹出面板控制
  final bool showTemplateAdjust;
  final bool isGuideVisible;
  final bool isMirrored;
  final double guideOpacity;
  final VoidCallback onToggleGuideVisibility;
  final VoidCallback onToggleMirror;
  final ValueChanged<double> onOpacityChanged;
  final VoidCallback onResetGuide;

  final bool showFilterStrip;
  final String selectedFilter;
  final ValueChanged<String> onFilterSelected;
  final String? thumbnailUrl;

  const CameraBottomControls({
    super.key,
    required this.selectedZoom,
    required this.onZoomChanged,
    required this.onShutter,
    required this.onOpenPoseLibrary,
    required this.onOpenPoseRecommend,
    required this.onFlipCamera,
    required this.onOpenGallery,
    required this.isContourMode,
    required this.onModeChanged,
    this.isTakingPhoto = false,
    this.showTemplateAdjust = false,
    required this.isGuideVisible,
    this.isMirrored = false,
    required this.guideOpacity,
    required this.onToggleGuideVisibility,
    required this.onToggleMirror,
    required this.onOpacityChanged,
    required this.onResetGuide,
    this.showFilterStrip = false,
    required this.selectedFilter,
    required this.onFilterSelected,
    this.thumbnailUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.55),
            Colors.black.withOpacity(0.88),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. 调模板浮层（透明度滑块 + 显隐 + 复位）
          if (showTemplateAdjust) _buildAdjustBar(context),

          // 2. 滤镜选择浮层
          if (showFilterStrip) _buildFilterStrip(),

          // 3. 焦段倍率选择器 (.5 | 1× | 2× | 3)
          _buildZoomSelector(),
          const SizedBox(height: 16),

          // 4. 主快门控制行：姿势库 + 白色大快门 + 姿势推荐
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionTool(
                icon: Icons.photo_library_outlined,
                label: '姿势库',
                onTap: onOpenPoseLibrary,
              ),

              // 居中大快门
              GestureDetector(
                onTap: isTakingPhoto ? null : onShutter,
                child: Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isTakingPhoto ? Colors.white54 : Colors.white,
                    ),
                    child: isTakingPhoto
                        ? const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.black87,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),

              _buildActionTool(
                icon: Icons.portrait_outlined,
                label: '姿势推荐',
                onTap: onOpenPoseRecommend,
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 5. 最底行：相册缩略图 + [ 轮廓 | 人像 ] 切换胶囊 + 翻转相机
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 左下角相册缩略图
              GestureDetector(
                onTap: onOpenGallery,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
                    color: Colors.white12,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: thumbnailUrl != null
                      ? NetworkImageWithFallback(imageUrl: thumbnailUrl!, fit: BoxFit.cover)
                      : const Icon(Icons.photo_outlined, color: Colors.white, size: 18),
                ),
              ),

              // 居中模式切换胶囊：[ 轮廓 | 人像 ]
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeTab(
                      label: '轮廓',
                      isActive: isContourMode,
                      onTap: () => onModeChanged(true),
                    ),
                    _buildModeTab(
                      label: '人像',
                      isActive: !isContourMode,
                      onTap: () => onModeChanged(false),
                    ),
                  ],
                ),
              ),

              // 右下角前后摄像头翻转
              GestureDetector(
                onTap: onFlipCamera,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.sync_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onToggleGuideVisibility,
            child: Icon(
              isGuideVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
              size: 18,
              color: isGuideVisible ? const Color(0xFFE8C96B) : Colors.white54,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${(guideOpacity * 100).toInt()}%',
            style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFFE8C96B),
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
                trackHeight: 2.5,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: guideOpacity,
                min: 0.1,
                max: 1.0,
                onChanged: onOpacityChanged,
              ),
            ),
          ),
          GestureDetector(
            onTap: onToggleMirror,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isMirrored ? const Color(0xFFE8C96B).withOpacity(0.25) : Colors.white12,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.flip_rounded,
                    size: 14,
                    color: isMirrored ? const Color(0xFFE8C96B) : Colors.white70,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '镜像',
                    style: TextStyle(
                      fontSize: 11,
                      color: isMirrored ? const Color(0xFFE8C96B) : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onResetGuide,
            child: const Text(
              '复位',
              style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterStrip() {
    return Container(
      height: 36,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ColorMatrixFilters.presetNames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = ColorMatrixFilters.presetNames[index];
          final active = name == selectedFilter;
          return GestureDetector(
            onTap: () => onFilterSelected(name),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: active ? const Color(0xFFE8C96B) : Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                    color: active ? Colors.black : Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildZoomSelector() {
    final levels = [
      {'val': 0.5, 'label': '.5'},
      {'val': 1.0, 'label': '1×'},
      {'val': 2.0, 'label': '2×'},
      {'val': 3.0, 'label': '3'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: levels.map((item) {
          final val = item['val'] as double;
          final label = item['label'] as String;
          final isSelected = (selectedZoom - val).abs() < 0.05;
          return GestureDetector(
            onTap: () => onZoomChanged(val),
            child: Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.22) : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFFE8C96B) : Colors.white,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionTool({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.45),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.25) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            color: isActive ? const Color(0xFFE8C96B) : Colors.white70,
          ),
        ),
      ),
    );
  }
}
