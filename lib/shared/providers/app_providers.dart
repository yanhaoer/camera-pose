import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/mock_repositories.dart';
import '../models/photo_category.dart';
import '../models/photo_record.dart';
import '../models/photo_template.dart';
import '../models/user_profile.dart';

// Repositories
final templateRepositoryProvider = Provider<ITemplateRepository>((ref) {
  return MockTemplateRepository();
});

final albumRepositoryProvider = Provider<IAlbumRepository>((ref) {
  return MockAlbumRepository();
});

final userRepositoryProvider = Provider<IUserRepository>((ref) {
  return MockUserRepository();
});

// Categories Provider
final categoriesProvider = FutureProvider<List<PhotoCategory>>((ref) async {
  final repo = ref.watch(templateRepositoryProvider);
  return repo.getCategories();
});

// Selected Category Filter for Discover / Home
final selectedCategoryProvider = StateProvider<String>((ref) => 'all');

// Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Templates List Provider (reacts to category & search)
final templatesListProvider = FutureProvider<List<PhotoTemplate>>((ref) async {
  final repo = ref.watch(templateRepositoryProvider);
  final category = ref.watch(selectedCategoryProvider);
  final query = ref.watch(searchQueryProvider);

  if (query.trim().isNotEmpty) {
    return repo.searchTemplates(query);
  }
  return repo.getTemplatesByCategory(category);
});

// Single Template Provider
final templateDetailProvider = FutureProvider.family<PhotoTemplate?, String>((ref, id) async {
  final repo = ref.watch(templateRepositoryProvider);
  return repo.getTemplateById(id);
});

// Favorites Notifier
class FavoritesNotifier extends StateNotifier<AsyncValue<List<PhotoTemplate>>> {
  final ITemplateRepository _repo;

  FavoritesNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final list = await _repo.getFavorites();
      state = AsyncValue.data(list);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> toggleFavorite(String templateId) async {
    final isFav = await _repo.toggleFavorite(templateId);
    await loadFavorites();
    return isFav;
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, AsyncValue<List<PhotoTemplate>>>((ref) {
  final repo = ref.watch(templateRepositoryProvider);
  return FavoritesNotifier(repo);
});

// Album Records Notifier
class AlbumNotifier extends StateNotifier<AsyncValue<List<PhotoRecord>>> {
  final IAlbumRepository _repo;

  AlbumNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadRecords();
  }

  Future<void> loadRecords() async {
    try {
      final records = await _repo.getRecords();
      state = AsyncValue.data(records);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addRecord(PhotoRecord record) async {
    await _repo.addRecord(record);
    await loadRecords();
  }

  Future<void> deleteRecord(String id) async {
    await _repo.deleteRecord(id);
    await loadRecords();
  }
}

final albumProvider = StateNotifierProvider<AlbumNotifier, AsyncValue<List<PhotoRecord>>>((ref) {
  final repo = ref.watch(albumRepositoryProvider);
  return AlbumNotifier(repo);
});

// User Profile Notifier
class UserProfileNotifier extends StateNotifier<AsyncValue<UserProfile>> {
  final IUserRepository _repo;

  UserProfileNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final p = await _repo.getUserProfile();
      state = AsyncValue.data(p);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _repo.updateProfile(profile);
    state = AsyncValue.data(profile);
  }
}

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, AsyncValue<UserProfile>>((ref) {
  final repo = ref.watch(userRepositoryProvider);
  return UserProfileNotifier(repo);
});

