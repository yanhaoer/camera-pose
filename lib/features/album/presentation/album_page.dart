import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/color_matrix_filters.dart';
import '../../../core/widgets/empty_placeholder.dart';
import '../../../shared/models/photo_record.dart';
import '../../../shared/providers/app_providers.dart';

/// 照片日记 AlbumPage：按时间线展示用户保存的跟拍照片
class AlbumPage extends ConsumerWidget {
  const AlbumPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albumAsync = ref.watch(albumProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('照片日记'),
      ),
      body: albumAsync.when(
        data: (records) {
          if (records.isEmpty) {
            return EmptyPlaceholder(
              icon: Icons.photo_library_outlined,
              title: '还没有拍摄记录',
              subtitle: '进入跟拍相机，用灵感姿势拍下属于你的第一张氛围大片吧',
              buttonText: '去拍照',
              onButtonPressed: () => context.push('/camera'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return _buildAlbumItem(context, ref, record);
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.brandPink),
        ),
        error: (e, _) => Center(child: Text('加载日记失败: $e')),
      ),
    );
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

  Widget _buildAlbumItem(BuildContext context, WidgetRef ref, PhotoRecord record) {
    final dateStr = DateFormat('yyyy年MM月dd日 HH:mm').format(record.createdAt);
    final isLocal = _isLocalDiskFile(record.photoPath);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 照片大图展示
          GestureDetector(
            onTap: () => _showPhotoPreviewDialog(context, record),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: ColorFiltered(
                colorFilter: ColorMatrixFilters.getColorFilter(record.filterType),
                child: isLocal
                    ? Image.file(File(record.photoPath), fit: BoxFit.cover)
                    : Image.network(
                        record.photoPath,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.tagBg,
                          child: const Icon(Icons.photo_outlined, size: 36),
                        ),
                      ),
              ),
            ),
          ),

          // 记录描述与操作栏
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      record.templateTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.lightPink,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        record.filterType,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                if (record.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    record.note,
                    style: AppTextStyles.bodySecondary,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      dateStr,
                      style: AppTextStyles.caption,
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.share_outlined, size: 18),
                          color: AppColors.textSecondary,
                          onPressed: () {
                            if (isLocal) {
                              Share.shareXFiles([XFile(record.photoPath)], text: record.note);
                            } else {
                              Share.share(record.note);
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, size: 18),
                          color: AppColors.error,
                          onPressed: () => _confirmDelete(context, ref, record.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPhotoPreviewDialog(BuildContext context, PhotoRecord record) {
    final isLocal = _isLocalDiskFile(record.photoPath);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ColorFiltered(
                colorFilter: ColorMatrixFilters.getColorFilter(record.filterType),
                child: isLocal
                    ? Image.file(File(record.photoPath))
                    : Image.network(record.photoPath),
              ),
            ),
            const SizedBox(height: 12),
            CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                icon: const Icon(Icons.close, color: AppColors.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String recordId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('删除照片记录', style: AppTextStyles.title),
        content: const Text('确定要删除这张跟拍日记照片吗？此操作无法撤销。', style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              ref.read(albumProvider.notifier).deleteRecord(recordId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('已删除该日记记录'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('确认删除', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

