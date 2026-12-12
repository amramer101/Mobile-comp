import 'package:flutter/material.dart';
import '../data/schedule_repository.dart';
import '../models/class_session.dart';
import '../../settings/settings_service.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _repo = ScheduleRepository();

  static const _days = [
    'Saturday', 'Sunday', 'Monday', 'Tuesday',
    'Wednesday', 'Thursday', 'Friday'
  ];

  Future<void> _openForm({ClassSession? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.courseName ?? '');
    final roomCtrl = TextEditingController(text: existing?.room ?? '');
    String day = existing?.day ?? _days.first;
    String time = existing?.time ?? '09:00';
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(builder: (ctx, setSheet) {
            return SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(existing == null ? 'Add Class' : 'Edit Class',
                        style: Theme.of(ctx).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Course name'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: day,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: _days
                          .map((d) =>
                              DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (v) => setSheet(() => day = v ?? day),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Time'),
                      subtitle: Text(time),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final parts = time.split(':');
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay(
                            hour: int.parse(parts[0]),
                            minute: int.parse(parts[1]),
                          ),
                        );
                        if (picked != null) {
                          setSheet(() => time =
                              '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
                        }
                      },
                    ),
                    TextFormField(
                      controller: roomCtrl,
                      decoration: const InputDecoration(labelText: 'Room'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final session = ClassSession(
                          id: existing?.id ??
                              DateTime.now()
                                  .microsecondsSinceEpoch
                                  .toString(),
                          courseName: nameCtrl.text.trim(),
                          day: day,
                          time: time,
                          room: roomCtrl.text.trim(),
                        );
                        if (existing == null) {
                          await _repo.add(session);
                        } else {
                          await _repo.update(session);
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Future<void> _confirmDelete(ClassSession s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text('Remove "${s.courseName}" from your schedule?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await _repo.delete(s.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedule'),
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: SettingsService.themeMode,
            builder: (_, mode, __) => IconButton(
              tooltip: 'Toggle theme',
              icon: Icon(
                  mode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
              onPressed: () => SettingsService.setThemeMode(
                  mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark),
            ),
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _repo.box.listenable(),
        builder: (context, _, __) {
          final items = _repo.getAll();
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No classes yet.\nTap + to add your first class.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final s = items[i];
              return Card(
                child: ListTile(
                  title: Text(s.courseName),
                  subtitle: Text('${s.day} • ${s.time} • Room ${s.room}'),
                  isThreeLine: false,
                  trailing: Wrap(
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openForm(existing: s),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete),
                        onPressed: () => _confirmDelete(s),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add class',
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
