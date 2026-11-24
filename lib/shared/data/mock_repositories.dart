import '../models/photo_category.dart';
import '../models/photo_record.dart';
import '../models/photo_template.dart';
import '../models/user_profile.dart';
import 'mock_data.dart';

/// 模板数据仓库抽象与 Mock 实现
abstract class ITemplateRepository {
  Future<List<PhotoTemplate>> getTemplates();
  Future<List<PhotoCategory>> getCategories();
  Future<PhotoTemplate?> getTemplateById(String id);
  Future<List<PhotoTemplate>> searchTemplates(String query);
  Future<List<PhotoTemplate>> getTemplatesByCategory(String categoryId);
  Future<bool> toggleFavorite(String id);
  Future<List<PhotoTemplate>> getFavorites();
}

class MockTemplateRepository implements ITemplateRepository {
  final List<PhotoTemplate> _templates = List.from(MockData.templates);
  final Set<String> _favoriteIds = {'tpl_01', 'tpl_02', 'tpl_04', 'tpl_07'};

  @override
  Future<List<PhotoTemplate>> getTemplates() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _templates.map((t) => t.copyWith(isFavorite: _favoriteIds.contains(t.id))).toList();
  }

  @override
  Future<List<PhotoCategory>> getCategories() async {
    return MockData.categories;
  }

  @override
  Future<PhotoTemplate?> getTemplateById(String id) async {
    final matches = _templates.where((e) => e.id == id);
    if (matches.isEmpty) return null;
    final item = matches.first;
    return item.copyWith(isFavorite: _favoriteIds.contains(item.id));
  }

  @override
  Future<List<PhotoTemplate>> searchTemplates(String query) async {
    if (query.trim().isEmpty) return getTemplates();
    final q = query.toLowerCase();
    final all = await getTemplates();
    return all.where((t) {
      final inTitle = t.title.toLowerCase().contains(q);
      final inDesc = t.description.toLowerCase().contains(q);
      final inTags = t.tags.any((tag) => tag.toLowerCase().contains(q));
      final inScene = t.scene.toLowerCase().contains(q);
      return inTitle || inDesc || inTags || inScene;
    }).toList();
  }

  @override
  Future<List<PhotoTemplate>> getTemplatesByCategory(String categoryId) async {
    final all = await getTemplates();
    if (categoryId == 'all') return all;
    return all.where((t) => t.categoryId == categoryId).toList();
  }

  @override
  Future<bool> toggleFavorite(String id) async {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
      return false;
    } else {
      _favoriteIds.add(id);
      return true;
    }
  }

  @override
  Future<List<PhotoTemplate>> getFavorites() async {
    final all = await getTemplates();
    return all.where((t) => _favoriteIds.contains(t.id)).toList();
  }
}

/// 相册日记数据仓库抽象与实现
abstract class IAlbumRepository {
  Future<List<PhotoRecord>> getRecords();
  Future<void> addRecord(PhotoRecord record);
  Future<void> deleteRecord(String id);
}

class MockAlbumRepository implements IAlbumRepository {
  final List<PhotoRecord> _records = [
    PhotoRecord(
      id: 'rec_01',
      templateId: 'tpl_01',
      templateTitle: '咖啡馆窗边侧颜微笑',
      photoPath: 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1?auto=format&fit=crop&w=800&q=80',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      filterType: '奶油暖光',
      note: '今天和闺蜜去静安喝手冲，光线真的绝美 ✨',
    ),
    PhotoRecord(
      id: 'rec_02',
      templateId: 'tpl_02',
      templateTitle: '武康路梧桐树下回眸抓拍',
      photoPath: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=800&q=80',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      filterType: '日系清新',
      note: '秋天的武康路落叶太有氛围感了！',
    ),
    PhotoRecord(
      id: 'rec_03',
      templateId: 'tpl_07',
      templateTitle: '胶片复古闪光灯车窗夜景',
      photoPath: 'https://images.unsplash.com/photo-1509198397868-475647b2a1e5?auto=format&fit=crop&w=800&q=80',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      filterType: '复古胶片',
      note: '深夜打车回家，随手一拍很有王家卫的电影感',
    ),
  ];

  @override
  Future<List<PhotoRecord>> getRecords() async {
    return List.from(_records)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> addRecord(PhotoRecord record) async {
    _records.insert(0, record);
  }

  @override
  Future<void> deleteRecord(String id) async {
    _records.removeWhere((r) => r.id == id);
  }
}

/// 用户资料数据仓库抽象与实现
abstract class IUserRepository {
  Future<UserProfile> getUserProfile();
  Future<void> updateProfile(UserProfile profile);
}

class MockUserRepository implements IUserRepository {
  UserProfile _profile = MockData.initialProfile;

  @override
  Future<UserProfile> getUserProfile() async {
    return _profile;
  }

  @override
  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
  }
}

