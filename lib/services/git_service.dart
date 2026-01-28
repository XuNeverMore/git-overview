import 'dart:io';
import 'package:process_run/process_run.dart';
import '../models/git_commit.dart';
import '../models/git_repository.dart';

class GitService {
  /// Check if a directory is a Git repository
  static Future<bool> isGitRepository(String directory) async {
    try {
      final shell = Shell(workingDirectory: directory);
      final result = await shell.run('git rev-parse --is-inside-work-tree');
      return result.outText.toString().trim() == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Get repository information
  static Future<GitRepository?> getRepositoryInfo(String directory) async {
    try {
      // Get current branch
      final shell = Shell(workingDirectory: directory);
      final branchResult = await shell.run('git rev-parse --abbrev-ref HEAD');
      final branch = branchResult.outText.toString().trim();

      // Get repository name from directory
      final directoryName = Directory(directory).path.split(Platform.pathSeparator).last;

      return GitRepository(path: directory, name: directoryName, branch: branch, lastAccessed: DateTime.now());
    } catch (e) {
      return null;
    }
  }

  /// Get commit history
  static Future<List<GitCommit>> getCommits(String directory, {int limit = 1000, String? since, String? until, String? author}) async {
    var command = 'git log --pretty=format:%H|%an|%ae|%ai|%s --numstat';

    if (limit > 0) {
      command += ' -$limit';
    }

    if (since != null) {
      command += ' --since="$since"';
    }

    if (until != null) {
      command += ' --until="$until"';
    }

    if (author != null) {
      command += ' --author="$author"';
    }

    try {
      final shell = Shell(workingDirectory: directory);
      final result = await shell.run(command);

      return _parseGitLog(result.outText.toString());
    } catch (e) {
      return [];
    }
  }

  /// Parse git log output
  static List<GitCommit> _parseGitLog(String logOutput) {
    final commits = <GitCommit>[];
    final lines = logOutput.split('\n');

    GitCommit? currentCommit;
    int? additions;
    int? deletions;
    final changedFiles = <String>[];

    for (final line in lines) {
      if (line.isEmpty) continue;

      // Check if line starts with commit hash pattern
      if (line.length > 40 && !line.startsWith(' ') && !line.startsWith('\t')) {
        // Save previous commit if exists
        if (currentCommit != null) {
          commits.add(
            currentCommit.copyWith(
              additions: additions,
              deletions: deletions,
              changedFiles: changedFiles.isNotEmpty ? changedFiles : null,
            ),
          );
        }

        // Parse new commit
        final parts = line.split('|');
        if (parts.length >= 5) {
          currentCommit = GitCommit(
            hash: parts[0],
            author: parts[1],
            email: parts[2],
            date: DateTime.parse(parts[3]),
            message: parts[4],
          );
          additions = 0;
          deletions = 0;
          changedFiles.clear();
        }
      } else if (currentCommit != null && line.startsWith('\t')) {
        // Parse file changes
        final fileParts = line.trim().split('\t');
        if (fileParts.length == 3) {
          final addStr = fileParts[0];
          final delStr = fileParts[1];
          final file = fileParts[2];

          if (addStr != '-') {
            final addCount = int.tryParse(addStr) ?? 0;
            additions = (additions ?? 0) + addCount;
          }
          if (delStr != '-') {
            final delCount = int.tryParse(delStr) ?? 0;
            deletions = (deletions ?? 0) + delCount;
          }
          changedFiles.add(file);
        }
      }
    }

    // Add the last commit
    if (currentCommit != null) {
      commits.add(
        currentCommit.copyWith(
          additions: additions,
          deletions: deletions,
          changedFiles: changedFiles.isNotEmpty ? changedFiles : null,
        ),
      );
    }

    return commits;
  }

  /// Get commit authors
  static Future<List<String>> getAuthors(String directory) async {
    try {
      final shell = Shell(workingDirectory: directory);
      final result = await shell.run('git log --pretty=format:%an <%ae> --reverse');

      final authors = <String>{};
      for (final line in result.outText.toString().split('\n')) {
        if (line.isNotEmpty) {
          authors.add(line);
        }
      }

      return authors.toList();
    } catch (e) {
      return [];
    }
  }

  /// Get commits for a specific date
  static Future<List<GitCommit>> getCommitsForDate(String directory, DateTime date) async {
    final since = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} 00:00:00';
    final until = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} 23:59:59';

    return getCommits(directory, since: since, until: until);
  }

  /// Get repository details
  static Future<Map<String, dynamic>> getRepositoryDetails(String directory) async {
    final details = <String, dynamic>{};

    try {
      final shell = Shell(workingDirectory: directory);

      // Get first commit date (repository creation date)
      final firstCommitResult = await shell.run('git log --reverse --pretty=format:%ai | head -1');
      final firstCommitDate = firstCommitResult.outText.toString().trim();
      if (firstCommitDate.isNotEmpty) {
        details['createdAt'] = firstCommitDate;
      }

      // Get head reference
      final headResult = await shell.run('git rev-parse --abbrev-ref HEAD');
      final head = headResult.outText.toString().trim();
      if (head.isNotEmpty) {
        details['head'] = head;
      }
    } catch (e) {
      // Ignore errors and return empty map
    }

    return details;
  }

  /// Get all branches
  static Future<List<String>> getBranches(String directory) async {
    try {
      final shell = Shell(workingDirectory: directory);
      final result = await shell.run('git branch -a');

      final branches = <String>[];
      for (final line in result.outText.toString().split('\n')) {
        final trimmedLine = line.trim();
        if (trimmedLine.isNotEmpty) {
          // Remove leading * and spaces
          final branchName = trimmedLine.replaceAll('*', '').trim();
          branches.add(branchName);
        }
      }

      return branches;
    } catch (e) {
      return [];
    }
  }

  /// Get all tags
  static Future<List<String>> getTags(String directory) async {
    try {
      final shell = Shell(workingDirectory: directory);
      final result = await shell.run('git tag');

      final tags = <String>[];
      for (final line in result.outText.toString().split('\n')) {
        final trimmedLine = line.trim();
        if (trimmedLine.isNotEmpty) {
          tags.add(trimmedLine);
        }
      }

      return tags;
    } catch (e) {
      return [];
    }
  }

  /// Switch to a branch
  static Future<bool> switchBranch(String directory, String branch) async {
    try {
      final shell = Shell(workingDirectory: directory);
      final results = await shell.run('git checkout $branch');
      // Check if all results have exit code 0
      return results.every((result) => result.exitCode == 0);
    } catch (e) {
      return false;
    }
  }

  /// Pull changes for the current branch
  static Future<bool> pullBranch(String directory) async {
    try {
      final shell = Shell(workingDirectory: directory);
      final results = await shell.run('git pull');
      // Check if all results have exit code 0
      return results.every((result) => result.exitCode == 0);
    } catch (e) {
      return false;
    }
  }
}
