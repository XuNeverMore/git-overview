import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../widgets/repository_info_panel.dart';
import 'commit_calendar_view.dart';
import 'commit_detail_view.dart';

class RepositoryView extends StatefulWidget {
  const RepositoryView({super.key});

  @override
  State<RepositoryView> createState() => _RepositoryViewState();
}

class _RepositoryViewState extends State<RepositoryView> {
  // Show branch selection dialog
  void _showBranchSelectionDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Switch Branch'),
          content: SizedBox(
            width: 300,
            height: 400,
            child: ListView.builder(
              itemCount: appState.branches.length,
              itemBuilder: (context, index) {
                final branch = appState.branches[index];
                return ListTile(
                  title: Text(branch),
                  onTap: () async {
                    // Close dialog
                    Navigator.of(context).pop();

                    // Switch branch and show feedback
                    final success = await appState.switchBranch(branch);

                    // Show feedback
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Branch switched successfully!')));
                    } else if (appState.errorMessage != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(appState.errorMessage!), backgroundColor: Colors.red));
                    }
                  },
                );
              },
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel'))],
        );
      },
    );
  }

  // Pull current branch code
  void _pullCurrentBranch(AppState appState) {
    if (appState.currentRepository == null) return;

    _performPull(appState);
  }

  // Perform git pull and show feedback
  Future<void> _performPull(AppState appState) async {
    final success = await appState.pullCurrentBranch();

    // Show feedback
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pull successful!')));
    } else if (appState.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(appState.errorMessage!), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Git Overview - ${appState.currentRepository?.name ?? ''}'),
        actions: [
          if (appState.currentRepository != null)
            IconButton(icon: const Icon(Icons.refresh), onPressed: appState.isLoading ? null : appState.refreshRepository),
          if (appState.currentRepository != null)
            IconButton(
              icon: appState.isLoading
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : const Icon(Icons.download),
              onPressed: appState.isLoading ? null : () => _pullCurrentBranch(appState),
              tooltip: 'Pull current branch',
            ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: appState.currentRepository == null
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                // Left sidebar - Repository info and controls
                if (MediaQuery.of(context).size.width > 768)
                  SizedBox(
                    width: 250,
                    child: Column(
                      children: [
                        Card(
                          margin: const EdgeInsets.all(8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appState.currentRepository!.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  appState.currentRepository!.path,
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (appState.currentRepository!.branch != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text('Branch: ${appState.currentRepository!.branch}', style: const TextStyle(fontSize: 12)),
                                  ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () {
                                    // Show branch selection dialog
                                    _showBranchSelectionDialog(context, appState);
                                  },
                                  child: const Text('Switch Branch'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Repository info panel
                        Expanded(
                          child: RepositoryInfoPanel(
                            repositoryInfo: appState.repositoryInfo,
                            branches: appState.branches,
                            tags: appState.tags,
                            isLoading: appState.isLoading,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Main content - Commit calendar
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: CommitCalendarView()),

                      // Commit detail panel
                      if (appState.selectedDate != null && MediaQuery.of(context).size.height > 600)
                        Container(
                          height: 300,
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: Colors.grey.shade200)),
                          ),
                          child: CommitDetailView(),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
