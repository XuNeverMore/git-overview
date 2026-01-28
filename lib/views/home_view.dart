import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../widgets/repository_selector.dart';
import '../widgets/recent_repositories_list.dart';
import 'repository_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    // Initialize app state
    final appState = Provider.of<AppState>(context, listen: false);
    appState.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Git Overview')),
      body: _buildRepositorySelectionView(appState),
    );
  }

  Widget _buildRepositorySelectionView(AppState appState) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Welcome to Git Overview',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text('Select a Git repository to view commit history', textAlign: TextAlign.center),
              const SizedBox(height: 32),
              RepositorySelector(
                onRepositorySelected: (path) async {
                  if (_isNavigating) return;
                  _isNavigating = true;

                  try {
                    final success = await appState.selectRepository(path);
                    if (success) {
                      await Navigator.of(context).push(MaterialPageRoute(builder: (context) => const RepositoryView()));
                      print('Navigated to RepositoryView');
                    }
                  } finally {
                    _isNavigating = false;
                  }
                },
                isLoading: appState.isLoading,
              ),
              const SizedBox(height: 32),
              if (appState.recentRepositories.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Recent Repositories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    RecentRepositoriesList(
                      recentRepositories: appState.recentRepositories,
                      onRepositorySelected: (path) async {
                        if (_isNavigating) return;
                        _isNavigating = true;

                        try {
                          final success = await appState.selectRepository(path);
                          if (success) {
                            await Navigator.of(context).push(MaterialPageRoute(builder: (context) => const RepositoryView()));
                            print('Navigated to RepositoryView');
                          }
                        } finally {
                          _isNavigating = false;
                        }
                      },
                      onRemoveRepository: appState.removeRecentRepository,
                      isLoading: appState.isLoading,
                    ),
                  ],
                ),
              if (appState.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    appState.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
