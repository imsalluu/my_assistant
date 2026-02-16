import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../theme_helper.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/todo_item.dart';

class ActionTodoScreen extends StatelessWidget {
  final AppController controller = Get.find<AppController>();
  final TextEditingController _taskController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('TASKS')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: AppTheme.glassDecoration(context: context, opacity: 0.1),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black),
                      decoration: InputDecoration(
                        hintText: 'ADD NEW TASK...',
                        hintStyle: TextStyle(color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.2)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      if (_taskController.text.isNotEmpty) {
                        controller.addTodo(_taskController.text, 'Action Items');
                        _taskController.clear();
                        Get.snackbar('TASK ADDED', 'Your task has been saved to the list.');
                      }
                    },
                    icon: const Icon(Icons.send_rounded, color: AppTheme.primary),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: -0.2),
          // Progress Header
          Obx(() {
            final personalTasks = controller.getTodosByCategory('Action Items');
            int total = personalTasks.length;
            int done = personalTasks.where((t) => t.isCompleted).length;
            if (total == 0) return const SizedBox.shrink();
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primary.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                   CircularProgressIndicator(
                     value: done / total,
                     backgroundColor: Colors.grey.withValues(alpha: 0.1),
                     valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                     strokeWidth: 6,
                   ),
                   const SizedBox(width: 16),
                   Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text('MISSION STATUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.primary, letterSpacing: 1)),
                       Text('$done / $total OBJECTIVES CLEARED', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
                     ],
                   ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: -0.2);
          }),
          
          Expanded(
            child: Obx(() {
              final personalTasks = controller.getTodosByCategory('Action Items');
              if (personalTasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assignment_turned_in_outlined, size: 64, color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.1)),
                      const SizedBox(height: 16),
                      Text('NO TASKS ASSIGNED', style: TextStyle(color: (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black).withValues(alpha: 0.5), letterSpacing: 2, fontWeight: FontWeight.bold)),
                    ],
                  )
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                itemCount: personalTasks.length,
                itemBuilder: (context, index) {
                  final task = personalTasks[index];
                  return _buildTaskItem(context, task).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(BuildContext context, TodoItem task) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDone = task.isCompleted;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDone 
            ? (isDark ? Colors.white.withValues(alpha: 0.02) : Colors.black.withValues(alpha: 0.02))
            : (isDark ? AppTheme.surface : Colors.white).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDone ? Colors.transparent : AppTheme.primary.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: isDone ? [] : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => controller.toggleTodo(task.id),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? AppTheme.primary : (isDark ? Colors.white24 : Colors.black26),
                      width: 2,
                    ),
                    color: isDone ? AppTheme.primary : Colors.transparent,
                  ),
                  child: isDone ? const Icon(Icons.check, size: 16, color: Colors.black) : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isDone ? FontWeight.normal : FontWeight.w600,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone 
                          ? (isDark ? Colors.white24 : Colors.black26) 
                          : (isDark ? Colors.white : Colors.black),
                    ),
                  ),
                ),
                if (!isDone)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('ACTIVE', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: AppTheme.primary)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
