import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

/// SHUTTER 标志性主视觉 Banner（包含 ABOUT SHUTTER 与灵动马卡龙贴纸徽章）
class ShutterBrandBanner extends StatelessWidget {
  final VoidCallback onTap;

  const ShutterBrandBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
        decoration: BoxDecoration(
          color: AppColors.bannerBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // 左侧排版信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'ABOUT',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Text(
                        'SHUTTER',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '✦',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'VIEW MORE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 右侧俏皮马卡龙贴纸徽章簇群 (Pastel Stickers)
            SizedBox(
              width: 130,
              height: 80,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. 薄荷绿圆贴纸 (引号)
                  Positioned(
                    top: 10,
                    right: 48,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.stickerMint,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '❝',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            height: 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. 浅紫/闪电贴纸
                  Positioned(
                    top: 4,
                    right: 76,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: AppColors.stickerPurple,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.flash_on_rounded,
                          size: 12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),

                  // 3. 冰蓝闪电贴纸
                  Positioned(
                    bottom: 12,
                    right: 64,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.stickerBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.flash_on_rounded,
                          size: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),

                  // 4. 粉红爱心贴纸
                  Positioned(
                    top: 22,
                    right: 8,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: AppColors.stickerPink,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.favorite_border_rounded,
                          size: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),

                  // 5. 简约笑脸贴纸 (Smiley)
                  Positioned(
                    bottom: 4,
                    right: 28,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.textPrimary,
                          width: 1.4,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.sentiment_satisfied_alt_rounded,
                          size: 18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

