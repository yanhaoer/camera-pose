/// 用户拍摄照片日记记录模型
class PhotoRecord {
  final String id;
  final String? templateId;
  final String templateTitle;
  final String photoPath;
  final DateTime createdAt;
  final String filterType;
  final String note;

  const PhotoRecord({
    required this.id,
    this.templateId,
    this.templateTitle = '自由跟拍',
    required this.photoPath,
    required this.createdAt,
    this.filterType = '自然原图',
    this.note = '',
  });

  PhotoRecord copyWith({
    String? id,
    String? templateId,
    String? templateTitle,
    String? photoPath,
    DateTime? createdAt,
    String? filterType,
    String? note,
  }) {
    return PhotoRecord(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      templateTitle: templateTitle ?? this.templateTitle,
      photoPath: photoPath ?? this.photoPath,
      createdAt: createdAt ?? this.createdAt,
      filterType: filterType ?? this.filterType,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'templateId': templateId,
      'templateTitle': templateTitle,
      'photoPath': photoPath,
      'createdAt': createdAt.toIso8601String(),
      'filterType': filterType,
      'note': note,
    };
  }

  factory PhotoRecord.fromJson(Map<String, dynamic> json) {
    return PhotoRecord(
      id: json['id'] as String,
      templateId: json['templateId'] as String?,
      templateTitle: json['templateTitle'] as String? ?? '自由跟拍',
      photoPath: json['photoPath'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      filterType: json['filterType'] as String? ?? '自然原图',
      note: json['note'] as String? ?? '',
    );
  }
}

