import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../theme_helper.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/todo_item.dart';

class TodoListScreen extends StatelessWidget {
  final AppController controller = Get.find<AppController>();

  final List<String> categories = [
    'Morning Setup',
    'Scrum / Team Sync',
    'Execution Phase',
    'Management & Monitoring',
    'End of Day Wrap-Up',
    'Infrastructure',
    'Security Analysis'
  ];

  TodoListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: categories.length,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('DAILY STRATEGY MAP'),
          bottom: TabBar(
            isScrollable: true,
            indicatorColor: AppTheme.primary,
            indicatorWeight: 4,
            dividerColor: Colors.transparent,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
            unselectedLabelColor: Theme.of(context).brightness == Brightness.dark ? Colors.white24 : Colors.black54,
            labelColor: AppTheme.primary,
            tabs: categories.map((cat) => Tab(text: cat.toUpperCase())).toList(),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.playlist_add_check_circle_rounded, color: AppTheme.primary),
              tooltip: 'Initialize Daily Protocol',
              onPressed: () {
                controller.initializeDailyProtocol();
                Get.snackbar('PROTOCOL INITIATED', 'Daily operational objectives have been loaded.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                    colorText: AppTheme.primary,
                    margin: const EdgeInsets.all(16));
              },
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: TabBarView(
          children: categories.map((cat) => _buildCategoryList(context, cat)).toList(),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddTaskDialog(context),
          backgroundColor: AppTheme.primary,
          child: const Icon(Icons.add_rounded, color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, String category) {
    return Obx(() {
      final items = controller.getTodosByCategory(category);
      if (items.isEmpty) {
        bool isDark = Theme.of(context).brightness == Brightness.dark;
        return Center(child: Text('No objectives in this sector.', style: TextStyle(color: isDark ? Colors.white10 : Colors.black38)));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildTaskCard(context, item, index).animate().fadeIn(duration: 400.ms, delay: (index * 50).ms).slideX(begin: 0.1);
        },
      );
    });
  }

  Widget _buildTaskCard(BuildContext context, TodoItem item, int index) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppTheme.glassDecoration(context: context, opacity: item.isCompleted ? 0.01 : 0.05),
      child: ExpansionTile(
        key: PageStorageKey(item.id),
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Transform.scale(
          scale: 1.2,
          child: Checkbox(
            value: item.isCompleted,
            activeColor: AppTheme.primary,
            checkColor: isDark ? Colors.black : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            side: BorderSide(color: isDark ? Colors.white24 : Colors.black12, width: 2),
            onChanged: (val) => controller.toggleTodo(item.id),
          ),
        ),
        title: Text(
          item.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted ? (isDark ? Colors.white24 : Colors.black26) : (isDark ? Colors.white : Colors.black),
          ),
        ),
        trailing: Icon(Icons.keyboard_arrow_down_rounded, color: item.isCompleted ? (isDark ? Colors.white10 : Colors.black12) : AppTheme.primary),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: Colors.white10),
                const SizedBox(height: 12),
                Text('FIELD REMARK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.primary.withValues(alpha: 0.5), letterSpacing: 2)),
                const SizedBox(height: 8),
                  TextField(
                    onChanged: (val) => controller.updateRemark(item.id, val),
                    decoration: InputDecoration(
                      hintText: 'Enter mission data...',
                      hintStyle: TextStyle(color: isDark ? Colors.white10 : Colors.black12, fontSize: 13),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.03),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black),
                    controller: TextEditingController(text: item.remark)..selection = TextSelection.fromPosition(TextPosition(offset: item.remark.length)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final RxString selectedCategory = categories.first.obs;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Get.dialog(
      AlertDialog(
        backgroundColor: isDark ? AppTheme.surface : Colors.white,
        title: Text('NEW MISSION OBJECTIVE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2, color: isDark ? Colors.white : Colors.black)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: 'OBJECTIVE TITLE',
                hintStyle: TextStyle(color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.4)),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primary.withValues(alpha: 0.2))),
                focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.primary)),
              ),
            ),
            const SizedBox(height: 32),
            const Text('SECTOR ASSIGNMENT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.primary, letterSpacing: 1)),
            const SizedBox(height: 8),
            Obx(() => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategory.value,
                  isExpanded: true,
                  dropdownColor: isDark ? AppTheme.surface : Colors.white,
                  items: categories.map((cat) => DropdownMenuItem(
                    value: cat,
                    child: Text(cat, style: TextStyle(fontSize: 14, color: isDark ? Colors.white : Colors.black)),
                  )).toList(),
                  onChanged: (val) { if (val != null) selectedCategory.value = val; },
                ),
              ),
            )),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('ABORT', style: TextStyle(color: Colors.white24, fontWeight: FontWeight.bold))),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                controller.addTodo(titleController.text, selectedCategory.value);
                Get.back();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('CONFIRM', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }
}
