import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/git_repository.dart';

class StorageService {
  static const String _recentRepositoriesKey = 'recent_repositories';
  static const int _maxRecentRepositories = 5;

  /// Get recent repositories
  static Future<List<GitRepository>> getRecentRepositories() async {
    final prefs = await SharedPreferences.getInstance();
    final repositoriesJson = prefs.getString(_recentRepositoriesKey);
    
    if (repositoriesJson == null) {
      return [];
    }

    try {
      final repositoriesList = jsonDecode(repositoriesJson) as List;
      return repositoriesList
          .map((repo) => GitRepository.fromMap(repo))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Add or update a repository in recent list
  static Future<void> addRecentRepository(GitRepository repository) async {
    final prefs = await SharedPreferences.getInstance();
    final recentRepos = await getRecentRepositories();

    // Remove if already exists
    recentRepos.removeWhere((repo) => repo.path == repository.path);

    // Add to the beginning
    recentRepos.insert(0, repository.copyWith(lastAccessed: DateTime.now()));

    // Keep only max recent repositories
    if (recentRepos.length > _maxRecentRepositories) {
      recentRepos.removeRange(_maxRecentRepositories, recentRepos.length);
    }

    // Save back to storage
    final repositoriesJson = jsonEncode(
      recentRepos.map((repo) => repo.toMap()).toList(),
    );
    await prefs.setString(_recentRepositoriesKey, repositoriesJson);
  }

  /// Remove a repository from recent list
  static Future<void> removeRecentRepository(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final recentRepos = await getRecentRepositories();

    recentRepos.removeWhere((repo) => repo.path == path);

    // Save back to storage
    final repositoriesJson = jsonEncode(
      recentRepos.map((repo) => repo.toMap()).toList(),
    );
    await prefs.setString(_recentRepositoriesKey, repositoriesJson);
  }

  /// Clear all recent repositories
  static Future<void> clearRecentRepositories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentRepositoriesKey);
  }
}
