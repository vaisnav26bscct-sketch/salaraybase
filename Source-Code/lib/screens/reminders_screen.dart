import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../widgets/empty_state_view.dart';

enum ReminderCategory {
  interview('Interview', Icons.groups_outlined),
  salaryDiscussion('Salary Discussion', Icons.payments_outlined),
  offerDeadline('Offer Deadline', Icons.event_available_outlined);

  const ReminderCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.title,
    required this.category,
    required this.scheduledAt,
  });

  final int id;
  final String title;
  final ReminderCategory category;
  final DateTime scheduledAt;
}

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  final List<ReminderItem> _reminders = [];

  @override
  void initState() {
    super.initState();
    NotificationService.instance.initialize();
  }

  Future<void> _addReminder() async {
    final titleController = TextEditingController();
    ReminderCategory category = ReminderCategory.interview;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 0);

    final created = await showModalBottomSheet<ReminderItem>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, bottomInset + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'New Reminder',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ReminderCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: ReminderCategory.values
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setSheetState(() => category = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Final round with Acme Corp',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setSheetState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today_outlined, size: 18),
                        label: Text(
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: selectedTime,
                          );
                          if (picked != null) {
                            setSheetState(() => selectedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded, size: 18),
                        label: Text(selectedTime.format(ctx)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;
                    final scheduledAt = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                    Navigator.of(ctx).pop(
                      ReminderItem(
                        id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
                        title: title,
                        category: category,
                        scheduledAt: scheduledAt,
                      ),
                    );
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Save Reminder'),
                ),
              ],
            ),
          );
        },
      ),
    );

    titleController.dispose();
    if (created == null) return;

    setState(() => _reminders.insert(0, created));
    await NotificationService.instance.showReminderAlert(
      id: created.id,
      title: 'Reminder set: ${created.category.label}',
      body: created.title,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Reminder saved for "${created.title}".')),
    );
  }

  Future<void> _deleteReminder(ReminderItem item) async {
    await NotificationService.instance.cancelReminder(item.id);
    setState(() => _reminders.removeWhere((r) => r.id == item.id));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Reminders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addReminder,
        icon: const Icon(Icons.add_alert_outlined),
        label: const Text('Add'),
      ),
      body: _reminders.isEmpty
          ? EmptyStateView(
              icon: Icons.notifications_none_rounded,
              title: 'No Reminders Yet',
              message:
                  'Set local notifications for interviews, salary discussions, and offer deadlines.',
              buttonLabel: 'Add Reminder',
              onButtonPressed: _addReminder,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: _reminders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = _reminders[index];
                final dt = item.scheduledAt;
                final formatted =
                    '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.secondaryContainer,
                      child: Icon(
                        item.category.icon,
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${item.category.label} • $formatted'),
                    trailing: IconButton(
                      tooltip: 'Delete reminder',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteReminder(item),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
