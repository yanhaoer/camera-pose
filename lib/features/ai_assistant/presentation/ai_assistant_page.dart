import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';

/// AI 拍照灵感助手（第一阶段精致 Mock 与姿势推荐）
class AiAssistantPage extends StatefulWidget {
  const AiAssistantPage({super.key});

  @override
  State<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends State<AiAssistantPage> {
  int _selectedSceneIndex = 0;

  final List<Map<String, dynamic>> _scenes = [
    {
      'name': '咖啡馆打卡',
      'icon': Icons.local_cafe_outlined,
      'lighting': '窗边柔和侧逆光 (45°)',
      'composition': '三分法 + 眼睛位于上三分线',
      'focal': '50mm 标准人像',
      'recommendations': [
        '身体微侧靠窗，留出下颌线条与侧逆光轮廓。',
        '双手捧咖啡杯置于胸前，肩膀下沉放松。',
        '眼神假装看窗外街景，嘴角自然带微笑。',
        '利用桌上的拉花杯与绿植作为柔焦虚化前景。',
      ],
      'matchedTemplateId': 'tpl_01',
      'matchedTemplateTitle': '咖啡馆窗边侧颜微笑',
      'sampleUrl': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&w=800&q=80',
      'similarity': 94,
    },
    {
      'name': '街道漫步街拍',
      'icon': Icons.directions_walk_outlined,
      'lighting': '自然漫射光，避开正午顶光',
      'composition': '单侧街道纵深透视线',
      'focal': '35mm / 85mm 远景',
      'recommendations': [
        '大步向前迈出，风衣或裙摆自然扬起。',
        '同伴叫名字瞬间轻快回眸微笑。',
        '一只手可以轻触耳边发丝，增加抓拍生动感。',
        '手机低角度略微向上倾斜，拉长腿部比例。',
      ],
      'matchedTemplateId': 'tpl_02',
      'matchedTemplateTitle': '武康路梧桐树下回眸抓拍',
      'sampleUrl': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=800&q=80',
      'similarity': 91,
    },
    {
      'name': '镜子试衣自拍',
      'icon': Icons.crop_portrait_outlined,
      'lighting': '镜前环形均匀正面光源',
      'composition': '中心竖幅 + 留白顶部',
      'focal': '24mm 广角微仰',
      'recommendations': [
        '手机挡住半边脸，眼神注视屏幕中的自己。',
        '单手插兜或拿小包，重心放在后腿上。',
        '前腿向前点地伸直，视觉显瘦显腿长。',
        '肩膀一高一低微侧，避免呆板正立。',
      ],
      'matchedTemplateId': 'tpl_03',
      'matchedTemplateTitle': '试衣间全身镜轻倚自拍',
      'sampleUrl': 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=800&q=80',
      'similarity': 96,
    },
    {
      'name': '夜景复古车拍',
      'icon': Icons.nights_stay_outlined,
      'lighting': '后置闪光灯直打 + 窗外霓虹虚化',
      'composition': '斜对角构图 + 窗户倒影',
      'focal': '35mm 胶片定焦',
      'recommendations': [
        '开启相机强制后置闪光灯，压暗车内杂色。',
        '身体靠在车门扶手，单手托腮看车窗外。',
        '车窗玻璃反光带出梦幻光斑与夜景氛围。',
        '神态慵懒松弛，享受下班路上的独处时光。',
      ],
      'matchedTemplateId': 'tpl_07',
      'matchedTemplateTitle': '胶片复古闪光灯车窗夜景',
      'sampleUrl': 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?auto=format&fit=crop&w=800&q=80',
      'similarity': 89,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final curScene = _scenes[_selectedSceneIndex];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI 拍照姿势助手'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 顶部场景选择胶囊
            const Text(
              '请选择你当前的拍摄场景',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _scenes.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final isSelected = _selectedSceneIndex == index;
                  final s = _scenes[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedSceneIndex = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.brandPink : AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(22),
                        border: isSelected ? null : Border.all(color: AppColors.divider),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            s['icon'] as IconData,
                            size: 16,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s['name'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // AI 分析卡片
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.lightPink,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          color: AppColors.brandPink,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${curScene['name']} · AI 推荐构图',
                              style: AppTextStyles.title,
                            ),
                            Text(
                              '姿势适配度 ${curScene['similarity']}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: 16),

                  // 摄影参数建议
                  Row(
                    children: [
                      _buildSpecTag('光线', curScene['lighting'] as String),
                      const SizedBox(width: 8),
                      _buildSpecTag('构图', curScene['composition'] as String),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSpecTag('推荐焦段', curScene['focal'] as String),

                  const SizedBox(height: 20),
                  const Text(
                    '动作与姿势拆解：',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 步骤指引
                  ...((curScene['recommendations'] as List<String>).asMap().entries.map((entry) {
                    final idx = entry.key + 1;
                    final text = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.only(right: 8, top: 1),
                            decoration: const BoxDecoration(
                              color: AppColors.lightPink,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '$idx',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              text,
                              style: AppTextStyles.body,
                            ),
                          ),
                        ],
                      ),
                    );
                  })),

                  const SizedBox(height: 16),

                  // 推荐跟拍模板快捷操作
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            curScene['sampleUrl'] as String,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 50,
                              height: 50,
                              color: AppColors.tagBg,
                              child: const Icon(Icons.photo_outlined, size: 24),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                '匹配参考模板',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                curScene['matchedTemplateTitle'] as String,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 一键进入相机跟拍
                  AppButton(
                    text: '使用此姿势进入跟拍',
                    icon: Icons.camera_alt_outlined,
                    width: double.infinity,
                    onPressed: () {
                      final refUrl = curScene['sampleUrl'] as String;
                      final tplId = curScene['matchedTemplateId'] as String;
                      final tplTitle = curScene['matchedTemplateTitle'] as String;
                      context.push(
                        '/camera?refUrl=${Uri.encodeComponent(refUrl)}&templateId=$tplId&templateTitle=${Uri.encodeComponent(tplTitle)}',
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecTag(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.tagBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

