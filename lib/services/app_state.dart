import 'package:flutter/foundation.dart';
import '../models/git_commit.dart';
import '../models/git_repository.dart';
import '../services/git_service.dart';
import '../services/storage_service.dart';

class AppState extends ChangeNotifier {
  GitRepository? _currentRepository;
  List<GitRepository> _recentRepositories = [];
  List<GitCommit> _commits = [];
  List<GitCommit> _filteredCommits = [];
  Map<DateTime, int> _commitCounts = {};
  DateTime? _selectedDate;
  List<GitCommit> _selectedDateCommits = [];
  List<String> _authors = [];
  Map<String, dynamic> _repositoryInfo = {};
  List<String> _branches = [];
  List<String> _tags = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Filter parameters
  String? _selectedAuthor;
  DateTime? _sinceDate;
  DateTime? _untilDate;
  String _searchQuery = '';

  // Getters
  GitRepository? get currentRepository => _currentRepository;
  List<GitRepository> get recentRepositories => _recentRepositories;
  List<GitCommit> get commits => _filteredCommits.isNotEmpty ? _filteredCommits : _commits;
  Map<DateTime, int> get commitCounts => _commitCounts;
  DateTime? get selectedDate => _selectedDate;
  List<GitCommit> get selectedDateCommits => _selectedDateCommits;
  List<String> get authors => _authors;
  Map<String, dynamic> get repositoryInfo => _repositoryInfo;
  List<String> get branches => _branches;
  List<String> get tags => _tags;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize app state
  Future<void> initialize() async {
    // 不要在初始化时立即设置isLoading和调用notifyListeners()
    // 因为这可能会在构建过程中触发，导致FlutterError

    try {
      _recentRepositories = await StorageService.getRecentRepositories();
    } catch (e) {
      _errorMessage = 'Failed to load recent repositories';
    } finally {
      // 初始化完成后再更新状态
      notifyListeners();
    }
  }

  // Select a repository
  Future<bool> selectRepository(String path) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check if it's a git repository
      final isGitRepo = await GitService.isGitRepository(path);
      if (!isGitRepo) {
        _errorMessage = 'Selected directory is not a Git repository';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Get repository info
      final repoInfo = await GitService.getRepositoryInfo(path);
      if (repoInfo == null) {
        _errorMessage = 'Failed to get repository information';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentRepository = repoInfo;

      // Add to recent repositories
      await StorageService.addRecentRepository(repoInfo);
      _recentRepositories = await StorageService.getRecentRepositories();

      // Get authors
      _authors = await GitService.getAuthors(path);

      // Get repository info
      _repositoryInfo = await GitService.getRepositoryDetails(path);

      // Get branches
      _branches = await GitService.getBranches(path);

      // Get tags
      _tags = await GitService.getTags(path);

      // Load commits
      await loadCommits();
    } catch (e) {
      _errorMessage = 'Failed to select repository: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return true;
  }

  // Load commits for current repository
  Future<void> loadCommits({String? author, DateTime? since, DateTime? until}) async {
    if (_currentRepository == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Calculate date range if not provided
      final endDate = until ?? DateTime.now();
      final startDate = since ?? endDate.subtract(const Duration(days: 365));

      // Store filter parameters
      _selectedAuthor = author;
      _sinceDate = since;
      _untilDate = until;

      // Get commits
      _commits = await GitService.getCommits(
        _currentRepository!.path,
        since: '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
        until: '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
        author: author,
      );

      // Apply search filter if any
      _applySearchFilter(_searchQuery);

      // Calculate commit counts by date
      _commitCounts = {};
      for (final commit in _commits) {
        final date = DateTime(commit.date.year, commit.date.month, commit.date.day);
        _commitCounts[date] = (_commitCounts[date] ?? 0) + 1;
      }
    } catch (e) {
      _errorMessage = 'Failed to load commits: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Apply search filter
  void _applySearchFilter(String query) {
    _searchQuery = query;

    if (query.isEmpty) {
      _filteredCommits = [];
    } else {
      _filteredCommits = _commits.where((commit) {
        return commit.message.toLowerCase().contains(query.toLowerCase()) ||
            commit.author.toLowerCase().contains(query.toLowerCase()) ||
            commit.email.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }

    notifyListeners();
  }

  // Update filters
  void updateFilters({String? author, DateTime? since, DateTime? until, String? search}) {
    _searchQuery = search ?? _searchQuery;

    if (author != null || since != null || until != null) {
      loadCommits(author: author ?? _selectedAuthor, since: since ?? _sinceDate, until: until ?? _untilDate);
    } else {
      _applySearchFilter(_searchQuery);
    }
  }

  // Select a date to view commits
  Future<void> selectDate(DateTime date) async {
    if (_currentRepository == null) return;

    _isLoading = true;
    _selectedDate = date;
    notifyListeners();

    try {
      _selectedDateCommits = await GitService.getCommitsForDate(_currentRepository!.path, date);
    } catch (e) {
      _errorMessage = 'Failed to load commits for selected date';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear selected date
  void clearSelectedDate() {
    _selectedDate = null;
    _selectedDateCommits = [];
    notifyListeners();
  }

  // Get commits for a specific date
  List<GitCommit> getCommitsForDate(DateTime date) {
    return _commits.where((commit) {
      return commit.date.year == date.year && commit.date.month == date.month && commit.date.day == date.day;
    }).toList();
  }

  // Refresh current repository
  Future<void> refreshRepository() async {
    if (_currentRepository != null) {
      await selectRepository(_currentRepository!.path);
    }
  }

  // Remove a recent repository
  Future<void> removeRecentRepository(String path) async {
    await StorageService.removeRecentRepository(path);
    _recentRepositories = await StorageService.getRecentRepositories();
    notifyListeners();
  }

  // Switch branch
  Future<bool> switchBranch(String branch) async {
    if (_currentRepository == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await GitService.switchBranch(_currentRepository!.path, branch);
      if (success) {
        // Refresh repository information
        await refreshRepository();
        return true;
      } else {
        _errorMessage = 'Failed to switch branch';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to switch branch: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Pull current branch
  Future<bool> pullCurrentBranch() async {
    if (_currentRepository == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await GitService.pullBranch(_currentRepository!.path);
      if (success) {
        // Refresh repository information
        await refreshRepository();
        return true;
      } else {
        _errorMessage = 'Failed to pull changes';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Failed to pull changes: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
