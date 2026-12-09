import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/color_matrix_filters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../shared/models/photo_record.dart';
import '../../../shared/providers/app_providers.dart';

/// 照片拍摄结果预览页：真实色彩矩阵滤镜、保存到日记、系统分享、重拍
class ResultPage extends ConsumerStatefulWidget {
  final String photoPath;
  final String templateTitle;
  final String? templateId;

  const ResultPage({
    super.key,
    required this.photoPath,
    required this.templateTitle,
    this.templateId,
  });

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  String _selectedFilter = '自然原图';
  bool _isSaved = false;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  /// 保存照片到本地照片日记
  Future<void> _handleSave() async {
    if (_isSaved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('照片已保存在日记中，无需重复保存 ✨'),
          duration: Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final newRecord = PhotoRecord(
      id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      templateId: widget.templateId,
      templateTitle: widget.templateTitle,
      photoPath: widget.photoPath,
      createdAt: DateTime.now(),
      filterType: _selectedFilter,
      note: _noteController.text.trim().isNotEmpty
          ? _noteController.text.trim()
          : '使用「${widget.templateTitle}」跟拍定格',
    );

    await ref.read(albumProvider.notifier).addRecord(newRecord);

    setState(() {
      _isSaved = true;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.brandPink, size: 20),
              SizedBox(width: 8),
              Text('已成功保存到「照片日记」和相册 ❤️'),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: '去查看',
            textColor: AppColors.brandPink,
            onPressed: () => context.push('/album'),
          ),
        ),
      );
    }
  }

  bool _isLocalDiskFile(String path) {
    if (kIsWeb) return false;
    if (path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:') ||
        path.startsWith('data:')) {
      return false;
    }
    return File(path).existsSync();
  }

  /// 调用系统分享
  Future<void> _handleShare() async {
    try {
      final isLocal = _isLocalDiskFile(widget.photoPath);
      if (isLocal) {
        await Share.shareXFiles(
          [XFile(widget.photoPath)],
          text: '用「拍得好看」APP 跟拍记录的照片，使用的灵感模板是《${widget.templateTitle}》✨',
        );
      } else {
        await Share.share(
          '用「拍得好看」APP 跟拍记录的照片，使用的灵感模板是《${widget.templateTitle}》✨',
        );
      }
    } catch (e) {
      debugPrint('分享失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLocalFile = _isLocalDiskFile(widget.photoPath);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('拍摄成片'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _handleShare,
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 大尺寸成片预览 + 实时色彩矩阵滤镜效果
            Center(
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.52,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: ColorFiltered(
                  colorFilter: ColorMatrixFilters.getColorFilter(_selectedFilter),
                  child: isLocalFile
                      ? Image.file(
                          File(widget.photoPath),
                          fit: BoxFit.contain,
                        )
                      : Image.network(
                          widget.photoPath,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Container(
                            height: 320,
                            color: AppColors.cardBackground,
                            child: const Center(
                              child: Text('照片预览加载中...'),
                            ),
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 当前使用的模板信息
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.brandPink),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '参考灵感：${widget.templateTitle}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (widget.templateId != null)
                    GestureDetector(
                      onTap: () {
                        ref.read(favoritesProvider.notifier).toggleFavorite(widget.templateId!);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('已收藏此灵感模板 ❤️'),
                            duration: Duration(seconds: 1),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      child: const Row(
                        children: [
                          Icon(Icons.favorite_border_rounded, size: 14, color: AppColors.brandPink),
                          SizedBox(width: 2),
                          Text(
                            '收藏模板',
                            style: TextStyle(fontSize: 11, color: AppColors.brandPink),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 滤镜预设横向选择器
            const Text(
              '氛围滤镜',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ColorMatrixFilters.presetNames.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final filterName = ColorMatrixFilters.presetNames[index];
                  final isSelected = _selectedFilter == filterName;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedFilter = filterName;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.brandPink : AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected ? null : Border.all(color: AppColors.divider),
                      ),
                      child: Center(
                        child: Text(
                          filterName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // 心情日记小字备注输入
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: TextField(
                controller: _noteController,
                style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: '记录此刻的心情或拍照地点（如：武康路手冲咖啡馆）...',
                  hintStyle: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  border: InputBorder.none,
                ),
              ),
            ),

            const SizedBox(height: 28),

            // 底部操作按钮行：返回重拍 + 保存照片
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: AppButton(
                    text: '返回重拍',
                    isPrimary: false,
                    icon: Icons.replay_rounded,
                    onPressed: () => context.pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: AppButton(
                    text: _isSaved ? '已保存至日记' : '保存成片',
                    icon: _isSaved ? Icons.check_circle_outline : Icons.save_alt_rounded,
                    onPressed: _handleSave,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

