import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/git_commit.dart';

class CommitDetailView extends StatelessWidget {
  const CommitDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    if (appState.selectedDate == null) {
      return const Center(
        child: Text('Select a date to view commit details'),
      );
    }

    if (appState.selectedDateCommits.isEmpty) {
      return Center(
        child: Text('No commits on ${_formatDate(appState.selectedDate!)}'),
      );
    }

    // Group commits by author
    final commitsByAuthor = <String, List<GitCommit>>{};
    for (final commit in appState.selectedDateCommits) {
      final authorKey = '${commit.author} <${commit.email}>';
      if (!commitsByAuthor.containsKey(authorKey)) {
        commitsByAuthor[authorKey] = [];
      }
      commitsByAuthor[authorKey]!.add(commit);
    }

    return DefaultTabController(
      length: commitsByAuthor.length,
      child: Column(
        children: [
          TabBar(
            tabs: commitsByAuthor.keys.map((author) {
              return Tab(text: author.split(' ')[0]); // Show only author name
            }).toList(),
            isScrollable: true,
          ),
          Expanded(
            child: TabBarView(
              children: commitsByAuthor.values.map((commits) {
                return ListView.builder(
                  itemCount: commits.length,
                  itemBuilder: (context, index) {
                    final commit = commits[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              commit.message,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${commit.hash.substring(0, 7)} • ${_formatTime(commit.date)}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            if (commit.additions != null && commit.deletions != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '${commit.additions!} additions, ${commit.deletions!} deletions',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            if (commit.changedFiles != null && commit.changedFiles!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Changed files:',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                    for (final file in commit.changedFiles!.take(3))
                                      Text('  • $file', style: const TextStyle(fontSize: 12)),
                                    if (commit.changedFiles!.length > 3)
                                      Text(
                                        '  • ... and ${commit.changedFiles!.length - 3} more files',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
