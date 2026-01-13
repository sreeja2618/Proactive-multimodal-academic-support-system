import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../config/theme.dart';
import '../utils/constants.dart';
import '../utils/date_formatter.dart';
import '../utils/permissions.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _entries = [];
  bool _isLoading = true;

  // Filter State
  String _dept = 'CSE';
  String _year = '1';
  String _section = 'A';

  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

  @override
  void initState() {
    super.initState();
    _initializeFilters();
    _loadTimetable();
  }

  void _initializeFilters() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    if (user != null) {
      setState(() {
        _dept = user.department ?? 'CSE';
        _year = user.year ?? '1';
        _section = user.section ?? 'A';
      });
    }
  }

  Future<void> _loadTimetable() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get(
        AppConstants.timetableEndpoint,
        params: {'department': _dept, 'year': _year, 'section': _section},
      );
      setState(() {
        _entries = response as List;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading timetable: $e')),
        );
      }
    }
  }

  Future<void> _showAddClassDialog() async {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final locController = TextEditingController();
    String day = 'Monday';
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add New Class'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: codeController, decoration: const InputDecoration(labelText: 'Course Code')),
                TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Course Name')),
                TextField(controller: locController, decoration: const InputDecoration(labelText: 'Location')),
                DropdownButtonFormField<String>(
                  value: day,
                  items: _days.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (val) => setDialogState(() => day = val!),
                  decoration: const InputDecoration(labelText: 'Day'),
                ),
                ListTile(
                  title: const Text('Start Time'),
                  subtitle: Text(startTime.format(context)),
                  onTap: () async {
                    final picked = await showTimePicker(context: context, initialTime: startTime);
                    if (picked != null) setDialogState(() => startTime = picked);
                  },
                ),
                ListTile(
                  title: const Text('End Time'),
                  subtitle: Text(endTime.format(context)),
                  onTap: () async {
                    final picked = await showTimePicker(context: context, initialTime: endTime);
                    if (picked != null) setDialogState(() => endTime = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (codeController.text.isEmpty || nameController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter course code and name')),
                  );
                  return;
                }
                try {
                  await _apiService.post(AppConstants.timetableEndpoint, {
                    'course_code': codeController.text,
                    'course_name': nameController.text,
                    'location': locController.text,
                    'day_of_week': day,
                    'start_time': '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
                    'end_time': '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}',
                    'department': _dept,
                    'year': _year,
                    'section': _section,
                  });
                  if (mounted) {
                    Navigator.pop(context);
                    _loadTimetable();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Class added successfully')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error adding class: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final permissions = AppPermissions(authProvider);
    final canManage = permissions.canManageTimetable;

    return Scaffold(
      floatingActionButton: canManage
          ? FloatingActionButton(
              onPressed: _showAddClassDialog,
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          if (canManage)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButton<String>(
                      value: _dept,
                      items: ['CSE', 'ECE', 'MECH'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) {
                        setState(() => _dept = v!);
                        _loadTimetable();
                      },
                    ),
                  ),
                  Expanded(
                    child: DropdownButton<String>(
                      value: _year,
                      items: ['1', '2', '3', '4'].map((e) => DropdownMenuItem(value: e, child: Text('Year $e'))).toList(),
                      onChanged: (v) {
                        setState(() => _year = v!);
                        _loadTimetable();
                      },
                    ),
                  ),
                  Expanded(
                    child: DropdownButton<String>(
                      value: _section,
                      items: ['A', 'B', 'C'].map((e) => DropdownMenuItem(value: e, child: Text('Sec $e'))).toList(),
                      onChanged: (v) {
                        setState(() => _section = v!);
                        _loadTimetable();
                      },
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadTimetable,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _days.length,
                      itemBuilder: (context, index) {
                        final day = _days[index];
                        final dayEntries = _entries.where((e) => e['day_of_week'] == day).toList();
                        if (dayEntries.isEmpty) return const SizedBox.shrink();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                day.toUpperCase(),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
                              ),
                            ),
                            ...dayEntries.map((entry) => Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    title: Text('${entry['course_code']}: ${entry['course_name']}'),
                                    subtitle: Text('${entry['start_time']} - ${entry['end_time']} | ${entry['location']}'),
                                    trailing: canManage
                                        ? IconButton(
                                            icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor),
                                            onPressed: () async {
                                              try {
                                                await _apiService.delete('${AppConstants.timetableEndpoint}/${entry['id']}');
                                                _loadTimetable();
                                              } catch (e) {}
                                            },
                                          )
                                        : null,
                                  ),
                                )),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
