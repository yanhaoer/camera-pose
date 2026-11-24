/// 拍照分类模型
class PhotoCategory {
  final String id;
  final String name;
  final String icon;
  final String coverUrl;
  final String description;

  const PhotoCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.coverUrl,
    this.description = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'coverUrl': coverUrl,
      'description': description,
    };
  }

  factory PhotoCategory.fromJson(Map<String, dynamic> json) {
    return PhotoCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      coverUrl: json['coverUrl'] as String,
      description: json['description'] as String? ?? '',
    );
  }
}

