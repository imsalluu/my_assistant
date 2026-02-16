import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_assistant/controllers/app_controller.dart';
import 'package:my_assistant/controllers/auth_controller.dart';
import 'package:my_assistant/screens/production_intel_screen.dart';
import 'package:my_assistant/screens/todo_list_screen.dart';


import '../constants.dart';
import '../theme_helper.dart';
import 'action_todo_screen.dart';
import 'dashboard_screen.dart';
import 'meeting_tracker_screen.dart';

class AppShell extends StatelessWidget {
  final AppController controller = Get.find<AppController>();
  final RxInt _selectedIndex = 0.obs;

  final List<Widget> _screens = [
    DashboardScreen(),
    TodoListScreen(),
    ActionTodoScreen(),
    ProductionIntelScreen(),
    MeetingTrackerScreen(),
  ];

  AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth > 900;
        return Scaffold(
          body: Obx(() => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: controller.isDarkMode.value ? AppColors.darkGradient : AppColors.lightGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                if (isWide) _buildSidebar(context),
                Expanded(
                  child: Obx(() => AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: _screens[_selectedIndex.value],
                  )),
                ),
              ],
            ),
          )),
          bottomNavigationBar: isWide ? null : _buildBottomNav(context),
        );
      },
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: (isDark ? AppColors.secondary : Colors.white).withValues(alpha: 0.5),
        border: Border(right: BorderSide(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.1))),
      ),
      child: Column(
        children: [
          _buildSidebarHeader(context),
          const SizedBox(height: 40),
          _buildSidebarItem(context, 0, 'Dashboard', Icons.dashboard_rounded),
          _buildSidebarItem(context, 1, 'Planning', Icons.map_rounded),
          _buildSidebarItem(context, 2, 'Tasks', Icons.bolt_rounded),
          _buildSidebarItem(context, 3, 'Projects', Icons.analytics_rounded),
          _buildSidebarItem(context, 4, 'Meetings', Icons.sync_rounded),
          const Spacer(),
          _buildSidebarFooter(context),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(BuildContext context, int index, String label, IconData icon) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() {
      bool isSelected = _selectedIndex.value == index;
      Color itemColor = isSelected 
          ? AppTheme.primary 
          : (isDark ? Colors.white24 : Colors.black54);
      Color textColor = isSelected 
          ? (isDark ? Colors.white : Colors.black) 
          : (isDark ? Colors.white24 : Colors.black87);
          
      return GestureDetector(
        onTap: () => _selectedIndex.value = index,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? AppTheme.primary.withValues(alpha: 0.3) : Colors.transparent),
          ),
          child: Row(
            children: [
              Icon(icon, color: itemColor, size: 20),
              const SizedBox(width: 16),
              Expanded(
                child: Text(label, style: TextStyle(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  letterSpacing: 1,
                  fontSize: 14,
                )),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildBottomNav(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Obx(() => Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surface : Colors.white.withValues(alpha: 0.9),
        border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.1))),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex.value,
        onTap: (index) => _selectedIndex.value = index,
        backgroundColor: Colors.transparent,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: isDark ? Colors.white24 : Colors.black54,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
        unselectedLabelStyle: const TextStyle(fontSize: 10),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'DASH'),
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'PLAN'),
          BottomNavigationBarItem(icon: Icon(Icons.bolt_rounded), label: 'TASK'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_rounded), label: 'PROJ'),
          BottomNavigationBarItem(icon: Icon(Icons.sync_rounded), label: 'MEET'),
        ],
      ),
    ));
  }

  Widget _buildSidebarHeader(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.auto_fix_high_rounded, color: Colors.black, size: 20),
          ),
          const SizedBox(width: 16),
          Text('TODO APP', style: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.w900, 
            letterSpacing: 2, 
            color: isDark ? Colors.white : Colors.black
          )),
          const Spacer(),
          IconButton(
            onPressed: () => controller.toggleTheme(),
            icon: Icon(isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round, size: 18),
            color: isDark ? Colors.white24 : Colors.black87,
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarFooter(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16, 
            backgroundColor: isDark ? Colors.white10 : AppColors.secondary.withValues(alpha: 0.1),
            child: Icon(Icons.person_rounded, size: 16, color: isDark ? Colors.white54 : Colors.black54),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('MY PROFILE', style: TextStyle(
                  fontSize: 10, 
                  fontWeight: FontWeight.bold, 
                  color: isDark ? Colors.white54 : Colors.black87,
                  letterSpacing: 1,
                )),
                const Text('TERMINAL ACTIVE', style: TextStyle(fontSize: 8, color: AppTheme.primary, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => AuthController.instance.logout(),
            icon: const Icon(Icons.logout_rounded, size: 18),
            color: isDark ? Colors.white24 : Colors.black26,
            tooltip: 'DEAUTHORIZE',
          ),
        ],
      ),
    );
  }
}
