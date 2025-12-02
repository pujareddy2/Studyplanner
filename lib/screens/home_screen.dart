import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/study_provider.dart';
import '../models/task_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> quotes = [
    "The expert in anything was once a beginner. – Helen Hayes",
    "Success is the sum of small efforts repeated day in & day out.",
    "Study hard, for the well is deep, and our brains are shallow.",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      body: Consumer<StudyProvider>(
        builder: (context, provider, child) {
          final tasks = provider.tasks;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Progress', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: provider.progress),
                    const SizedBox(height: 8),
                    Text('${(provider.progress * 100).toStringAsFixed(0)}% completed'),
                  ],
                ),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? const Center(child: Text('No tasks yet. Tap + to add one.'))
                    : ListView.builder(
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final t = tasks[index];
                          return ListTile(
                            title: Text('${t.subject} — ${t.description}'),
                            subtitle: Text(t.topic),
                            leading: Checkbox(
                              value: t.isDone,
                              onChanged: (_) => provider.toggleTaskAt(index),
                            ),
                            trailing: t.dueDate != null ? Text(t.dueDate!.toLocal().toString().split(' ')[0]) : null,
                          );
                        },
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(quotes[DateTime.now().millisecond % quotes.length], style: const TextStyle(fontStyle: FontStyle.italic)),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () => _showAddTaskDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Task'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String subject = '';
    String topic = '';
    String description = '';
    DateTime? dueDate;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Study Task'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Subject'),
                onChanged: (v) => subject = v,
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Topic'),
                onChanged: (v) => topic = v,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Task description'),
                onChanged: (v) => description = v,
                validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => dueDate = picked);
                },
                child: Text(dueDate != null ? dueDate!.toLocal().toString().split(' ')[0] : 'Pick Date (optional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                final newTask = Task(subject: subject, topic: topic, description: description, dueDate: dueDate);
                final provider = Provider.of<StudyProvider>(context, listen: false);
                provider.addTask(newTask);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
