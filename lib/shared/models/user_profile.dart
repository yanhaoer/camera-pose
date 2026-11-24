/// 用户个人资料模型
class UserProfile {
  final String id;
  final String nickname;
  final String avatarUrl;
  final String bio;
  final int shotCount;
  final int favoriteCount;
  final int followingCount;

  const UserProfile({
    required this.id,
    required this.nickname,
    required this.avatarUrl,
    required this.bio,
    this.shotCount = 0,
    this.favoriteCount = 0,
    this.followingCount = 0,
  });

  UserProfile copyWith({
    String? id,
    String? nickname,
    String? avatarUrl,
    String? bio,
    int? shotCount,
    int? favoriteCount,
    int? followingCount,
  }) {
    return UserProfile(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      shotCount: shotCount ?? this.shotCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nickname': nickname,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'shotCount': shotCount,
      'favoriteCount': favoriteCount,
      'followingCount': followingCount,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      nickname: json['nickname'] as String,
      avatarUrl: json['avatarUrl'] as String,
      bio: json['bio'] as String? ?? '',
      shotCount: json['shotCount'] as int? ?? 0,
      favoriteCount: json['favoriteCount'] as int? ?? 0,
      followingCount: json['followingCount'] as int? ?? 0,
    );
  }
}

