import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../widgets/commit_calendar.dart';
import 'day_commits_view.dart';

class CommitCalendarView extends StatelessWidget {
  const CommitCalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Commit History',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (appState.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (appState.errorMessage != null)
            Center(
              child: Text(
                appState.errorMessage!,
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
            )
          else
            Expanded(
              child: CommitCalendar(
                commitCounts: appState.commitCounts,
                onDateSelected: (date) async {
                  // First load the commits for the selected date
                  await appState.selectDate(date);
                  // Then navigate to the day commits view
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DayCommitsView(selectedDate: date),
                    ),
                  );
                },
                selectedDate: appState.selectedDate,
              ),
            ),
        ],
      ),
    );
  }
}
