import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/home_task.dart';
import '../providers/genie_store.dart';
import '../widgets/empty_state.dart';

/// Home management screen for tracking household chores and room tasks.
class HomeTasksScreen extends StatefulWidget {
  const HomeTasksScreen({super.key, required this.store});

  final GenieStore store;

  @override
  State<HomeTasksScreen> createState() => _HomeTasksScreenState();
}

class _HomeTasksScreenState extends State<HomeTasksScreen> {
  String _selectedRoom = 'All';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final tasks = widget.store.homeTasks.where((task) {
          return _selectedRoom == 'All' || task.room == _selectedRoom;
        }).toList();

        final total = widget.store.homeTasks.length;
        final done = widget.store.completedTaskCount;
        final progress = total > 0 ? done / total : 0.0;

        return Scaffold(
          appBar: AppBar(title: const Text('Home Tasks')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddTaskSheet(context),
            icon: const Icon(Icons.add_task),
            label: const Text('Add Task'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Household Progress',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            Text('$done / $total done'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: ['All', ...AppConstants.homeRooms]
                      .map(
                        (room) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(room),
                            selected: _selectedRoom == room,
                            onSelected: (_) =>
                                setState(() => _selectedRoom = room),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: tasks.isEmpty
                    ? const EmptyState(
                        icon: Icons.task_alt,
                        title: 'No tasks in this room',
                        subtitle: 'Tap Add Task to schedule a home chore.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Checkbox(
                                value: task.isCompleted,
                                onChanged: (_) =>
                                    widget.store.toggleHomeTask(task.id),
                              ),
                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text('${task.room} • ${task.dueLabel}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _PriorityDot(
                                    priority: task.priority,
                                    colors: colors,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () =>
                                        widget.store.removeHomeTask(task.id),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddTaskSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: 'Today');
    String room = AppConstants.homeRooms.first;
    TaskPriority priority = TaskPriority.medium;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Home Task',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: room,
                      decoration: const InputDecoration(
                        labelText: 'Room',
                        border: OutlineInputBorder(),
                      ),
                      items: AppConstants.homeRooms
                          .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => room = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<TaskPriority>(
                      initialValue: priority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: TaskPriority.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.name.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setModalState(() => priority = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dueCtrl,
                decoration: const InputDecoration(
                  labelText: 'When (e.g. Today, Tomorrow)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  widget.store.addHomeTask(
                    title: titleCtrl.text,
                    room: room,
                    priority: priority,
                    dueLabel: dueCtrl.text,
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityDot extends StatelessWidget {
  const _PriorityDot({required this.priority, required this.colors});

  final TaskPriority priority;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TaskPriority.high => colors.error,
      TaskPriority.medium => colors.tertiary,
      TaskPriority.low => colors.primary,
    };
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
