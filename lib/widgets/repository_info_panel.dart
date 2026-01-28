import 'package:flutter/material.dart';

class RepositoryInfoPanel extends StatelessWidget {
  final Map<String, dynamic> repositoryInfo;
  final List<String> branches;
  final List<String> tags;
  final bool isLoading;
  final Function()? onBack;

  const RepositoryInfoPanel({
    super.key,
    required this.repositoryInfo,
    required this.branches,
    required this.tags,
    this.isLoading = false,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with back button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Repository Info', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  if (onBack != null) IconButton(icon: const Icon(Icons.arrow_back, size: 16), onPressed: onBack, tooltip: 'Back'),
                ],
              ),
              const SizedBox(height: 12),

              // Repository basic info
              _buildInfoSection('Basic Info', [
                if (repositoryInfo.containsKey('createdAt')) _buildInfoRow('Created', repositoryInfo['createdAt']),
                if (repositoryInfo.containsKey('head')) _buildInfoRow('Head', repositoryInfo['head']),
              ]),
              const SizedBox(height: 16),

              // Branches
              _buildInfoSection('Branches', [
                if (branches.isEmpty)
                  const Text('No branches found', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...branches.map((branch) => _buildBranchItem(branch)).toList(),
              ]),
              const SizedBox(height: 16),

              // Tags
              _buildInfoSection('Tags', [
                if (tags.isEmpty)
                  const Text('No tags found', style: TextStyle(fontSize: 12, color: Colors.grey))
                else
                  ...tags.map((tag) => _buildTagItem(tag)).toList(),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildBranchItem(String branch) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.star, size: 14, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(child: Text(branch, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildTagItem(String tag) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.label, size: 14, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(child: Text(tag, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }
}
