import 'package:flutter/material.dart';
import '../services/file_service.dart';
import '../services/git_service.dart';

class RepositorySelector extends StatefulWidget {
  final Function(String) onRepositorySelected;
  final bool isLoading;

  const RepositorySelector({super.key, required this.onRepositorySelected, this.isLoading = false});

  @override
  State<RepositorySelector> createState() => _RepositorySelectorState();
}

class _RepositorySelectorState extends State<RepositorySelector> {
  String? _errorMessage;

  Future<void> _selectRepository() async {
    print('RepositorySelector: Button clicked');
    setState(() {
      _errorMessage = null;
    });

    try {
      print('RepositorySelector: Calling FileService.selectDirectory()');
      // Select directory
      final directory = await FileService.selectDirectory();
      print('RepositorySelector: Selected directory: $directory');
      if (directory == null) return;

      // Check if it's a Git repository
      print('RepositorySelector: Checking if $directory is a Git repository');
      final isGitRepo = await GitService.isGitRepository(directory);
      print('RepositorySelector: Is Git repository: $isGitRepo');
      if (!isGitRepo) {
        setState(() {
          _errorMessage = 'Selected directory is not a Git repository';
        });
        return;
      }

      // Call callback
      print('RepositorySelector: Calling onRepositorySelected with $directory');
      widget.onRepositorySelected(directory);
    } catch (e) {
      print('RepositorySelector: Error: $e');
      setState(() {
        _errorMessage = 'Error selecting repository: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: widget.isLoading ? null : _selectRepository,
          child: widget.isLoading
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Select Git Repository'),
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
