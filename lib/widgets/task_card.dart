import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'package:provider/provider.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final String userId;
  const TaskCard({super.key, required this.task, required this.userId});

  @override
  Widget build(BuildContext context) {
    final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
    return Card(
      child: ListTile(
        title: Text(task.title),
        subtitle: Text('Due: ${task.dueDate.toLocal().toString().split(' ')[0]}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                task.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: task.isCompleted ? Colors.green : Colors.grey,
              ),
              onPressed: () async {
                final updatedTask = TaskModel(
                  id: task.id,
                  title: task.title,
                  description: task.description,
                  dueDate: task.dueDate,
                  priority: task.priority,
                  isCompleted: !task.isCompleted,
                );
                await taskViewModel.updateTask(updatedTask, userId);
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await taskViewModel.deleteTask(task.id, userId);
              },
            ),
          ],
        ),
      ),
    );
  }
}
