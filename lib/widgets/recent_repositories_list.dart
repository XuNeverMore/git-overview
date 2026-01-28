import 'package:flutter/material.dart';
import '../models/git_repository.dart';

class RecentRepositoriesList extends StatelessWidget {
  final List<GitRepository> recentRepositories;
  final Function(String) onRepositorySelected;
  final Function(String) onRemoveRepository;
  final bool isLoading;

  const RecentRepositoriesList({
    super.key,
    required this.recentRepositories,
    required this.onRepositorySelected,
    required this.onRemoveRepository,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (recentRepositories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('No recent repositories'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentRepositories.length,
      itemBuilder: (context, index) {
        final repo = recentRepositories[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: ListTile(
            title: Text(repo.name),
            subtitle: Text(
              '${repo.path}\nLast accessed: ${_formatDate(repo.lastAccessed)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => onRemoveRepository(repo.path),
                ),
              ],
            ),
            onTap: isLoading ? null : () => onRepositorySelected(repo.path),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        } else {
          return '${difference.inMinutes}m ago';
        }
      } else {
        return '${difference.inHours}h ago';
      }
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}
