import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

/// 系统设置页面
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _saveOriginalPhoto = true;
  bool _hapticFeedback = true;
  bool _highQualityPreview = true;

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('清理图片缓存', style: AppTextStyles.title),
        content: const Text('确定清理已下载的拍照参考图离线缓存吗？（约 42.6 MB）', style: AppTextStyles.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('已清除离线图片缓存 🧹'),
                  duration: Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('确定清理', style: TextStyle(color: AppColors.brandPink, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.brandPink,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt, color: AppColors.textPrimary, size: 16),
            ),
            const SizedBox(width: 8),
            const Text('关于「拍得好看」', style: AppTextStyles.title),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('版本号：v1.0.0 (Release)'),
            SizedBox(height: 8),
            Text(
              '「拍得好看」是一款专为年轻女性打造的灵感跟拍相机 APP。'
              '通过实时半透明叠图技术与机位指引，让不擅长摆姿势的女生也能轻松拍出高质感生活大片。',
              style: AppTextStyles.bodySecondary,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('知道啦', style: TextStyle(color: AppColors.brandPink, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 拍摄与保存设置
          _buildSectionHeader('拍摄与保存设置'),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: AppColors.brandPink,
                  title: const Text('保存原画质照片', style: AppTextStyles.body),
                  subtitle: const Text('拍摄后保留无损清晰度', style: AppTextStyles.caption),
                  value: _saveOriginalPhoto,
                  onChanged: (val) => setState(() => _saveOriginalPhoto = val),
                ),
                const Divider(color: AppColors.divider, indent: 16),
                SwitchListTile(
                  activeColor: AppColors.brandPink,
                  title: const Text('快门触觉振动反馈', style: AppTextStyles.body),
                  subtitle: const Text('轻触快门时提供细腻振动提示', style: AppTextStyles.caption),
                  value: _hapticFeedback,
                  onChanged: (val) => setState(() => _hapticFeedback = val),
                ),
                const Divider(color: AppColors.divider, indent: 16),
                SwitchListTile(
                  activeColor: AppColors.brandPink,
                  title: const Text('参考图高清平滑渲染', style: AppTextStyles.body),
                  subtitle: const Text('在叠图时保持最高精细度', style: AppTextStyles.caption),
                  value: _highQualityPreview,
                  onChanged: (val) => setState(() => _highQualityPreview = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 存储与系统权限
          _buildSectionHeader('存储与权限'),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  title: const Text('相机与相册权限说明', style: AppTextStyles.body),
                  subtitle: const Text('用于调用后置/前置摄像头及保存成片', style: AppTextStyles.caption),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('已配置系统 Camera & Storage 权限'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
                const Divider(color: AppColors.divider, indent: 16),
                ListTile(
                  title: const Text('清除图片缓存', style: AppTextStyles.body),
                  subtitle: const Text('42.6 MB', style: AppTextStyles.caption),
                  trailing: const Icon(Icons.delete_sweep_outlined, color: AppColors.textSecondary),
                  onTap: _clearCache,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 关于与协议
          _buildSectionHeader('关于软件'),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                ListTile(
                  title: const Text('用户隐私协议', style: AppTextStyles.body),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                  onTap: () {},
                ),
                const Divider(color: AppColors.divider, indent: 16),
                ListTile(
                  title: const Text('关于「拍得好看」', style: AppTextStyles.body),
                  subtitle: const Text('v1.0.0 (Build 1001)', style: AppTextStyles.caption),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                  onTap: _showAboutDialog,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

