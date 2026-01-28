import 'package:flutter/material.dart';
import 'dart:math';

class CommitCalendar extends StatefulWidget {
  final Map<DateTime, int> commitCounts;
  final Function(DateTime) onDateSelected;
  final DateTime? selectedDate;

  const CommitCalendar({super.key, required this.commitCounts, required this.onDateSelected, this.selectedDate});

  @override
  State<CommitCalendar> createState() => _CommitCalendarState();
}

class _CommitCalendarState extends State<CommitCalendar> {
  final ScrollController _listController = ScrollController();
  final ScrollController _sidebarController = ScrollController();
  late List<DateTime> _months;
  late List<GlobalKey> _monthKeys;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final startDate = DateTime(now.year - 1, now.month, now.day);
    final endDate = now;
    _months = _groupDatesByMonth(startDate, endDate);
    // Reverse the list to show in reverse chronological order
    _months = _months.reversed.toList();
    // Initialize month keys
    _monthKeys = List.generate(_months.length, (index) => GlobalKey());
  }

  @override
  void didUpdateWidget(CommitCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reinitialize month keys if months list changes
    if (_months.length != _monthKeys.length) {
      _monthKeys = List.generate(_months.length, (index) => GlobalKey());
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDate = DateTime(now.year - 1, now.month, now.day);
    final endDate = now;

    // Calculate max commit count for color scaling
    final maxCommits = widget.commitCounts.values.isNotEmpty ? widget.commitCounts.values.reduce(max) : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Legend
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              const Text('Less', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 8),
              for (int i = 0; i < 5; i++)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: _getCommitColor((i / 4 * maxCommits).toInt(), maxCommits),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              const SizedBox(width: 8),
              const Text('More', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),

        // Calendar with sidebar
        Expanded(
          child: Row(
            children: [
              // Main calendar
              Expanded(
                child: ListView.builder(
                  controller: _listController,
                  itemCount: _months.length,
                  itemBuilder: (context, index) {
                    final month = _months[index];
                    return Container(key: _monthKeys[index], child: _buildMonthView(month, maxCommits));
                  },
                ),
              ),

              // Sidebar with month links
              Container(
                width: 100,
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: Colors.grey.shade200)),
                ),
                child: ListView.builder(
                  controller: _sidebarController,
                  itemCount: _months.length,
                  itemBuilder: (context, index) {
                    final month = _months[index];
                    return GestureDetector(
                      onTap: () {
                        // Scroll to the corresponding month in the main list
                        _scrollToMonth(index);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        child: Text(
                          '${month.year}-${month.month.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 12),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Group dates by year-month
  List<DateTime> _groupDatesByMonth(DateTime startDate, DateTime endDate) {
    final months = <DateTime>[];
    var currentDate = DateTime(startDate.year, startDate.month, 1);

    while (currentDate.isBefore(endDate.add(const Duration(days: 31)))) {
      months.add(DateTime(currentDate.year, currentDate.month, 1));
      currentDate = DateTime(currentDate.year, currentDate.month + 1, 1);
    }

    return months;
  }

  // Scroll to the specified month
  void _scrollToMonth(int index) {
    if (index < 0 || index >= _monthKeys.length) return;

    final key = _monthKeys[index];
    final context = key.currentContext;
    if (context != null) {
      final renderBox = context.findRenderObject() as RenderBox;
      final position = renderBox.localToGlobal(Offset.zero);

      // Scroll to the position of the month header
      _listController.animateTo(position.dy, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  // Build view for a single month
  Widget _buildMonthView(DateTime month, int maxCommits) {
    final daysInMonth = _getDaysInMonth(month.year, month.month);
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final startingWeekday = firstDayOfMonth.weekday;
    final now = DateTime.now();
    final isFutureMonth = month.year > now.year || (month.year == now.year && month.month > now.month);

    // Skip future months
    if (isFutureMonth) {
      return Container();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month header
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${_getMonthName(month.month)} ${month.year}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),

          // Weekday labels
          Row(
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) {
              return Expanded(
                child: Center(
                  child: Text(day, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ),
              );
            }).toList(),
          ),

          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, // 7 days per week
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.0,
            ),
            itemCount: 42, // 6 weeks max
            itemBuilder: (context, index) {
              final dayOffset = index - startingWeekday + 1;
              final day = dayOffset > 0 && dayOffset <= daysInMonth ? dayOffset : null;

              if (day == null) {
                return Container(); // Empty space
              }

              final date = DateTime(month.year, month.month, day);
              final count = widget.commitCounts[date] ?? 0;
              final color = _getCommitColor(count, maxCommits);
              final isSelected =
                  widget.selectedDate != null &&
                  date.year == widget.selectedDate!.year &&
                  date.month == widget.selectedDate!.month &&
                  date.day == widget.selectedDate!.day;
              final isToday = date.year == now.year && date.month == now.month && date.day == now.day;

              // Skip future days in current month
              final isFutureDay = month.year == now.year && month.month == now.month && day > now.day;
              if (isFutureDay) {
                return Container();
              }

              return GestureDetector(
                onTap: () => widget.onDateSelected(date),
                child: Tooltip(
                  message: '${date.month}/${date.day}/${date.year}: $count commits',
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      border: isSelected
                          ? Border.all(color: Colors.blue, width: 2)
                          : isToday
                          ? Border.all(color: Colors.red, width: 2) // 醒目的红色边框标记今天
                          : null,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Center(child: Text(day.toString(), style: const TextStyle(fontSize: 12))),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Get number of days in a month
  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  // Get month name
  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Color _getCommitColor(int count, int maxCommits) {
    if (count == 0) {
      return Colors.grey.shade200;
    }

    final intensity = count / maxCommits;
    if (intensity < 0.25) {
      return Colors.green.shade100;
    } else if (intensity < 0.5) {
      return Colors.green.shade300;
    } else if (intensity < 0.75) {
      return Colors.green.shade500;
    } else {
      return Colors.green.shade700;
    }
  }
}
