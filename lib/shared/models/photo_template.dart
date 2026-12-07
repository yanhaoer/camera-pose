/// 拍照灵感与姿势参考模板模型
class PhotoTemplate {
  final String id;
  final String title;
  final String categoryId;
  final String coverUrl;
  final String referenceImageUrl;
  final String description;
  final List<String> shootingTips;
  final List<String> tags;
  final bool isFavorite;
  final String scene;
  final String difficulty; // 如: "简单", "进阶", "大师"
  final String focalLength; // 如: "28mm 广角", "50mm 标准", "85mm 特写"
  final String poseType; // 'standing', 'sitting', 'half_body', 'mirror', 'back_look', 'couple'
  final String quickTip; // 相机内单行动作口诀提示
  final DateTime createdAt;

  const PhotoTemplate({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.coverUrl,
    required this.referenceImageUrl,
    required this.description,
    required this.shootingTips,
    required this.tags,
    this.isFavorite = false,
    this.scene = "日常生活",
    this.difficulty = "简单",
    this.focalLength = "50mm",
    this.poseType = "standing",
    this.quickTip = "放松肩膀，身体微侧45度更显瘦",
    required this.createdAt,
  });

  PhotoTemplate copyWith({
    String? id,
    String? title,
    String? categoryId,
    String? coverUrl,
    String? referenceImageUrl,
    String? description,
    List<String>? shootingTips,
    List<String>? tags,
    bool? isFavorite,
    String? scene,
    String? difficulty,
    String? focalLength,
    String? poseType,
    String? quickTip,
    DateTime? createdAt,
  }) {
    return PhotoTemplate(
      id: id ?? this.id,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      coverUrl: coverUrl ?? this.coverUrl,
      referenceImageUrl: referenceImageUrl ?? this.referenceImageUrl,
      description: description ?? this.description,
      shootingTips: shootingTips ?? this.shootingTips,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      scene: scene ?? this.scene,
      difficulty: difficulty ?? this.difficulty,
      focalLength: focalLength ?? this.focalLength,
      poseType: poseType ?? this.poseType,
      quickTip: quickTip ?? this.quickTip,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'categoryId': categoryId,
      'coverUrl': coverUrl,
      'referenceImageUrl': referenceImageUrl,
      'description': description,
      'shootingTips': shootingTips,
      'tags': tags,
      'isFavorite': isFavorite,
      'scene': scene,
      'difficulty': difficulty,
      'focalLength': focalLength,
      'poseType': poseType,
      'quickTip': quickTip,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PhotoTemplate.fromJson(Map<String, dynamic> json) {
    return PhotoTemplate(
      id: json['id'] as String,
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      coverUrl: json['coverUrl'] as String,
      referenceImageUrl: json['referenceImageUrl'] as String,
      description: json['description'] as String? ?? '',
      shootingTips: (json['shootingTips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      tags: (json['tags'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      isFavorite: json['isFavorite'] as bool? ?? false,
      scene: json['scene'] as String? ?? '日常生活',
      difficulty: json['difficulty'] as String? ?? '简单',
      focalLength: json['focalLength'] as String? ?? '50mm',
      poseType: json['poseType'] as String? ?? 'standing',
      quickTip: json['quickTip'] as String? ?? '放松肩膀，身体微侧45度更显瘦',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}
