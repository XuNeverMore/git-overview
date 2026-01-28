import 'package:flutter/material.dart';

class FilterPanel extends StatefulWidget {
  final List<String> authors;
  final Function({String? author, DateTime? since, DateTime? until, String? search}) onFilterChanged;
  final bool isLoading;

  const FilterPanel({super.key, required this.authors, required this.onFilterChanged, this.isLoading = false});

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  String? _selectedAuthor;
  DateTime? _sinceDate;
  DateTime? _untilDate;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filters', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Author filter
            DropdownButtonFormField<String>(
              initialValue: _selectedAuthor,
              hint: const Text('Select author', style: TextStyle(fontSize: 12)),
              onChanged: widget.isLoading
                  ? null
                  : (value) {
                      setState(() {
                        _selectedAuthor = value;
                      });
                      widget.onFilterChanged(author: value, since: _sinceDate, until: _untilDate, search: _searchQuery);
                    },
              items: [
                const DropdownMenuItem<String>(value: null, child: Text('All authors', style: TextStyle(fontSize: 12))),
                for (final author in widget.authors) DropdownMenuItem<String>(value: author, child: Text(author, style: TextStyle(fontSize: 12))),
              ],
              decoration: const InputDecoration(
                labelText: 'Author',
                labelStyle: TextStyle(fontSize: 12),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              ),
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),

            // Date range filter
            Row(
              children: [
                Expanded(
                  child: TextField(
                    readOnly: true,
                    onTap: widget.isLoading ? null : () => _selectDate(context, true),
                    controller: TextEditingController(text: _sinceDate != null ? _formatDate(_sinceDate!) : 'From'),
                    decoration: const InputDecoration(
                      labelText: 'From',
                      labelStyle: TextStyle(fontSize: 12),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    readOnly: true,
                    onTap: widget.isLoading ? null : () => _selectDate(context, false),
                    controller: TextEditingController(text: _untilDate != null ? _formatDate(_untilDate!) : 'To'),
                    decoration: const InputDecoration(
                      labelText: 'To',
                      labelStyle: TextStyle(fontSize: 12),
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                    ),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Search filter
            TextField(
              onChanged: widget.isLoading
                  ? null
                  : (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                      widget.onFilterChanged(author: _selectedAuthor, since: _sinceDate, until: _untilDate, search: value);
                    },
              decoration: const InputDecoration(
                labelText: 'Search commit messages',
                labelStyle: TextStyle(fontSize: 12),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search, size: 18),
                contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              ),
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),

            // Clear filters button
            ElevatedButton(
              onPressed: widget.isLoading ? null : _clearFilters,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                textStyle: const TextStyle(fontSize: 12),
              ),
              child: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isSince) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isSince ? _sinceDate ?? DateTime.now().subtract(const Duration(days: 30)) : _untilDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isSince) {
          _sinceDate = picked;
        } else {
          _untilDate = picked;
        }
      });
      widget.onFilterChanged(author: _selectedAuthor, since: _sinceDate, until: _untilDate, search: _searchQuery);
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedAuthor = null;
      _sinceDate = null;
      _untilDate = null;
      _searchQuery = '';
    });
    widget.onFilterChanged(author: null, since: null, until: null, search: '');
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
