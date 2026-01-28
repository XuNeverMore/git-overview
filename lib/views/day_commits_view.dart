import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/git_commit.dart';

class DayCommitsView extends StatefulWidget {
  final DateTime selectedDate;

  const DayCommitsView({super.key, required this.selectedDate});

  @override
  State<DayCommitsView> createState() => _DayCommitsViewState();
}

class _DayCommitsViewState extends State<DayCommitsView> with TickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<GitCommit>> _commitsByAuthor = {};
  List<String> _authors = [];

  @override
  void initState() {
    super.initState();
    // Initialize tab controller with length 0 initially
    _tabController = TabController(length: 0, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final commits = appState.getCommitsForDate(widget.selectedDate);
    _commitsByAuthor = _groupCommitsByAuthor(commits);
    _authors = _commitsByAuthor.keys.toList();

    // Update tab controller if authors list has changed
    if (_tabController.length != _authors.length) {
      _tabController.dispose();
      _tabController = TabController(length: _authors.length, vsync: this);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Commits on ${widget.selectedDate.year}-${widget.selectedDate.month.toString().padLeft(2, '0')}-${widget.selectedDate.day.toString().padLeft(2, '0')}',
        ),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        bottom: commits.isEmpty
            ? null
            : TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: _authors.map((author) => Tab(text: author)).toList(),
              ),
      ),
      body: SafeArea(
        child: commits.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No commits found for this date', style: TextStyle(fontSize: 16, color: Colors.grey)),
                  ],
                ),
              )
            : TabBarView(
                controller: _tabController,
                children: _authors.map((author) {
                  final authorCommits = _commitsByAuthor[author]!;
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Copy button
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: () => _copyAllCommitMessages(authorCommits),
                            icon: const Icon(Icons.copy, size: 16),
                            label: const Text('Copy All Messages'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                              textStyle: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Commit list
                        Expanded(
                          child: ListView.builder(
                            itemCount: authorCommits.length,
                            itemBuilder: (context, index) {
                              final commit = authorCommits[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(commit.message, style: const TextStyle(fontSize: 14)),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${commit.hash.substring(0, 7)} · ${_formatTime(commit.date)}',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }

  Map<String, List<GitCommit>> _groupCommitsByAuthor(List<GitCommit> commits) {
    final Map<String, List<GitCommit>> grouped = {};
    final Set<String> seenHashes = {};

    for (final commit in commits) {
      // Skip duplicate commits based on hash
      if (seenHashes.contains(commit.hash)) {
        continue;
      }
      seenHashes.add(commit.hash);

      if (!grouped.containsKey(commit.author)) {
        grouped[commit.author] = [];
      }
      grouped[commit.author]!.add(commit);
    }

    return grouped;
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  // Copy all commit messages for an author to clipboard
  Future<void> _copyAllCommitMessages(List<GitCommit> commits) async {
    final messages = commits.map((commit) => commit.message).join('\n');
    await Clipboard.setData(ClipboardData(text: messages));

    // Show a snackbar to inform user
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('All commit messages copied to clipboard'), duration: Duration(seconds: 2)));
  }
}
