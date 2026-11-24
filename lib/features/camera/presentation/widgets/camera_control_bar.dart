import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// 相机顶部与底部控制栏
class CameraTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onToggleFlash;
  final String flashMode; // 'off', 'auto', 'always'
  final VoidCallback onToggleTimer;
  final int timerSeconds; // 0, 3, 5
  final VoidCallback onToggleGrid;
  final bool isGridOn;
  final VoidCallback onPickCustomImage;

  const CameraTopBar({
    super.key,
    required this.onBack,
    required this.onToggleFlash,
    required this.flashMode,
    required this.onToggleTimer,
    required this.timerSeconds,
    required this.onToggleGrid,
    required this.isGridOn,
    required this.onPickCustomImage,
  });

  @override
  Widget build(BuildContext context) {
    IconData flashIcon;
    switch (flashMode) {
      case 'always':
        flashIcon = Icons.flash_on_rounded;
        break;
      case 'auto':
        flashIcon = Icons.flash_auto_rounded;
        break;
      default:
        flashIcon = Icons.flash_off_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 返回
          _buildCircleButton(
            icon: Icons.close_rounded,
            onTap: onBack,
          ),

          Row(
            children: [
              // 闪光灯
              _buildCircleButton(
                icon: flashIcon,
                isActive: flashMode != 'off',
                onTap: onToggleFlash,
              ),
              const SizedBox(width: 8),

              // 倒计时 (0s / 3s / 5s)
              _buildCircleButton(
                icon: Icons.timer_outlined,
                badgeText: timerSeconds > 0 ? '${timerSeconds}s' : null,
                isActive: timerSeconds > 0,
                onTap: onToggleTimer,
              ),
              const SizedBox(width: 8),

              // 构图辅助网格
              _buildCircleButton(
                icon: Icons.grid_on_rounded,
                isActive: isGridOn,
                onTap: onToggleGrid,
              ),
              const SizedBox(width: 8),

              // 导入自定义相册参考图
              _buildCircleButton(
                icon: Icons.add_photo_alternate_outlined,
                onTap: onPickCustomImage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
    String? badgeText,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.brandPink.withOpacity(0.85)
              : Colors.black.withOpacity(0.4),
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? AppColors.textPrimary : Colors.white,
            ),
            if (badgeText != null)
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badgeText,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 相机底部快门控制区（包含快门按钮、前后切换、透明度滑杆快捷栏、重置按钮）
class CameraBottomControls extends StatelessWidget {
  final VoidCallback onShutter;
  final VoidCallback onFlipCamera;
  final VoidCallback onResetGuide;
  final VoidCallback onToggleGuideVisibility;
  final bool isGuideVisible;
  final double guideOpacity;
  final ValueChanged<double> onOpacityChanged;
  final bool isTakingPhoto;

  const CameraBottomControls({
    super.key,
    required this.onShutter,
    required this.onFlipCamera,
    required this.onResetGuide,
    required this.onToggleGuideVisibility,
    required this.isGuideVisible,
    required this.guideOpacity,
    required this.onOpacityChanged,
    this.isTakingPhoto = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.85),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 透明度快捷调节滑块行
          Row(
            children: [
              // 显隐按钮
              GestureDetector(
                onTap: onToggleGuideVisibility,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isGuideVisible ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                    size: 16,
                    color: isGuideVisible ? AppColors.brandPink : Colors.white60,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // 透明度图标
              const Icon(Icons.opacity_rounded, size: 16, color: Colors.white70),
              const SizedBox(width: 4),
              Text(
                '${(guideOpacity * 100).toInt()}%',
                style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600),
              ),

              // 滑杆
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.brandPink,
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

              // 复位按钮
              GestureDetector(
                onTap: onResetGuide,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.refresh_rounded, size: 12, color: Colors.white),
                      SizedBox(width: 2),
                      Text('复位', style: TextStyle(fontSize: 11, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 核心快门与翻转相机
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 占位平衡
              const SizedBox(width: 48),

              // 大快门按钮
              GestureDetector(
                onTap: isTakingPhoto ? null : onShutter,
                child: Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3.5),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isTakingPhoto ? AppColors.brandPink.withOpacity(0.5) : AppColors.brandPink,
                    ),
                    child: Center(
                      child: isTakingPhoto
                          ? const SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.textPrimary,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt_rounded,
                              size: 32,
                              color: AppColors.textPrimary,
                            ),
                    ),
                  ),
                ),
              ),

              // 前后摄像头切换按钮
              GestureDetector(
                onTap: onFlipCamera,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.flip_camera_ios_rounded,
                      color: Colors.white,
                      size: 24,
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
}

