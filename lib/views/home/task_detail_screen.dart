import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/task_model.dart';
import '../../viewmodels/task_viewmodel.dart';
import 'edit_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskModel task;
  final String userId;
  const TaskDetailScreen({super.key, required this.task, required this.userId});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late AnimationController _fabController;
  late Animation<double> _fabAnimation;

  final List<Color> gradientColors = [
    const Color(0xFF667eea),
    const Color(0xFF764ba2),
    const Color(0xFFf093fb),
    const Color(0xFFf5576c),
  ];

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fabController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack));
    
    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabController, curve: Curves.elasticOut),
    );
    
    _animationController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      _fabController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getPriorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.remove;
      case 'low':
        return Icons.low_priority;
      default:
        return Icons.help_outline;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    return '${weekdays[date.weekday % 7]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  bool _isOverdue() {
    return widget.task.dueDate.isBefore(DateTime.now()) && !widget.task.isCompleted;
  }

  int _getDaysUntilDue() {
    final now = DateTime.now();
    final dueDate = widget.task.dueDate;
    return dueDate.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.warning, color: Colors.red[400]),
              const SizedBox(width: 8),
              const Text('Delete Task'),
            ],
          ),
          content: Text('Are you sure you want to delete "${widget.task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                final taskViewModel = Provider.of<TaskViewModel>(context, listen: false);
                await taskViewModel.deleteTask(widget.task.id, widget.userId);
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text('Task deleted successfully'),
                        ],
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final taskViewModel = Provider.of<TaskViewModel>(context);
    final daysUntilDue = _getDaysUntilDue();
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Task Details',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: gradientColors[0],
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [gradientColors[0], gradientColors[1]],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () async {
              final updatedTask = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditTaskScreen(task: widget.task),
                ),
              );
              if (updatedTask != null && updatedTask is TaskModel) {
                await taskViewModel.updateTask(updatedTask, widget.userId);
              }
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Task Status Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: widget.task.isCompleted
                        ? LinearGradient(colors: [Colors.green[400]!, Colors.green[600]!])
                        : _isOverdue()
                            ? LinearGradient(colors: [Colors.red[400]!, Colors.red[600]!])
                            : LinearGradient(colors: [gradientColors[2], gradientColors[3]]),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (widget.task.isCompleted ? Colors.green : _isOverdue() ? Colors.red : gradientColors[2])
                            .withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            widget.task.isCompleted
                                ? Icons.check_circle
                                : _isOverdue()
                                    ? Icons.warning
                                    : Icons.assignment,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.task.isCompleted
                                  ? 'Task Completed'
                                  : _isOverdue()
                                      ? 'Task Overdue'
                                      : 'Task In Progress',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!widget.task.isCompleted && !_isOverdue()) ...[
                        const SizedBox(height: 8),
                        Text(
                          daysUntilDue == 0
                              ? 'Due Today'
                              : daysUntilDue == 1
                                  ? 'Due Tomorrow'
                                  : daysUntilDue > 0
                                      ? 'Due in $daysUntilDue days'
                                      : '${daysUntilDue.abs()} days overdue',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Task Title
                _buildDetailCard(
                  title: 'Task Title',
                  icon: Icons.title,
                  color: Colors.blue,
                  child: Text(
                    widget.task.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                      decoration: widget.task.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Task Description
                _buildDetailCard(
                  title: 'Description',
                  icon: Icons.description,
                  color: Colors.purple,
                  child: widget.task.description.isEmpty
                      ? Text(
                          'No description provided',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[500],
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      : Text(
                          widget.task.description,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            height: 1.5,
                          ),
                        ),
                ),

                const SizedBox(height: 16),

                // Due Date
                _buildDetailCard(
                  title: 'Due Date',
                  icon: Icons.event,
                  color: _isOverdue() ? Colors.red : Colors.teal,
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        color: _isOverdue() ? Colors.red : Colors.teal,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(widget.task.dueDate),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _isOverdue() ? Colors.red : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Priority
                _buildDetailCard(
                  title: 'Priority',
                  icon: Icons.flag,
                  color: _getPriorityColor(widget.task.priority),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(widget.task.priority).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getPriorityIcon(widget.task.priority),
                          color: _getPriorityColor(widget.task.priority),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${widget.task.priority} Priority',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _getPriorityColor(widget.task.priority),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ScaleTransition(
                        scale: _fabAnimation,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final updatedTask = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditTaskScreen(task: widget.task),
                              ),
                            );
                            if (updatedTask != null && updatedTask is TaskModel) {
                              await taskViewModel.updateTask(updatedTask, widget.userId);
                            }
                          },
                          icon: const Icon(Icons.edit, color: Colors.white),
                          label: const Text(
                            'Edit Task',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: gradientColors[0],
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ScaleTransition(
                        scale: _fabAnimation,
                        child: ElevatedButton.icon(
                          onPressed: _showDeleteConfirmation,
                          icon: const Icon(Icons.delete, color: Colors.white),
                          label: const Text(
                            'Delete Task',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Complete/Incomplete Toggle
                ScaleTransition(
                  scale: _fabAnimation,
                  child: Container(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final updatedTask = TaskModel(
                          id: widget.task.id,
                          title: widget.task.title,
                          description: widget.task.description,
                          dueDate: widget.task.dueDate,
                          priority: widget.task.priority,
                          isCompleted: !widget.task.isCompleted,
                        );
                        await taskViewModel.updateTask(updatedTask, widget.userId);
                        setState(() {});
                      },
                      icon: Icon(
                        widget.task.isCompleted ? Icons.undo : Icons.check_circle,
                        color: Colors.white,
                      ),
                      label: Text(
                        widget.task.isCompleted ? 'Mark as Incomplete' : 'Mark as Complete',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.task.isCompleted ? Colors.orange : Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}